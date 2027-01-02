-- DRUM MACHINE (stella P, build): la macchina dei ritmi che spara colpi a tempo resta. In piu' ne salta
-- fuori una sorellina che va a ritmo da sola: "UNZ! UNZ! UNZ! UNZ!", quattro saltelli precisi verso il
-- nemico, uno per battuta, coi quattro tasti sopra che si accendono a turno. Arrivata li' attacca la
-- "RULLATA!": trema tutta, i tasti impazziscono, "TA-TA-TA-TA" (il cerchio e' l'avviso)... e chiude la
-- battuta saltandogli addosso: "BUM-CIAK!". Poi torna indietro a tempo, soddisfatta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLK = Color3.fromRGB(30, 30, 35)
	local PADS = { Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 200, 40), Color3.fromRGB(60, 220, 120), Color3.fromRGB(60, 160, 255) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLK
			local cN = item.colors[2] or Color3.fromRGB(255, 50, 70)
			local c = G.fxColor(item.fx, cN)
			local L = 4.1
			local side0 = Vector3.new(-dir.Z, 0, dir.X)
			local box = S.part({ size = Vector3.new(3.4, 1.6, 2.4), color = cB, life = L })
			local strip = S.part({ size = Vector3.new(3.5, 0.3, 2.5), color = cN, neon = true, life = L })
			local pads = {}
			for i = 1, 4 do
				pads[i] = S.part({ size = Vector3.new(0.65, 0.2, 0.65), color = PADS[i], transp = 0.5, life = L })
			end
			local st = { p = S.ground(G.pos(u) - side0 * 3) + UP * 0.8, d = dir, lit = 0, jit = 0, tilt = 0 }
			S.loop(function(dt, t)
				if not box.Parent then
					return false
				end
				local p = st.p + Vector3.new(math.sin(t * 50) * st.jit, 0, math.cos(t * 43) * st.jit)
				local cf = CFrame.lookAt(p, p + st.d) * CFrame.Angles(st.tilt, 0, 0)
				box.CFrame = cf
				strip.CFrame = cf * CFrame.new(0, -0.55, 0)
				for i = 1, 4 do
					pads[i].CFrame = cf * CFrame.new((i - 2.5) * 0.8, 0.85, 0.2)
					pads[i].Transparency = (st.lit == i or st.lit == 5) and 0 or 0.55
					pads[i].Material = (st.lit == i or st.lit == 5) and Enum.Material.Neon or Enum.Material.SmoothPlastic
				end
				return S.alive(rec)
			end, L)
			S.fx("spawn", { c = cN, pos = st.p, r = 2 })
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = st.p
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.d = d
				local stop = P - d * 4.5 + UP * 0.8
				S.say(box, "UN, DUE, TRE, QUATTRO!", cN, 0.6)
				-- quattro saltelli a tempo, uno per battuta
				for i = 1, 4 do
					G.after(0.1 + (i - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.p
						local to = A:Lerp(stop, i / 4)
						st.lit = i
						S.anim(0.3, function(a)
							st.p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 2
							st.tilt = math.sin(a * math.pi) * 0.25
						end, function()
							S.show("label", to + UP * 3, { tx = "UNZ!", c = PADS[i], size = 0.8 })
							S.fx("thud", { pos = to, r = 2 })
						end)
					end, "drum passo")
				end
				-- la rullata: trema, i tasti impazziscono
				local Q = P
				G.after(1.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					Q = S.ground(e and e.alive and G.pos(e) or P)
					st.jit = 0.2
					S.say(box, "RULLATA!", cN, 0.7)
					S.warn(Q, 5, 0.95, c)
					for j = 1, 4 do
						G.after(j * 0.15, function()
							st.lit = j
							S.show("label", st.p + UP * (3 + j * 0.5), { tx = "TA!", c = PADS[j], size = 0.6 })
						end, "drum rullata")
					end
				end, "drum rullata")
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.jit = 0
					st.lit = 5
					local from = st.p
					S.anim(0.25, function(a)
						st.p = from:Lerp(Q + UP * 1.2, a) + UP * math.sin(a * math.pi) * 5
						st.tilt = -a * 6.28
					end, function()
						if not u.alive then
							return
						end
						st.tilt = 0
						S.show("label", Q + UP * 7, { tx = "BUM-CIAK!", c = c, size = 1.4 })
						S.show("ring", Q + UP * 1, { c = c, n = 3 })
						S.shake(Q, 1)
						S.hit(u, Q, 5, 9 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
					end)
				end, "drum salto")
				G.after(3.1, function()
					st.lit = 0
					local from = st.p
					local back = Q - d * 6 + UP * 0.8
					S.anim(0.35, function(a)
						st.p = from:Lerp(back, a) + UP * math.sin(a * math.pi) * 2.5
					end)
					S.say(box, "TUNZ!", cN, 0.5)
				end, "drum torna")
			end, "drum")
			G.after(3.7, function()
				S.fade(box, 0.3)
				S.fade(strip, 0.3)
				for i = 1, 4 do
					S.fade(pads[i], 0.3)
				end
			end, "drum via")
		end,
	}
end
