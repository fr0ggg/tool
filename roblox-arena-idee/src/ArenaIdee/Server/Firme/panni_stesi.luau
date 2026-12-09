-- PANNI STESI (stella Q, trap): le trappole dove i nemici si impigliano nel bucato restano. In piu' accanto
-- al nemico spuntano due pali con il FILO DEL BUCATO: maglietta, maniche, pantaloni e due calzini ballano al
-- vento, "FIUUU!", poi saltano giu' uno alla volta e si montano da soli in un OMINO DI BUCATO senza nessuno
-- dentro. Lui si sgranchisce, prende la rincorsa (la striscia accesa e' l'avviso) e fa due belle RUOTE da
-- ginnasta proprio attraverso il nemico: "UNA... RUOTA!". All'arrivo gli gira la testa e si smonta: ogni
-- panno torna di volo sul filo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local ROPE = Color3.fromRGB(235, 235, 225)
	local JEANS = Color3.fromRGB(70, 100, 170)
	local SOCK = Color3.fromRGB(255, 160, 60)
	-- i pezzi dell'omino: misura, posto nel corpo (x, y) e inclinazione
	local PCS = {
		{ size = Vector3.new(1.8, 2, 0.15), x = 0, y = 1, z = 0, col = 1 },
		{ size = Vector3.new(0.5, 1.8, 0.15), x = -1.25, y = 2.3, z = 0.5, col = 1 },
		{ size = Vector3.new(0.5, 1.8, 0.15), x = 1.25, y = 2.3, z = -0.5, col = 1 },
		{ size = Vector3.new(0.75, 2.1, 0.15), x = -0.55, y = -0.95, z = -0.25, col = 2 },
		{ size = Vector3.new(0.75, 2.1, 0.15), x = 0.55, y = -0.95, z = 0.25, col = 2 },
		{ size = Vector3.new(0.7, 0.6, 0.2), x = -0.95, y = -2.15, z = 0, col = 3 },
		{ size = Vector3.new(0.7, 0.6, 0.2), x = 0.95, y = -2.15, z = 0, col = 3 },
	}

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(0.15, 0.15, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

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
			local c1 = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local c2 = item.colors[2] or Color3.fromRGB(120, 190, 240)
			local cols = { c2, JEANS, SOCK }
			local c = G.fxColor(item.fx, c2)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local s = Vector3.new(-d.Z, 0, d.X)
				local Q = P + s * 7
				local E = P - s * 6
				local L = 4
				local poles, ropes, pcs = {}, {}, {}
				for j = 1, 2 do
					poles[j] = S.part({ size = Vector3.new(0.5, 7, 0.5), color = WOOD, mat = "Wood", life = L })
					ropes[j] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = L })
				end
				for i = 1, #PCS do
					pcs[i] = S.part({ size = PCS[i].size, color = cols[PCS[i].col], mat = "Fabric", life = L })
				end
				-- bl[i]: 0 = appeso al filo, 1 = al suo posto nell'omino
				local bl = {}
				for i = 1, #PCS do
					bl[i] = 0
				end
				local st = { y = -7, wind = 0.3, C = Q + UP * 2.5, rot = 0, wob = 0, stop = false }
				S.loop(function(dt, t)
					if st.stop or not poles[1].Parent then
						return false
					end
					local A = Q - d * 5 + UP * (6.6 + st.y)
					local B = Q + d * 5 + UP * (6.6 + st.y)
					poles[1].CFrame = S.face(Q - d * 5 + UP * (3.5 + st.y), s)
					poles[2].CFrame = S.face(Q + d * 5 + UP * (3.5 + st.y), s)
					local M = (A + B) / 2 - UP * 0.8
					bar(ropes[1], A, M)
					bar(ropes[2], M, B)
					local body = CFrame.lookAt(st.C, st.C - d) * CFrame.Angles(0, 0, st.rot + math.sin(t * 9) * st.wob)
					for i = 1, #PCS do
						local pc = PCS[i]
						local f = 0.1 + (i - 1) * 0.13
						local q = (f < 0.5) and A:Lerp(M, f * 2) or M:Lerp(B, (f - 0.5) * 2)
						local sw = math.sin(t * 9 + i * 1.7) * st.wind
						local hang = CFrame.lookAt(q, q + s) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -pc.size.Y / 2, 0)
						local man = body * CFrame.new(pc.x, pc.y, 0) * CFrame.Angles(0, 0, pc.z)
						pcs[i].CFrame = (bl[i] <= 0) and hang or hang:Lerp(man, bl[i])
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -7 * (1 - S.ease.back(a))
				end)
				S.say(Q + UP * 9, "FIUUU!", ROPE, 0.6)
				-- i panni saltano giu' uno alla volta e si montano
				for i = 1, #PCS do
					G.after(0.45 + (i - 1) * 0.08, function()
						S.anim(0.3, function(a)
							bl[i] = S.ease.out(a)
						end)
					end, "panni salto")
				end
				S.seq({
					{ 0.35, function()
						st.wind = 1
					end },
					{ 1.1, function()
						st.wind = 0
						S.say(Q + UP * 6.5, "OMINO DI BUCATO!", c2, 0.8)
						S.anim(0.25, function(a)
							st.C = Q + UP * (2.5 + math.sin(a * math.pi) * 1.2)
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- l'avviso: la corsia della ruota, da lui fino oltre il nemico
						local mid = (Q + E) / 2
						S.part({ size = Vector3.new(3, 0.1, (E - Q).Magnitude), color = c, neon = true, transp = 0.5, life = 0.75,
							cf = CFrame.lookAt(mid + UP * 0.08, E + UP * 0.08) })
						S.warn(P, 3, 0.7, c)
						S.say(Q + UP * 6.5, "UNA...", c1, 0.6)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "RUOTA!", c = c2, size = 1.4 })
						local seen = {}
						local last = st.C
						S.anim(0.8, function(a)
							st.C = Q:Lerp(E, a) + UP * (2.5 + math.abs(math.sin(a * math.pi * 2)) * 0.6)
							st.rot = -a * math.pi * 4
							if S.alive(rec) and u.alive then
								local got = S.sweep(u, last, st.C, 2.6, 8 * k, { knock = 10, up = 10, fx = item.fx, bag = rec }, seen)
								for i = 1, #got do
									if got[i].alive then
										S.status(got[i], "confuse", 1.2, 1, u)
									end
								end
							end
							last = st.C
						end, function()
							st.rot = 0
							st.wob = 0.25
							S.say(E + UP * 6, "GIRA TUTTO...", c1, 0.7)
						end)
					end },
					{ 3.3, function()
						-- si smonta: ogni panno torna sul filo
						st.wob = 0
						for i = 1, #PCS do
							G.after((i - 1) * 0.05, function()
								S.anim(0.35, function(a)
									bl[i] = 1 - a
								end)
							end, "panni ritorno")
						end
						S.show("sparkle", Q + UP * 5, { c = c1, n = 6 })
					end },
					{ 3.75, function()
						st.stop = true
						for j = 1, 2 do
							S.fade(poles[j], 0.25)
							S.fade(ropes[j], 0.25)
						end
						for i = 1, #PCS do
							S.fade(pcs[i], 0.25)
						end
					end },
				})
			end, "panni_stesi")
		end,
	}
end
