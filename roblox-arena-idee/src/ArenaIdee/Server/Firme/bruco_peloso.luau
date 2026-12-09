-- BRUCO PELOSO (stella N, throw): il bruchetto che ti si attacca e fa grattare resta, come sempre. In piu'
-- accanto al nemico si siede un BRUCONE PELOSO coi ferri da calza: "FA FREDDINO, EH?". Con tutte quelle
-- zampette lavora a maglia velocissimo, "CLIC CLIC CLIC!", e sotto i ferri cresce una sciarpa a righe.
-- Poi la lancia (il cerchio e' l'avviso) e gliela avvolge al collo: "TI STA BENISSIMO!". Peccato che sia
-- fatta col suo pelo: "PRUDE! PRUDE!", il nemico si gratta tutto confuso. Alla fine il bruco se la riprende.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(235, 130, 40)
	local BLACK = Color3.fromRGB(40, 35, 30)
	local NEEDLE = Color3.fromRGB(200, 200, 210)
	local NB, NSC = 5, 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or ORANGE
			local c2 = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, c1)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				print("DBG start", e and G.pos(e), G.pos(u))
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + side * 4.5 - d * 1
				local L = 3.8
				local body, scarf = {}, {}
				for i = 1, NB do
					local s = 1.5 - i * 0.12
					body[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
				end
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c2, mat = "Fabric", life = L })
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.new(1, 1, 1), life = L })
				end
				local nd = {}
				for i = 1, 2 do
					nd[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.12, 0.12), color = NEEDLE, mat = "Metal", life = L })
				end
				for i = 1, NSC do
					scarf[i] = S.part({ size = Vector3.new(1.1, 0.6, 0.25), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", transp = 1, life = L })
				end
				-- n = righe gia' fatte, click = ferri che battono, wrap = chi ha la sciarpa, sway = dondolio
				local look = CFrame.lookAt(A, A - side)
				local st = { n = 0, click = 0, wrap = nil, fly = nil, gone = false }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					-- il bruco seduto in piedi come una S, che ondeggia
					for i = 1, NB do
						local h = (NB - i) * 0.75
						body[i].CFrame = look * CFrame.new(math.sin(t * 3 + i) * 0.15, h + 0.6, (i - 1) * 0.35)
					end
					local hc = look * CFrame.new(0, NB * 0.75 + 0.5, -0.3)
					head.CFrame = hc
					eyes[1].CFrame = hc * CFrame.new(-0.3, 0.2, -0.55)
					eyes[2].CFrame = hc * CFrame.new(0.3, 0.2, -0.55)
					local cl = math.sin(st.click * t * 30) * 0.35
					local hands = look * CFrame.new(0, 2.6, -1.1)
					nd[1].CFrame = hands * CFrame.Angles(0, 0, 0.6 + cl)
					nd[2].CFrame = hands * CFrame.Angles(0, 0, -0.6 - cl)
					for i = 1, NSC do
						local p = scarf[i]
						if st.wrap and st.wrap.alive then
							local a = t * 4 + i * (2 * math.pi / NSC)
							local cn = G.pos(st.wrap) + UP * 1
							p.CFrame = CFrame.lookAt(cn + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.3, cn) * CFrame.Angles(0, math.pi / 2, 0)
						elseif st.fly then
							p.CFrame = CFrame.new(st.fly + UP * (i - 3) * 0.4)
						elseif not st.gone then
							p.CFrame = hands * CFrame.new(0, -0.5 - (i - 1) * 0.6, 0)
							p.Transparency = (i <= st.n) and 0 or 1
						end
					end
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = c1, pos = A, r = 2 })
				S.say(head, "FA FREDDINO, EH?", c1, 0.8)
				-- lavora a maglia
				G.after(0.3, function()
					st.click = 1
					S.show("label", A + UP * 6, { tx = "CLIC CLIC CLIC!", c = NEEDLE, size = 0.8 })
				end, "bruco maglia")
				for i = 1, NSC do
					G.after(0.3 + i * 0.18, function()
						st.n = i
					end, "bruco riga")
				end
				G.after(1.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.click = 0
					S.warn(P, 3.8, 0.9, c)
					S.say(head, "UN REGALINO!", c1, 0.6)
				end, "bruco avviso")
				-- lancio della sciarpa
				G.after(1.55, function()
					local from = (look * CFrame.new(0, 1.5, -1.1)).Position
					S.anim(0.4, function(a)
						st.fly = from:Lerp(P + UP * 4, a) + UP * math.sin(a * math.pi) * 3
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						print("DBG hit", P, e and G.pos(e), G.pos(u), S.enemy(u,55) and G.pos(S.enemy(u,55)))
						local n, list = S.hit(u, P, 3.8, 8 * k, { knock = 0, slow = 1.6, fx = item.fx, bag = rec })
						if n > 0 then
							st.wrap = list[1].u
							S.status(st.wrap, "confuse", 1.4)
							S.say(P + UP * 7, "TI STA BENISSIMO!", c1, 0.7)
						else
							st.gone = true
							for i = 1, NSC do
								S.fade(scarf[i], 0.3)
							end
						end
						st.fly = nil
					end)
				end, "bruco lancio")
				-- prude! tre grattate
				for i = 1, 3 do
					G.after(2.2 + (i - 1) * 0.4, function()
						local t = st.wrap
						if t and t.alive and S.alive(rec) then
							S.show("label", G.pos(t) + UP * 4, { tx = (i == 3) and "PRUDEEE!" or "PRUDE!", c = c, size = 0.8 })
							S.hitOne(u, t, 3 * k, { knock = 6, fx = item.fx, bag = rec })
						end
					end, "bruco prude")
				end
				-- se la riprende
				G.after(3.3, function()
					st.wrap = nil
					st.gone = true
					for i = 1, NSC do
						S.fade(scarf[i], 0.3)
					end
					S.say(head, "ERA LANA MIA...", c2, 0.6)
					for i = 1, NB do
						S.fade(body[i], 0.4)
					end
					S.fade(head, 0.4)
					S.fade(eyes[1], 0.4)
					S.fade(eyes[2], 0.4)
					S.fade(nd[1], 0.4)
					S.fade(nd[2], 0.4)
				end, "bruco via")
			end, "bruco_peloso")
		end,
	}
end
