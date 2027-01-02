-- TELAIO MECCANICO (stella T, trap): la rete di fili tessuta in un secondo resta. In piu' dietro al nemico
-- si monta un TELAIO A SCHEDE: in cima scorre una lunga scheda perforata e ogni buco che passa sotto il
-- lettore fa "TAC!": un filo colorato schizza giu' e si pianta attorno al nemico (il cerchio e' l'avviso).
-- Rosso, blu, giallo... "AVVOLGO!": il rocchetto gira, i fili si tendono e lo tirano su come un pupazzo.
-- Poi la scheda finisce, "FINE SCHEDA!", i fili si sfilano e lui ricade: "DISEGNO RIUSCITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local CARD = Color3.fromRGB(240, 225, 185)
	local HOLE = Color3.fromRGB(60, 45, 35)
	local IRON = Color3.fromRGB(90, 95, 105)
	local TH = { Color3.fromRGB(230, 60, 60), Color3.fromRGB(60, 120, 235), Color3.fromRGB(250, 210, 50) }
	local NH = 5

	local function stretch(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cC = item.colors[2] or CARD
		local c = G.fxColor(item.fx, TH[2])
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = P + d * 4
		local L = 3.9
		local posts = {}
		for i = 1, 2 do
			posts[i] = S.part({ size = Vector3.new(0.8, 11, 0.8), color = cW, mat = "Wood", life = L })
		end
		local beam = S.part({ size = Vector3.new(11, 0.8, 0.8), color = cW, mat = "Wood", life = L })
		local spool = S.part({ shape = "Cylinder", size = Vector3.new(6, 1.6, 1.6), color = TH[1], mat = "Fabric", life = L })
		local card = S.part({ size = Vector3.new(9, 0.15, 2.4), color = cC, mat = "SmoothPlastic", life = L })
		local reader = S.part({ size = Vector3.new(0.8, 0.8, 2.8), color = IRON, mat = "Metal", life = L })
		local holes, threads = {}, {}
		for i = 1, NH do
			holes[i] = S.part({ size = Vector3.new(0.6, 0.2, 0.6), color = HOLE, life = L })
		end
		for i = 1, 3 do
			threads[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = TH[i], neon = true, transp = 1, life = L })
		end
		-- rise = telaio fuori da terra, sc = scorrimento della scheda, rot = rocchetto, out[i] = filo calato (0..1)
		local st = { rise = 0, sc = 0, speed = 3, rot = 0, spin = 0, wind = 0, out = { 0, 0, 0 } }
		local function tip(i)
			local a = i * 2.1
			local g = P + (side * math.cos(a) + d * math.sin(a)) * 2.2 + UP * 0.2
			return g:Lerp(P + UP * 6, st.wind)
		end
		S.loop(function(dt)
			if not beam.Parent then
				return false
			end
			st.sc = st.sc + dt * st.speed
			st.rot = st.rot + dt * st.spin
			local y = -11 * (1 - st.rise)
			local Fr = CFrame.lookAt(F + UP * (11 + y), F + UP * (11 + y) + d)
			posts[1].CFrame = CFrame.new(F + side * 5 + UP * (5.5 + y))
			posts[2].CFrame = CFrame.new(F - side * 5 + UP * (5.5 + y))
			beam.CFrame = Fr
			spool.CFrame = Fr * CFrame.new(0, -1.1, 0) * CFrame.Angles(st.rot, 0, 0)
			card.CFrame = Fr * CFrame.new(0, 0.5, 0)
			reader.CFrame = Fr * CFrame.new(0, 0.95, 0)
			for i = 1, NH do
				local x = ((st.sc + i * 1.8) % 9) - 4.5
				holes[i].CFrame = Fr * CFrame.new(x, 0.55, (i % 2 == 0) and 0.6 or -0.6)
			end
			for i = 1, 3 do
				if st.out[i] > 0 then
					local a = F + UP * (9.9 + y) + side * (i - 2) * 1.5
					threads[i].Transparency = 0
					stretch(threads[i], a, a:Lerp(tip(i), st.out[i]), 0.2)
				end
			end
			return S.alive(rec)
		end, L)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(F + UP * 13, "LEGGO LA SCHEDA...", cC, 0.8)
		S.warn(P, 3.5, 0.85, c)
		local function thread(i, t0, dmg)
			S.seq({
				{ t0 - 0.15, function()
					S.anim(0.15, function(a)
						st.out[i] = a
					end)
				end },
				{ t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TAC!", c = TH[i], size = 0.9 })
					S.hit(u, P, 3.5, dmg * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					if i < 3 then
						S.warn(P, 3.5, 0.6, c)
					end
				end },
			})
		end
		thread(1, 0.85, 3)
		thread(2, 1.45, 3)
		thread(3, 2.05, 3)
		S.seq({
			{ 2.1, function()
				S.say(spool, "AVVOLGO!", TH[1], 0.7)
				S.warn(P, 3.8, 0.6, c)
				st.spin = 9
				st.speed = 7
			end },
			{ 2.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.35, function(a)
					st.wind = S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = "SU!", c = cC, size = 1.2 })
				S.hit(u, P, 3.8, 6 * k, { knock = 0, up = 32, stun = 0.6, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				st.speed = 0
				st.spin = 0
				S.say(F + UP * 13, "FINE SCHEDA!", cC, 0.6)
				for i = 1, 3 do
					S.fade(threads[i], 0.25)
				end
				S.show("confetti", P + UP * 5, { c = TH[3], c2 = TH[2], n = 12 })
			end },
			{ 3.5, function()
				S.say(P + UP * 4, "DISEGNO RIUSCITO!", TH[3], 0.4)
				for _, p in ipairs({ posts[1], posts[2], beam, spool, card, reader }) do
					S.fade(p, 0.3)
				end
				for i = 1, NH do
					S.fade(holes[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "telaio_meccanico")
		end,
	}
end
