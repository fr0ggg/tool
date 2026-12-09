-- CUOPPO (stella R, strike): i cartocci che piovono dal cielo restano (ma la frittura e' gia' tiepida). In
-- piu' accanto al nemico si pianta a terra un CUOPPO di carta gigante, "CRICCHE CROCCHE!": trema, e a uno a
-- uno ne saltano fuori una crocchetta, un arancino e una zeppolina che gli ricadono addosso rimbalzando
-- ("POP!", "PLOP!", "PAF!", ognuno col suo cerchio). Alla fine il cuoppo vuoto fa una capriola e gli cade in
-- testa come un cappello di carta: "CHE CAPPELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 230, 205)
	local FRIED = Color3.fromRGB(220, 160, 60)

	-- tiepida, non bollente: niente fuoco negli effetti
	local function cool(item)
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		c.fx = fx
		return c
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = cool(rec.item)
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PAPER
				local cF = item.colors[2] or FRIED
				local c = G.fxColor(item.fx, cF)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = S.ground(P + side * 5)
				local L = 3.9
				-- il cono di carta: anelli sempre piu' larghi dalla punta in giu' alla bocca in su
				local rings = {}
				for i = 1, 4 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 0.8 + i * 0.9, 0.8 + i * 0.9), color = (i == 4) and Color3.fromRGB(200, 60, 50) or cP, life = L, cf = CFrame.new(Q - UP * 30) })
				end
				local st = { cf = CFrame.new(Q - UP * 6), wob = 0 }
				S.loop(function(dt, t)
					if not rings[1].Parent then
						return false
					end
					local f = st.cf * CFrame.Angles(math.sin(t * 30) * st.wob, 0, math.cos(t * 26) * st.wob)
					for i = 1, 4 do
						rings[i].CFrame = f * CFrame.new(0, 0.6 + (i - 1) * 1.25, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.cf = CFrame.new(Q - UP * 6 * (1 - S.ease.back(a)))
				end)
				S.say(Q + UP * 6, "CRICCHE CROCCHE!", cF, 0.7)
				-- tre fritti che saltano fuori: avviso, salto ad arco, rimbalzo
				local snacks = {
					{ 0.45, Vector3.new(1.2, 1, 1), "Cylinder", "POP!" },
					{ 0.95, Vector3.new(1.5, 1.5, 1.5), "Ball", "PLOP!" },
					{ 1.45, Vector3.new(1, 1, 1), "Ball", "PAF!" },
				}
				for i = 1, #snacks do
					local s = snacks[i]
					G.after(s[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = P
						if e and e.alive then
							T = S.ground(G.pos(e))
						end
						T = T + Vector3.new(i - 2, 0, 0) * 0.8
						S.warn(T, 2.8, 0.65, c)
						st.wob = 0.15
						local sn = S.part({ shape = s[3], size = s[2], color = cF, life = 1.8, cf = CFrame.new(Q + UP * 5) })
						G.after(0.1, function()
							if not sn.Parent then
								return
							end
							st.wob = 0
							S.fly(sn, Q + UP * 5, T + UP * 1, 0.55, 5, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", T + UP * 5, { tx = s[4], c = cF, size = 1 })
								S.hit(u, T, 2.8, 4 * k, { knock = 5, fx = item.fx, bag = rec })
								S.fly(sn, sn.Position, S.ground(T + d * 2.5 + side * (i - 2) * 2) + UP * 0.5, 0.4, 2.5, function()
									S.fade(sn, 0.4)
								end, 2)
							end, 3)
						end, "cuoppo salto")
					end, "cuoppo fritto")
				end
				-- la capriola finale: il cono vuoto cade in testa come un cappello
				S.seq({
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = P
						if e and e.alive then
							T = S.ground(G.pos(e))
						end
						S.warn(T, 3, 0.7, cP)
						S.say(Q + UP * 6, "E ORA... IL CAPPELLO!", cP, 0.6)
						S.anim(0.65, function(a)
							local p = Q:Lerp(T + UP * 7.3, a) + UP * math.sin(a * math.pi) * 7
							st.cf = CFrame.new(p) * CFrame.fromAxisAngle(d, math.pi * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 8, { tx = "CHE CAPPELLO!", c = cP, size = 1.2 })
							S.show("confetti", T + UP * 4, { c = cP, c2 = cF, n = 10 })
							S.hit(u, T, 3, 6 * k, { stun = 0.8, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.4, function()
						for i = 1, 4 do
							S.fade(rings[i], 0.4)
						end
					end },
				})
			end, "cuoppo")
		end,
	}
end
