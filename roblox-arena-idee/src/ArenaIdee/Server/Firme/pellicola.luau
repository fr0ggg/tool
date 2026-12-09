-- PELLICOLA (stella M, throw): la bobina che rotola e lega i piedi resta. In piu' una BOBINA GIGANTE si
-- pianta accanto a te e proietta un fascio di luce sul nemico; ai suoi lati scorrono due bordi di pellicola
-- coi buchini, come se fosse dentro un film (il cerchio e' l'avviso). Ma la pellicola si inceppa e il film
-- salta: lui scatta avanti e indietro, "TAC! TAC! TAC!", sempre nello stesso fotogramma. Alla fine
-- l'immagine scorre via verso l'alto, "SALTA IL FOTOGRAMMA!", e il nemico se ne va in aria con lei.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(235, 230, 210)
	local BEAM = Color3.fromRGB(255, 250, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or Color3.fromRGB(25, 25, 30)
			local cR = item.colors[2] or Color3.fromRGB(190, 195, 205)
			local c = G.fxColor(item.fx, FRAME)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local R = O + d * 2.5 + side * 2.5 + UP * 3
				local reel = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 5, 5), color = cR, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), color = cF, life = L })
				local beam = S.part({ size = Vector3.new(1, 1, 1), color = BEAM, neon = true, transp = 0.75, life = L })
				-- i due bordi della pellicola ai lati del nemico, con i buchini
				local strips, holes = {}, {}
				for i = 1, 2 do
					strips[i] = S.part({ size = Vector3.new(0.2, 7, 1.3), color = cF, life = L })
					for j = 1, 3 do
						holes[#holes + 1] = { s = i, j = j, p = S.part({ size = Vector3.new(0.25, 0.6, 0.5), color = FRAME, neon = true, life = L }) }
					end
				end
				-- roll: giro della bobina; scroll: scorrimento dei bordi; jig: sobbalzo; lift: immagine che sale
				local st = { roll = 0, scroll = 0, jig = 0, lift = 0, grow = 0 }
				S.loop(function(dt, t)
					if not reel.Parent then
						return false
					end
					st.roll = st.roll + dt * 6
					st.scroll = st.scroll + dt * 4
					reel.CFrame = CFrame.lookAt(R, R + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll, 0, 0)
					hub.CFrame = reel.CFrame
					local F = P + d * st.jig + UP * (3.5 + st.lift)
					local len = math.max(0.5, (F - R).Magnitude * st.grow)
					beam.Size = Vector3.new(1 + 3 * st.grow, 1 + 3 * st.grow, len)
					beam.CFrame = CFrame.lookAt(R, F) * CFrame.new(0, 0, -len / 2)
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						strips[i].CFrame = S.face(F + side * s * 2.6, d)
					end
					for h = 1, #holes do
						local ho = holes[h]
						local s = (ho.s == 1) and 1 or -1
						local y = ((ho.j * 2.3 + st.scroll) % 6.9) - 3.45
						ho.p.CFrame = S.face(F + side * s * 2.6 + UP * y, d)
					end
					return S.alive(rec)
				end, L)
				S.say(reel, "SI PROIETTA!", cR, 0.6)
				S.anim(0.3, function(a)
					st.grow = a
				end)
				S.warn(P, 3.5, 1.1, c)
				-- il film salta: avanti e indietro nello stesso fotogramma
				local jumps = { 0.75, 1.0, 1.25 }
				for n = 1, 3 do
					S.seq({ { jumps[n], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local s = (n % 2 == 1) and -1 or 1
						st.jig = s * 1.5
						st.scroll = st.scroll + 2
						S.show("label", P + UP * 7 + side * (n - 2) * 1.5, { tx = "TAC!", c = FRAME, size = 0.8 + n * 0.1 })
						if e and e.alive then
							G.pull(e, d * (s * 2.5))
						end
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = rec })
					end } })
				end
				S.seq({
					{ 1.4, function()
						st.jig = 0
						S.warn(P, 3.5, 0.6, c)
						S.say(reel, "SI E' INCEPPATA!", FRAME, 0.5)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SALTA IL FOTOGRAMMA!", c = FRAME, size = 1.1 })
						S.show("glyphs", P + UP * 4, { tx = "?!", c = FRAME, n = 4, mode = "rise" })
						S.anim(0.4, function(a)
							st.lift = 9 * a * a
						end)
						local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 6, up = 28, slow = 1.5, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.2, 1, u)
						end
					end },
					{ 2.6, function()
						S.say(reel, "FINE PRIMO TEMPO!", cR, 0.5)
						for _, p in ipairs({ reel, hub, beam, strips[1], strips[2] }) do
							S.fade(p, 0.3)
						end
						for h = 1, #holes do
							S.fade(holes[h].p, 0.3)
						end
					end },
				})
			end, "pellicola")
		end,
	}
end
