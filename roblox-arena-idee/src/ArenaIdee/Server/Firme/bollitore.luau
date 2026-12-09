-- BOLLITORE (stella J, strike): vicino al nemico atterra un bollitore gigante con la lucina rossa accesa.
-- "BLUB... BLUB...": trema sempre di piu', poi "TUTTO A VAPORE!" parte come un razzo spinto dal suo
-- sbuffo e fa due giri di corsa attorno al nemico, lasciando un anello di nuvolette (il cerchio d'avviso).
-- Torna al suo posto, "CLIC!" la lucina si spegne... e l'anello di vapore si stringe tutto al centro:
-- "FSSSSH!", un getto bollente lancia in aria chi e' rimasto dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local STEAM = Color3.fromRGB(245, 245, 250)
	local RED = Color3.fromRGB(255, 50, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 70))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 5.5 * z
				local ok, m = pcall(S.prop, "appliance", "kettle", { item.colors[1] or STEEL, item.colors[2] or BLACK }, 2.8 * z)
				local kettle = ok and m or S.part({ size = Vector3.new(2, 2.6, 2), color = STEEL, mat = "Metal" })
				S.remove(kettle, 3.4)
				local lamp = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = RED, neon = true, life = 3.4 })
				local st = { ang = math.atan2(-d.Z, -d.X), y = 12, wob = 0, fly = false }
				local function pos()
					return P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R + UP * st.y
				end
				local puffs = {}
				S.loop(function(dt, t)
					if not (kettle.Parent and S.alive(rec)) then
						return false
					end
					local p = pos()
					local tan = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
					local look = st.fly and tan or G.flatDir(p, P)
					if look.Magnitude < 0.1 then
						look = d
					end
					local cf = CFrame.lookAt(p, p + look) * CFrame.Angles(math.sin(t * 40) * st.wob, 0, math.cos(t * 37) * st.wob)
					S.place(kettle, cf)
					if lamp.Parent then
						lamp.CFrame = cf * CFrame.new(0, 0.4, 1.1 * z)
					end
					return t < 3.4
				end, 3.4)
				S.anim(0.35, function(a)
					st.y = 12 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = pos(), r = 2.5 })
				end)
				S.say(kettle, "BLUB... BLUB...", STEEL, 0.8)
				S.anim(0.5, function(a)
					st.wob = a * 0.15
				end)
				S.seq({
					{ 0.55, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, R + 0.5, 1.6, c)
						S.say(kettle, "TUTTO A VAPORE!", c, 0.8)
						st.fly = true
						st.wob = 0.04
						local a0 = st.ang
						local seen = {}
						local prev = pos()
						local drop = 0
						S.anim(1.2, function(a)
							st.ang = a0 + S.ease.inOut(a) * math.pi * 4
							st.y = 1.2 * math.sin(a * math.pi)
							local p = pos()
							if u.alive then
								S.sweep(u, prev, p, 1.6, 3 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec }, seen)
							end
							prev = p
							if a * 10 >= drop + 1 and #puffs < 8 then
								drop = drop + 1
								local g = S.ground(p)
								puffs[#puffs + 1] = { S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = STEAM, transp = 0.35, life = 2.6, cf = CFrame.new(g + UP * 1) }), g }
							end
						end, function()
							st.fly = false
							st.y = 0
						end)
					end },
					{ 1.8, function()
						if not S.alive(rec) then
							return
						end
						st.wob = 0
						if lamp.Parent then
							lamp.Color = Color3.fromRGB(70, 70, 70)
							lamp.Material = Enum.Material.SmoothPlastic
						end
						S.show("label", pos() + UP * 4, { tx = "CLIC!", c = STEEL, size = 1 })
						S.anim(0.4, function(a)
							for i = 1, #puffs do
								local pf = puffs[i]
								if pf[1].Parent then
									local s = 2.2 + a * 1.5
									pf[1].Size = Vector3.new(s, s, s)
									pf[1].CFrame = CFrame.new(pf[2]:Lerp(P, S.ease.inOut(a)) + UP * 1)
								end
							end
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #puffs do
							if puffs[i][1].Parent then
								S.remove(puffs[i][1])
							end
						end
						S.fx("geyser", { c = STEAM, pos = P, r = 4 })
						S.show("label", P + UP * 8, { tx = "FSSSSH!", c = c, size = 1.3 })
						S.show("smoke", P + UP * 2, { c = STEAM, n = 6, r = 3 })
						S.hit(u, P, 4.2, 9 * k, { knock = 6, up = 24, burn = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						if S.alive(rec) and kettle.Parent then
							S.say(kettle, "ACQUA PRONTA!", STEEL, 0.7)
							S.fade(kettle, 0.6)
							S.fade(lamp, 0.6)
						end
					end },
				})
			end, "bollitore")
		end,
	}
end
