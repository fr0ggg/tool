-- MACCHINA DEI PELUCHE (stella M, trap): la trappola che agguanta resta. In piu' sopra il nemico scende
-- dal cielo l'ARTIGLIO della macchina dei peluche, appeso al suo cavo: dondola a destra e a sinistra come
-- quando muovi la levetta ("DLIN DLIN... CI SIAMO?"), poi si cala giu', chiude le tre dita e "PRESO!":
-- strattona il nemico in aria. Ma come sempre le dita si allentano: "OPS!". Al posto suo cade il premio
-- di consolazione, un orsacchiotto di peluche enorme che gli piomba in testa: "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(205, 210, 220)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(255, 140, 190)
			local cA = item.colors[2] or Color3.fromRGB(120, 200, 255)
			local c = G.fxColor(item.fx, cP)
			local L = 3.9
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local hub = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cA, mat = "Metal", life = L })
				local cable = S.part({ size = Vector3.new(0.2, 1, 0.2), color = STEEL, mat = "Metal", life = L })
				local fingers = {}
				for i = 1, 3 do
					fingers[i] = S.part({ size = Vector3.new(0.4, 3, 0.6), color = STEEL, mat = "Metal", life = L })
				end
				local st = { y = 22, x = 0, open = 0.7 }
				S.loop(function()
					if not (S.alive(rec) and hub.Parent) then
						return false
					end
					local H = P + Vector3.new(st.x, st.y, 0)
					hub.CFrame = CFrame.new(H)
					cable.Size = Vector3.new(0.2, 40, 0.2)
					cable.CFrame = CFrame.new(H + UP * 21)
					for i = 1, 3 do
						local a = (i - 1) / 3 * math.pi * 2
						local root = CFrame.new(H) * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.6, -0.9)
						fingers[i].CFrame = root * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, -1.5, 0)
					end
					return true
				end, L)
				S.say(hub, "DLIN DLIN... CI SIAMO?", cP, 1)
				S.warn(P, 3.5, 1.1, c)
				-- la levetta: dondola, poi si cala
				S.anim(0.6, function(a)
					st.y = 22 - 10 * a
					st.x = math.sin(a * math.pi * 3) * 2 * (1 - a)
				end, function()
					S.anim(0.5, function(a)
						st.y = 12 - 8.5 * a * a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.open = 0.7 - 0.85 * a
						end)
						S.show("label", P + UP * 8, { tx = "PRESO!", c = cP, size = 1.2 })
						S.fx("pulse", { c = cA, pos = P + UP * 2, r = 3 })
						S.hit(u, P, 3.5, 7 * k, { knock = 0, up = 26, fx = item.fx, bag = rec })
						S.anim(0.6, function(a)
							st.y = 3.5 + 9 * S.ease.out(a)
						end)
					end)
				end)
				-- le dita si allentano: cade il premio di consolazione (avviso 0,6 s)
				G.after(2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(hub, "OPS!", cA, 0.8)
					S.anim(0.2, function(a)
						st.open = -0.15 + 1 * a
					end)
					S.warn(P, 3.5, 0.6, Color3.fromRGB(255, 90, 90))
					local ok, teddy = pcall(S.prop, "toy", "teddy", { cP, cA, cP }, 3.2)
					if not ok or not teddy then
						teddy = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cP })
					end
					S.remove(teddy, 1.8)
					local top = P + UP * (st.y - 1)
					S.anim(0.6, function(a)
						if teddy.Parent then
							S.place(teddy, CFrame.new(top + (P + UP * 1.6 - top) * a * a) * CFrame.Angles(0, a * 4, 0))
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUMP!", c = cP, size = 1.2 })
						S.say(teddy, "PREMIO DI CONSOLAZIONE!", cA, 0.9)
						S.fx("poof", { c = cP, pos = P + UP, r = 3.5 })
						S.hit(u, P, 3.5, 8 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = rec })
						G.after(0.8, function()
							if teddy.Parent then
								S.fade(teddy, 0.3)
							end
						end, "gru orso via")
					end)
				end, "gru ops")
				G.after(3, function()
					S.anim(0.6, function(a)
						st.y = st.y + a * 2
					end)
					for _, p in ipairs({ hub, cable, fingers[1], fingers[2], fingers[3] }) do
						if p.Parent then
							S.fade(p, 0.6)
						end
					end
				end, "gru via")
			end, "gru peluche")
		end,
	}
end
