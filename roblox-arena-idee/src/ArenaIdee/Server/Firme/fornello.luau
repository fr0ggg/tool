-- FORNELLO (stella J, strike): il gas acceso proprio sotto i piedi del nemico resta. Subito dopo, sulla
-- fiamma piomba un BOLLITORE gigante: "CLONK!". Si scalda, diventa rosso fuoco e trema sempre di piu'
-- mentre il fischietto sul becco comincia a sibilare (il cerchio e' l'avviso)... "FIIIIIII!": il coperchio
-- salta via come un tappo e un getto di vapore bollente spara in aria chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local HOT = Color3.fromRGB(230, 60, 30)
	local STEAM = Color3.fromRGB(245, 245, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3
			rec.expires = G.now() + 3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, HOT)
			local st = { y = 14, shake = 0, heat = 0 }
			local kp = {}
			local function place(t)
				local cf = S.face(st.P + UP * (1.6 + st.y), st.d) * CFrame.new(math.sin(t * 50) * st.shake, 0, math.cos(t * 43) * st.shake)
				local col = cS:Lerp(HOT, st.heat)
				kp.body.CFrame = cf
				kp.body.Color = col
				kp.spout.CFrame = cf * CFrame.new(0, 0.4, -2) * CFrame.Angles(0.8, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				kp.spout.Color = col
				kp.handle.CFrame = cf * CFrame.new(0, 2.1, 0)
				if not kp.lidFree then
					kp.lid.CFrame = cf * CFrame.new(0, 1.55, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				kp.whistle.CFrame = cf * CFrame.new(0, 1.3, -2.8)
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or spot)
					st.d = G.flatDir(G.pos(u), st.P)
					if st.d.Magnitude < 0.1 then
						st.d = dir
					end
					-- il gas normale sotto i suoi piedi
					S.base(u, item, { pos = st.P }, rec.ps)
				end },
				{ 0.6, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					-- il bollitore cade dove il nemico e' adesso (mira bloccata da qui)
					local e = S.enemy(u, 55)
					if e then
						st.P = S.ground(G.pos(e))
					end
					kp.body = S.part({ shape = "Ball", size = Vector3.new(4, 3.2, 4), color = cS, mat = "Metal", life = 2.2 })
					kp.spout = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.6, 0.6), color = cS, mat = "Metal", life = 2.2 })
					kp.handle = S.part({ size = Vector3.new(0.4, 0.4, 3), color = Color3.fromRGB(40, 40, 45), life = 2.2 })
					kp.lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = Color3.fromRGB(40, 40, 45), life = 2.2 })
					kp.whistle = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = item.colors[1] or Color3.fromRGB(80, 160, 255), neon = true, life = 2.2 })
					S.warn(st.P, 4, 0.85, c)
					S.loop(function(dt, t)
						if not kp.body.Parent then
							return false
						end
						place(t)
						return true
					end, 2.2)
					S.anim(0.25, function(a)
						st.y = 14 * (1 - a * a)
					end, function()
						S.show("label", st.P + UP * 6, { tx = "CLONK!", c = cS, size = 1.1 })
						S.fx("thud", { pos = st.P, r = 3 })
						S.anim(0.55, function(a)
							st.heat = a
							st.shake = a * a * 0.35
						end)
					end)
				end },
				{ 1.05, function()
					if kp.whistle then
						S.say(kp.whistle, "fiii...", STEAM, 0.5)
						S.show("smoke", st.P + UP * 4, { c = STEAM, n = 4 })
					end
				end },
				{ 1.45, function()
					if not (S.alive(rec) and u.alive and kp.body) then
						return
					end
					S.show("label", st.P + UP * 8, { tx = "FIIIIIII!", c = STEAM, size = 1.4 })
					S.fx("geyser", { c = STEAM, pos = st.P, r = 3.5 })
					kp.lidFree = true
					local p0 = kp.lid.Position
					S.fly(kp.lid, p0, p0 + UP * 12 + st.d * 3, 0.6, 2, nil, 3)
					S.hit(u, st.P, 4, 10 * k, { knock = 6, up = 36, burn = 1.5, fx = item.fx, bag = rec })
					st.shake = 0.1
				end },
				{ 2.2, function()
					for _, p in pairs(kp) do
						if typeof(p) == "Instance" then
							S.fade(p, 0.4)
						end
					end
				end },
			})
		end,
	}
end
