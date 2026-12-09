-- ORGANETTO DI BARBERIA (stella M, summon): la scimmietta salta sul nemico e lo tiene come sempre. In piu'
-- accanto a te spunta l'organetto sul carretto: giri la manovella e dalla fessura esce il lungo CARTONE
-- FORATO della musica, "TRRRRR...", che si srotola per terra fino al nemico (il cerchio e' l'avviso). I buchi
-- si accendono uno dopo l'altro e da ognuno salta fuori una nota che corre saltellando sul cartone: "PA! PA!
-- PA!". In fondo le note si uniscono in una NOTA gigante che gli rimbalza addosso: "ACCORDO FINALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 90, 50)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local PAPER = Color3.fromRGB(240, 225, 185)
	local HOLE = Color3.fromRGB(45, 35, 30)
	local NOTES = { Color3.fromRGB(255, 120, 180), Color3.fromRGB(120, 210, 255), Color3.fromRGB(150, 230, 110) }
	local NS = 7

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cR = item.colors[2] or Color3.fromRGB(200, 40, 40)
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local O = A + side * 3 + d * 1
				local T = 3.4
				local ob = CFrame.lookAt(O + UP * 1.8, O + UP * 1.8 + d)
				local box = S.part({ size = Vector3.new(2.4, 2, 1.6), color = cR, cf = ob, life = T })
				S.part({ size = Vector3.new(1.8, 1.2, 0.1), color = GOLD, cf = ob * CFrame.new(0, 0.1, -0.82), life = T })
				S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = WOOD, cf = ob * CFrame.new(1.3, -1.1, 0), life = T })
				local crank = S.part({ size = Vector3.new(0.2, 1, 0.2), color = GOLD, mat = "Metal", life = T })
				-- il cartone forato: segmenti e buchi che compaiono man mano
				local S0 = O + d * 1.2
				local len = math.max(6, (Vector3.new(P.X - S0.X, 0, P.Z - S0.Z)).Magnitude + 1.5)
				local seg = len / NS
				local segs, holes = {}, {}
				for i = 1, NS do
					local m = S.ground(S0 + d * (seg * (i - 0.5))) + UP * 0.06
					segs[i] = S.part({ size = Vector3.new(2.4, 0.08, seg + 0.05), color = PAPER, cf = S.face(m, d), transp = 1, life = T })
					holes[i] = S.part({ size = Vector3.new(0.5, 0.1, 0.35), color = HOLE, cf = S.face(m + side * (((i * 3) % 5) - 2) * 0.4 + UP * 0.02, d), transp = 1, life = T })
				end
				local function holePos(i)
					return holes[i].Position
				end
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					crank.CFrame = ob * CFrame.new(-1.3, 0.2, 0) * CFrame.Angles(t * 9, 0, 0) * CFrame.new(0, 0.4, 0)
					return t < T
				end, T)
				S.fx("spawn", { c = GOLD, pos = O, r = 2.5 })
				S.say(box, "UMPA-PA! UMPA-PA!", GOLD, 0.8)
				S.show("label", O + d * 3 + UP * 3, { tx = "TRRRRR...", c = PAPER, size = 0.8 })
				S.anim(0.6, function(a)
					local n = math.floor(a * NS + 0.999)
					for i = 1, n do
						segs[i].Transparency = 0
						holes[i].Transparency = 0
					end
				end)
				S.warn(P, 3.6, 0.9, c)
				-- tre note saltano fuori dai buchi e corrono saltellando sul cartone
				for j = 1, 3 do
					G.after(0.55 + (j - 1) * 0.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local h = holes[j * 2 - 1]
						if h.Parent then
							h.Color = NOTES[j]
							h.Material = Enum.Material.Neon
						end
						local from = holePos(j * 2 - 1)
						local note = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = NOTES[j], neon = true, life = 2.4 })
						S.anim(0.6, function(a)
							if note.Parent then
								note.CFrame = CFrame.new(from:Lerp(P, a) + UP * (0.5 + math.abs(math.sin(a * math.pi * 3)) * 1.8))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (4 + j * 0.7), { tx = "PA!", c = NOTES[j], size = 0.7 })
							S.hit(u, P, 3.6, 2 * k, { knock = 2, fx = item.fx, bag = rec })
							S.fly(note, note.Position, P + UP * 6, 0.3, 1, function()
								S.remove(note)
							end)
						end)
					end, "organetto nota")
				end
				local big, stem
				S.seq({
					{ 1.65, function()
						if not S.alive(rec) then
							return
						end
						big = S.part({ shape = "Ball", size = Vector3.new(3, 2.4, 2.4), color = GOLD, neon = true, life = 1.6, cf = CFrame.new(P + UP * 8) })
						stem = S.part({ size = Vector3.new(0.4, 4, 0.4), color = GOLD, life = 1.6, cf = CFrame.new(P + UP * 8 + side * 1.3 + UP * 2) })
						S.say(big, "TUTTI INSIEME...", GOLD, 0.6)
						S.warn(P, 4.2, 0.7, c)
					end },
					{ 2.35, function()
						if not (big and S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							if big.Parent then
								big.CFrame = CFrame.new(P + UP * (8 - 6.8 * a))
								stem.CFrame = CFrame.new(P + UP * (8 - 6.8 * a) + side * 1.3 + UP * 2)
							end
						end, function()
							S.show("label", P + UP * 7, { tx = "ACCORDO FINALE!", c = GOLD, size = 1.2 })
							S.show("glyphs", P + UP * 3, { tx = "♪♫", c = NOTES[1], c2 = NOTES[2], n = 8, mode = "rise" })
							S.fx("pulse", { c = c, pos = P, r = 4.2 })
							S.hit(u, P, 4.2, 8 * k, { knock = 14, up = 10, stun = 0.5, fx = item.fx, bag = rec })
							S.fly(big, big.Position, P + UP * 10, 0.5, 0, function()
								S.fade(big, 0.3)
							end)
							S.fade(stem, 0.4)
						end)
						local m = rec.units and rec.units[1] and rec.units[1].model
						if m then
							S.say(m, "APPLAUSI!", cR, 0.6)
						end
					end },
					{ 2.9, function()
						for i = 1, NS do
							S.fade(segs[i], 0.4)
							S.fade(holes[i], 0.4)
						end
					end },
				})
			end, "organetto")
		end,
	}
end
