-- NEPENTE (stella N, trap): la brocca vegetale in cui si scivola resta. In piu' sotto il nemico si sente un
-- profumino dolce (cuoricini e cerchio rosa: l'avviso) e di colpo spunta una NEPENTE GIGANTE con gli
-- occhioni che se lo ingoia intero e chiude il coperchio: "GLUP!". Ma qualcosa non va giu': "HIC!...
-- HIC!... HIC!", la brocca salta col singhiozzo. Alla fine apre il coperchio e lo risputa in cielo:
-- "PTUI! NON SEI UN MOSCERINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(110, 170, 60)
	local WINE = Color3.fromRGB(130, 30, 55)
	local PINK = Color3.fromRGB(255, 140, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cW = item.colors[2] or WINE
			local c = G.fxColor(item.fx, PINK)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local R, H = 3.2 * sz, 7.5 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local st = { y = -H - 1, lid = 1.9, hop = 0, squash = 0 }
				local body = S.part({ shape = "Cylinder", size = Vector3.new(H, R * 2, R * 2), color = cG, mat = "Grass", life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.9, R * 2 + 0.6, R * 2 + 0.6), color = cW, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, R * 2.1, R * 2.1), color = cG, life = L })
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = {
						w = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.new(1, 1, 1), life = L }),
						p = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(20, 20, 20), life = L }),
					}
				end
				S.loop(function()
					if not body.Parent then
						return false
					end
					local y = st.y + st.hop
					local h = H * (1 - 0.15 * st.squash)
					local bot = P + UP * y
					local cf = CFrame.lookAt(bot, bot - d)
					body.Size = Vector3.new(h, R * 2 * (1 + 0.1 * st.squash), R * 2 * (1 + 0.1 * st.squash))
					body.CFrame = cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					rim.CFrame = cf * CFrame.new(0, h, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local hinge = cf * CFrame.new(0, h + 0.4, R)
					lid.CFrame = hinge * CFrame.Angles(-st.lid, 0, 0) * CFrame.new(0, 0, -R) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 2 do
						local sx = (i == 1) and -1 or 1
						local ep = cf * CFrame.new(sx * 1.1, h * 0.72, -R - 0.2)
						eyes[i].w.CFrame = ep
						eyes[i].p.CFrame = ep * CFrame.new(0, -0.2 * st.squash, -0.5)
					end
					return S.alive(rec)
				end, L)
				-- il profumino: l'avviso
				S.warn(P, R + 0.8, 0.8, c)
				S.say(P + UP * 6, "MMH... CHE PROFUMINO...", PINK, 0.8)
				S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, n = 6, mode = "spin", dur = 0.8 })
				-- GLUP: spunta e se lo ingoia
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.22, function(a)
						st.y = (-H - 1) * (1 - S.ease.out(a))
					end, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.2, function(a)
							st.lid = 1.9 * (1 - a)
						end)
						S.say(body, "GLUP!", cW, 0.7)
						S.fx("uproot", { pos = P, r = R + 1 })
						S.hit(u, P, R + 0.5, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
						S.warn(P, R + 0.8, 1.1, c)
					end)
				end, "nepente glup")
				-- il singhiozzo
				for i = 1, 3 do
					G.after(1.45 + i * 0.38, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.hop = 1.6 * math.sin(a * math.pi)
							st.squash = math.sin(a * math.pi)
						end)
						S.show("label", P + UP * (H + 3), { tx = "HIC!", c = cW, size = 0.8 + i * 0.15 })
						S.hit(u, P, R, 2 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					end, "nepente hic")
				end
				-- PTUI: lo risputa in cielo
				G.after(2.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.lid = 2.2 * a
						st.squash = -a
					end)
					S.say(body, "PTUI! NON SEI UN MOSCERINO!", cG, 0.9)
					S.fx("geyser", { pos = P + UP * H, r = R, c = cG })
					S.hit(u, P, R + 0.5, 7 * k, { knock = 22, up = 48, fx = item.fx, bag = rec })
				end, "nepente ptui")
				G.after(3.3, function()
					local y0 = st.y
					S.anim(0.4, function(a)
						st.y = y0 - (H + 1) * a
						st.squash = 0
					end)
				end, "nepente giu")
			end, "nepente")
		end,
	}
end
