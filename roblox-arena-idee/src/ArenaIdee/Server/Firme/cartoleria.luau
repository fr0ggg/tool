-- CARTOLERIA (stella P, build): il negozietto che spara matite dalla vetrina resta. In piu' dalla porta
-- esce volando uno stormo di FOGLIETTI ADESIVI colorati che sbattono come farfalle: "PROMEMORIA!". Girano
-- attorno al nemico (il cerchio e' l'avviso) e gli si appiccicano addosso tre alla volta, "STIK! STIK!
-- STIK!", rallentandolo finche' e' tutto un blocchetto colorato. "NON DIMENTICARE!": i foglietti si
-- staccano tutti insieme in una folata e lo sparano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NOTE = { Color3.fromRGB(255, 235, 90), Color3.fromRGB(255, 150, 190), Color3.fromRGB(130, 220, 255), Color3.fromRGB(160, 240, 130) }
	local N = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or NOTE[1]
			local c = G.fxColor(item.fx, cY)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local L = 3.6
				local notes, mode, off = {}, {}, {}
				for i = 1, N do
					notes[i] = S.part({ size = Vector3.new(1.1, 1.1, 0.06), color = (i == 1) and cY or NOTE[(i % 4) + 1], life = L })
					mode[i] = "fly"
					off[i] = Vector3.new(math.cos(i * 2.4) * 1.1, 1 + (i % 3) * 1.1, math.sin(i * 2.4) * 1.1)
				end
				local st = { go = 0, r = 4.5, stuck = nil, blow = 0 }
				local S0 = spot + UP * 4
				S.loop(function(dt, t)
					if not notes[1].Parent then
						return false
					end
					local ctr = S0:Lerp(P + UP * 2.5, S.ease.inOut(st.go))
					local body = (st.stuck and st.stuck.alive) and S.ground(G.pos(st.stuck)) or P
					for i = 1, N do
						local n = notes[i]
						if mode[i] == "fly" then
							local a = i * math.pi * 2 / N + t * 3
							local p = ctr + Vector3.new(math.cos(a) * st.r, math.sin(t * 5 + i) * 0.6, math.sin(a) * st.r)
							n.CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(math.sin(t * 22 + i) * 0.7, 0, 0)
						else
							local p = body + off[i] + off[i] * st.blow * 6 + UP * st.blow * 4
							n.CFrame = CFrame.lookAt(p, p + Vector3.new(off[i].X, 0, off[i].Z)) * CFrame.Angles(0, 0, st.blow * 6 + i)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(S0 + UP * 2, "PROMEMORIA!", cY, 0.8)
				S.anim(0.6, function(a)
					st.go = a
				end, function()
					S.anim(0.6, function(a)
						st.r = 4.5 - 2.5 * a
					end)
				end)
				S.warn(P, 3.2, 1.0, c)
				-- tre volte: tre foglietti si attaccano
				for j = 1, 3 do
					G.after(0.95 + (j - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive and notes[1].Parent) then
							return
						end
						for i = (j - 1) * 3 + 1, j * 3 do
							mode[i] = "stuck"
						end
						S.show("label", P + UP * (5 + j * 0.5), { tx = "STIK!", c = NOTE[j], size = 0.7 + j * 0.1 })
						local n, list = S.hit(u, P, 3.2, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						if n > 0 and not st.stuck then
							st.stuck = list[1].u
						end
					end, "cartoleria stik")
				end
				S.seq({
					{ 2.15, function()
						S.warn(P, 4, 0.65, c)
						S.say(P + UP * 7, "NON DIMENTICARE!", cY, 0.6)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.5, function(a)
							st.blow = a
						end)
						S.show("confetti", P + UP * 3, { c = NOTE[1], c2 = NOTE[3], n = 12 })
						S.show("label", P + UP * 7, { tx = "FRRRT!", c = cY, size = 1.1 })
						S.hit(u, P, 4, 8 * k, { knock = 10, up = 12, fx = item.fx, bag = rec })
						for i = 1, N do
							S.fade(notes[i], 0.6)
						end
					end },
				})
			end, "cartoleria")
		end,
	}
end
