-- BANDIERA DEL TRAGUARDO (stella M, costruzione): il palo che ti rimette a nuovo resta. In piu' accanto a te
-- si pianta un secondo palo e la bandiera a scacchi sale in cima, "TIN-TIN-TIN!". Poi parte il CONTEGGIO
-- DEI PUNTI di fine livello: dalla bandiera schizzano tre blocchi di punteggio, "+100", "+500" e "+1000!",
-- sempre piu' grossi, che cadono sul nemico (ognuno col suo cerchio d'avviso). Finale: "LIVELLO COMPLETATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SCORES = { { tx = "+100", s = 1.2, dmg = 4 }, { tx = "+500", s = 1.7, dmg = 5 }, { tx = "+1000!", s = 2.4, dmg = 8 } }
	local H = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cK = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, GOLD)
			local L = 3.6
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local F = S.ground(G.pos(u) + side * 4)
			S.part({ shape = "Cylinder", size = Vector3.new(H, 0.4, 0.4), color = WHITE, mat = "Metal", cf = CFrame.new(F + UP * H / 2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
			local knob = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, cf = CFrame.new(F + UP * (H + 0.3)), life = L })
			S.fx("uproot", { pos = F, r = 1.5 })
			local flag = {}
			for i = 1, 4 do
				flag[i] = S.part({ size = Vector3.new(1.3, 1.1, 0.15), color = (i == 1 or i == 4) and cW or cK, life = L })
			end
			local st = { h = 1.5 }
			S.loop(function(dt, t)
				if not flag[1].Parent then
					return false
				end
				local base = CFrame.lookAt(F + UP * st.h, F + UP * st.h + dir)
				for i = 1, 4 do
					local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
					local wave = math.sin(t * 8 + col * 1.5) * 0.25
					flag[i].CFrame = base * CFrame.new(-side:Dot(base.RightVector) * 0 + 0.85 + col * 1.3, -row * 1.1, wave)
				end
				return S.alive(rec)
			end, L)
			S.anim(0.6, function(a)
				st.h = 1.5 + (H - 1.5) * a
			end)
			S.say(knob, "TIN-TIN-TIN!", c, 0.6)
			for i = 1, 3 do
				local sc = SCORES[i]
				G.after(0.75 + (i - 1) * 0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					local r = 2.5 + sc.s
					S.warn(P, r, 0.65, c)
					local blk = S.part({ size = Vector3.new(sc.s * 1.6, sc.s, sc.s * 0.6), color = (i == 3) and c or cW, neon = i == 3, life = 2 })
					local from = F + UP * H
					S.say(blk, sc.tx, (i == 3) and cK or c, 0.8)
					S.fly(blk, from, P + UP * sc.s / 2, 0.65, 7, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 4, { tx = sc.tx, c = c, size = 0.7 + i * 0.2 })
						S.show("props", P + UP, { c = cW, n = 3 + i, mode = "cube" })
						S.hit(u, P, r, sc.dmg * k, { knock = 10 + i * 5, up = (i == 3) and 16 or 4, fx = item.fx, bag = rec })
						S.fade(blk, 0.3)
					end, 1)
				end, "bandiera_traguardo punti")
			end
			G.after(2.75, function()
				S.show("label", F + UP * (H + 3), { tx = "LIVELLO COMPLETATO!", c = c, size = 1.1 })
				S.show("firework", F + UP * H, { c = c, c2 = cW })
			end, "bandiera_traguardo fine")
		end,
	}
end
