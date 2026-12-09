-- AIUOLA (stella S, build): l'aiuola fiorita che ridà le forze a chi le sta vicino resta. In piu' sotto i
-- piedi del nemico sboccia un'aiuola tonda col cartello "VIETATO CALPESTARE!". Sei fiori con gli occhi lo
-- fissano e girano la testa per seguirlo: se si muove dentro l'aiuola, ogni passo fa strillare un fiore,
-- "AHI!", e lo punzecchia. Poi il tulipano fischia "FIIIT!", i fiori si tirano indietro come molle (il
-- cerchio e' l'avviso) e "FUORI DALL'AIUOLA!": una raffica di petali lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOIL = Color3.fromRGB(105, 70, 45)
	local STEM = Color3.fromRGB(70, 150, 55)
	local WOOD = Color3.fromRGB(160, 115, 70)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local PETALS = {
		Color3.fromRGB(255, 120, 170),
		Color3.fromRGB(255, 215, 60),
		Color3.fromRGB(170, 120, 255),
	}
	local R = 3.6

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[2] or PETALS[1]
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local bed = S.part({ shape = "Cylinder", size = Vector3.new(0.25, R * 2 + 1, R * 2 + 1), color = SOIL, mat = "Ground", life = L, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				local S0 = P - d * (R + 1.2)
				local post = S.part({ size = Vector3.new(0.3, 3, 0.3), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(S0 + UP * 1.5) })
				local board = S.part({ size = Vector3.new(2.6, 1.2, 0.2), color = Color3.fromRGB(245, 240, 220), mat = "Wood", life = L, cf = S.face(S0 + UP * 3, -d) })
				local fl = {}
				for i = 1, 6 do
					local a = i * math.pi / 3
					local f = { home = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R }
					f.stem = S.part({ size = Vector3.new(0.25, 2.2, 0.25), color = STEM, life = L })
					f.head = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = (i == 1) and cP or PETALS[(i % 3) + 1], life = L })
					f.eye = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK, life = L })
					fl[i] = f
				end
				-- grow: i fiori spuntano, lean: si tirano indietro (+) o scattano avanti (-), look: chi fissano
				local st = { grow = 0, lean = 0, look = P, steps = 0, last = e and G.pos(e) or P, armed = false }
				S.loop(function(dt, t)
					if not bed.Parent then
						return false
					end
					if e and e.alive then
						local q = G.pos(e)
						st.look = q
						if st.armed and st.steps < 3 and (q - P).Magnitude < R + 1 and (q - st.last).Magnitude > 2.5 then
							st.steps = st.steps + 1
							st.last = q
							local f = fl[st.steps * 2]
							S.say(f.head, "AHI!", PETALS[1], 0.4)
							S.hitOne(u, e, 2 * k, { knock = 4, fx = item.fx, bag = rec })
						end
					end
					for i = 1, 6 do
						local f = fl[i]
						local inw = G.flatDir(f.home, st.look)
						if inw.Magnitude < 0.1 then
							inw = G.flatDir(f.home, P)
						end
						local base = CFrame.lookAt(f.home, f.home + inw) * CFrame.Angles(st.lean, 0, 0)
						local h = 2.2 * st.grow
						f.stem.CFrame = base * CFrame.new(0, h * 0.5, 0)
						local hc = base * CFrame.new(0, h + 0.3, 0)
						f.head.CFrame = hc * CFrame.Angles(0, math.pi / 2, 0)
						f.eye.CFrame = hc * CFrame.new(0, 0.1, -0.2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(board, "VIETATO CALPESTARE!", Color3.fromRGB(200, 40, 40), 1)
				S.warn(P, R, 0.6, c)
				G.after(0.6, function()
					st.armed = true
					S.say(fl[3].head, "TI TENGO D'OCCHIO...", cP, 0.7)
				end, "aiuola guardia")
				S.seq({
					{ 1.0, function()
						S.say(fl[1].head, "FIIIT!", PETALS[2], 0.5)
						S.show("ring", P + UP * 2, { c = PETALS[2], r = R })
						S.warn(P, R + 0.6, 0.75, c)
						S.anim(0.5, function(a)
							st.lean = 0.7 * S.ease.out(a)
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FUORI DALL'AIUOLA!", c = cP, size = 1.2 })
						S.show("confetti", P + UP * 2, { c = PETALS[1], c2 = PETALS[2], n = 18 })
						S.anim(0.15, function(a)
							st.lean = 0.7 - 1.3 * a
						end)
						S.hit(u, P, R + 0.6, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						S.anim(0.3, function(a)
							st.lean = -0.6 * (1 - a)
						end)
						S.say(fl[2].head, "E NON TORNARE!", PETALS[3], 0.6)
					end },
					{ 2.7, function()
						S.fade(bed, 0.3)
						S.fade(post, 0.3)
						S.fade(board, 0.3)
						for i = 1, 6 do
							S.fade(fl[i].stem, 0.3)
							S.fade(fl[i].head, 0.3)
							S.fade(fl[i].eye, 0.3)
						end
					end },
				})
			end, "aiuola")
		end,
	}
end
