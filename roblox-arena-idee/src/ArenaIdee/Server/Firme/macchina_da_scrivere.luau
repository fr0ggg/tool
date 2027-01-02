-- MACCHINA DA SCRIVERE (stella M, shoot): le raffiche di lettere di piombo restano. In piu' sotto il nemico
-- si stende la riga di un foglio gigante e un martelletto coi caratteri comincia a battere lungo la riga,
-- una lettera dopo l'altra: "TIC! TIC! TIC!" (ogni lettera ha il suo cerchietto d'avviso e resta stampata
-- per terra). A fine riga suona il campanello: "DING!", e il foglio torna a capo di scatto scorrendo di lato
-- e si porta via il nemico, lettere comprese.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local INK = Color3.fromRGB(30, 30, 35)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local LETTERS = { "T", "O", "C", "!" }
	local XS = { -3.3, -1.1, 1.1, 3.3 }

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[2] or Color3.fromRGB(190, 190, 200)
			local c = G.fxColor(item.fx, INK)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local strip = S.part({ size = Vector3.new(15, 0.1, 3.4), color = PAPER, life = L })
				local roller = S.part({ shape = "Cylinder", size = Vector3.new(15, 1.2, 1.2), color = INK, life = L })
				local arm = S.part({ size = Vector3.new(0.35, 0.35, 5), color = cA, mat = "Metal", life = L })
				local head = S.part({ size = Vector3.new(1.4, 0.5, 1.4), color = INK, mat = "Metal", life = L })
				local bell = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = GOLD, mat = "Metal", life = L })
				local st = { x = XS[1], ang = 0.2, slide = 0 }
				local stamps = {}
				S.loop(function()
					if not strip.Parent then
						return false
					end
					local sh = side * st.slide
					local base = CFrame.lookAt(P + sh + UP * 0.08, P + sh + UP * 0.08 + side)
					strip.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
					roller.CFrame = CFrame.lookAt(P + sh + d * 2.3 + UP * 0.6, P + sh + d * 2.3 + UP * 0.6 + d)
					bell.CFrame = CFrame.new(P + sh + side * 8 + UP * 1.5)
					for i = 1, #stamps do
						local s = stamps[i]
						if s.p.Parent then
							s.p.CFrame = CFrame.lookAt(P + sh + side * s.x + UP * 0.15, P + sh + side * s.x + UP * 0.15 + d)
						end
					end
					-- il martelletto: perno dal lato di chi spara, ruota fino a battere sulla riga
					local pivot = P + side * st.x - d * 5 + UP * 0.6
					local tip = pivot + (UP * math.cos(st.ang) + d * math.sin(st.ang)) * 5
					arm.CFrame = CFrame.lookAt((pivot + tip) / 2, tip)
					head.CFrame = CFrame.lookAt(tip, tip + d)
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = PAPER, pos = P, r = 4 })
				S.say(P + UP * 8, "TIC TIC TIC...", INK, 0.8)
				local function strike(i)
					local x = XS[i]
					local at = P + side * x
					S.warn(at, 2.2, 0.55, c)
					G.after(0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.x = x
						S.anim(0.1, function(a)
							st.ang = 0.2 + (math.pi / 2 - 0.2) * a
						end, function()
							S.anim(0.15, function(a)
								st.ang = math.pi / 2 - (math.pi / 2 - 0.2) * a
							end)
						end)
						G.after(0.1, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local tile = S.part({ size = Vector3.new(1.3, 0.08, 1.3), color = INK, life = L })
							stamps[#stamps + 1] = { p = tile, x = x }
							S.show("label", at + UP * 4, { tx = LETTERS[i], c = INK, size = 1 })
							S.shake(at, 0.2)
							S.hit(u, at, 2.2, 3 * k, { knock = 3, fx = item.fx, bag = rec })
						end, "macchina tic")
					end, "macchina lettera")
				end
				S.seq({
					{ 0.05, function() strike(1) end },
					{ 0.35, function() strike(2) end },
					{ 0.65, function() strike(3) end },
					{ 0.95, function() strike(4) end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + side * 8 + UP * 4, { tx = "DING!", c = GOLD, size = 1.3 })
						S.show("ring", P + side * 8 + UP * 1.5, { c = GOLD, r = 2, n = 2 })
						S.spin(bell, 2, 0.4)
						S.warn(P, 3.6, 0.65, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.slide = 12 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "A CAPO!", c = INK, size = 1.3 })
						S.hit(u, P - side * 3, 6.6, 8 * k, { knock = 24, up = 6, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						for _, p in ipairs({ strip, roller, arm, head, bell }) do
							S.fade(p, 0.35)
						end
						for i = 1, #stamps do
							if stamps[i].p.Parent then
								S.fade(stamps[i].p, 0.35)
							end
						end
					end },
				})
			end, "macchina da scrivere")
		end,
	}
end
