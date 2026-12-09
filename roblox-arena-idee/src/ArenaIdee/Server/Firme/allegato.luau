-- ALLEGATO (stella O, bomb): l'allegato da tre giga che si attacca e scoppia resta. In piu' un FILE piccolo
-- piccolo con l'angolo piegato e la scritta ".ZIP" salta in testa al nemico e ci resta appiccicato.
-- "DECOMPRESSIONE...": a ogni scatto si gonfia come un cuscino, "1 GIGA", "2 GIGA", "3 GIGA", e l'angolo
-- piegato sbatte come un'orecchia. Poi "TROPPO PESANTE!": gli scivola giu' dalla testa, si pianta a terra
-- (il cerchio e' l'avviso) e scoppia sparando fuori di tutto: una sedia, uno scatolone e mille fogli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 238, 245)
	local BLUE = Color3.fromRGB(80, 170, 255)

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
			local cP = item.colors[1] or PAPER
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cB)
			local L = 3.6
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local sheet = S.part({ size = Vector3.new(1.4, 1.8, 0.3), color = cP, life = L })
				local band = S.part({ size = Vector3.new(1.42, 0.5, 0.32), color = cB, neon = true, life = L })
				local ear = S.part({ shape = "Wedge", size = Vector3.new(0.32, 0.5, 0.5), color = cB, life = L })
				-- s: grandezza, pos: dove sta (nil = in testa al nemico), flop: l'orecchia che sbatte
				local st = { s = 1, pos = G.pos(u) + UP * 3, stuck = false, flop = 0 }
				local face = G.flatDir(G.pos(e), G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				S.loop(function(dt, t)
					if not sheet.Parent then
						return false
					end
					if st.stuck and e.alive then
						st.pos = G.pos(e) + UP * (3.6 + st.s * 0.9)
					end
					local s = st.s
					local cf = CFrame.lookAt(st.pos, st.pos + face) * CFrame.Angles(0, 0, math.sin(t * 8) * 0.08)
					sheet.Size = Vector3.new(1.4 * s, 1.8 * s, 0.3 + 0.5 * (s - 1))
					sheet.CFrame = cf
					band.Size = Vector3.new(1.42 * s, 0.5 * s, 0.32 + 0.5 * (s - 1))
					band.CFrame = cf * CFrame.new(0, -0.3 * s, 0)
					ear.Size = Vector3.new(0.32 + 0.5 * (s - 1), 0.5 * s, 0.5 * s)
					local fl = math.sin(t * 18) * 0.5 * st.flop
					ear.CFrame = cf * CFrame.new(0.45 * s, 0.65 * s, 0) * CFrame.Angles(0, fl, 0) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, L)
				local from = st.pos
				S.anim(0.4, function(a)
					if e.alive then
						st.pos = from:Lerp(G.pos(e) + UP * 4.5, a) + UP * math.sin(a * math.pi) * 4
					end
				end, function()
					st.stuck = true
					S.show("label", st.pos + UP * 2, { tx = ".ZIP", c = cB, size = 0.8 })
					S.say(sheet, "DECOMPRESSIONE...", cB, 0.6)
				end)
				local steps = { { 0.7, 1.6, "1 GIGA" }, { 1.05, 2.2, "2 GIGA" }, { 1.4, 2.9, "3 GIGA" } }
				for i = 1, 3 do
					local sp = steps[i]
					G.after(sp[1], function()
						if not sheet.Parent then
							return
						end
						local s0 = st.s
						st.flop = 1
						S.anim(0.2, function(a)
							st.s = s0 + (sp[2] - s0) * S.ease.back(a)
						end)
						S.show("label", st.pos + UP * (2 + sp[2]), { tx = sp[3], c = cB, size = 0.7 + i * 0.15 })
					end, "allegato gonfia")
				end
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.stuck = false
					local Q = S.ground(st.pos)
					local p0 = st.pos
					S.say(Q + UP * 7, "TROPPO PESANTE!", cB, 0.8)
					S.warn(Q, 5.5, 0.7, c)
					if e.alive and (G.pos(e) - p0).Magnitude < 8 then
						S.status(e, "slow", 1)
					end
					S.anim(0.25, function(a)
						st.pos = p0:Lerp(Q + UP * 2.6, a * a)
					end, function()
						S.fx("thud", { pos = Q, r = 3 })
					end)
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pop", { c = cP, pos = Q + UP * 2, r = 5 })
						S.show("props", Q + UP * 2, { mode = "cube", c = cP, c2 = cB, n = 12 })
						S.show("confetti", Q + UP * 3, { c = cP, c2 = cB, n = 20 })
						S.hit(u, Q, 5.5, 11 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
						S.remove(sheet)
						S.remove(band)
						S.remove(ear)
						local junk = { S.prop("chair", "office", { cB, cP }, 2.4), S.prop("box", "cardboard", { Color3.fromRGB(190, 140, 90) }, 1.8) }
						for j = 1, 2 do
							local m = junk[j]
							if m then
								local a = j * math.pi + math.random() * 1.5
								S.fly(m, Q + UP * 2, S.ground(Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 7), 0.7, 6, function()
									S.fade(m, 0.4)
								end, 1)
								S.remove(m, 1.6)
							end
						end
					end, "allegato scoppia")
				end, "allegato cade")
			end, "allegato")
		end,
	}
end
