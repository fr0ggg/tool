-- GUIDA TURISTICA (stella Q, buff): ombrellino alzato e "seguitemi!", tutta la squadra corre piu' veloce come
-- sempre. In piu' accanto al nemico si apre un ombrellino gigante e una comitiva di cinque visitatori col
-- cappellino gli gira attorno in fila indiana: "SEGUITEMI!". "E A DESTRA... UN'ATTRAZIONE!": tutti si girano
-- verso di lui e lo fotografano insieme (il cerchio e' l'avviso), "CLIC! CLIC!", abbagliato. Poi "PROSSIMA
-- TAPPA!": la fila parte dietro l'ombrellino e gli passa dritta sopra lungo la striscia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 210, 40)
	local RED = Color3.fromRGB(225, 60, 50)
	local HAT = Color3.fromRGB(250, 248, 235)
	local SKIN = { Color3.fromRGB(240, 200, 170), Color3.fromRGB(190, 140, 100), Color3.fromRGB(120, 85, 60) }
	local SHIRT = { Color3.fromRGB(90, 170, 255), Color3.fromRGB(120, 210, 110), Color3.fromRGB(255, 140, 70), Color3.fromRGB(190, 120, 230), Color3.fromRGB(255, 120, 150) }
	local N = 5

	local function tour(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cU = item.colors[1] or YEL
		local cT = item.colors[2] or RED
		local c = G.fxColor(item.fx, cU)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P - side * 8, P + side * 11
		local L = 3.6
		local canopy = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.5, 0.5), color = cU, mat = "Fabric", life = L })
		local stick = S.part({ size = Vector3.new(0.2, 4, 0.2), color = cT, life = L })
		local ppl = {}
		for i = 1, N do
			ppl[i] = {
				body = S.part({ size = Vector3.new(1.2, 1.8, 0.8), color = SHIRT[i], life = L }),
				head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = SKIN[(i % 3) + 1], life = L }),
				hat = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.6, 1.6), color = HAT, mat = "Fabric", life = L }),
			}
		end
		local st = { ang = 0, r = 5, mix = 0, s = 0, look = 0, open = 0 }
		local function spot(i, t)
			local a = st.ang + i * math.pi * 2 / N
			local o = Vector3.new(math.cos(a), 0, math.sin(a))
			local circ = P + o * st.r
			local lead = A:Lerp(B, st.s)
			local lin = lead - side * 1.9 * (i - 1)
			local pos = circ:Lerp(lin, st.mix)
			local face = Vector3.new(-o.Z, 0, o.X):Lerp(side, st.mix)
			if st.look > 0 then
				face = face:Lerp(-o, st.look)
			end
			if face.Magnitude < 0.05 then
				face = side
			end
			return pos + UP * (math.abs(math.sin(t * 9 + i)) * 0.3), face.Unit
		end
		S.loop(function(dt, t)
			if not canopy.Parent then
				return false
			end
			if st.mix < 0.5 then
				st.ang = st.ang + dt * 1.6 * (1 - st.look)
			end
			for i = 1, N do
				local p, f = spot(i, t)
				local cf = S.face(p + UP * 0.9, f)
				ppl[i].body.CFrame = cf
				ppl[i].head.CFrame = cf * CFrame.new(0, 1.4, 0)
				ppl[i].hat.CFrame = cf * CFrame.new(0, 1.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local p1 = spot(1, t)
			local top = p1 + UP * 6.5
			local w = 0.5 + 4.5 * st.open
			canopy.Size = Vector3.new(0.3, w, w)
			canopy.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 3) * 0.1)
			stick.CFrame = CFrame.new(top - UP * 2)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(P + UP * 8, "SEGUITEMI!", cU, 0.8)
		S.seq({
			{ 0.5, function()
				S.warn(P, 3.6, 1.0, c)
				S.say(P + UP * 8, "E A DESTRA... UN'ATTRAZIONE!", cT, 0.9)
				S.anim(0.4, function(a)
					st.look = a
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLIC! CLIC!", c = HAT, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = HAT, n = 10 })
				S.flash(P + UP * 2, HAT, 6)
				S.hit(u, P, 3.6, 5 * k, { knock = 2, stun = 0.7, fx = item.fx, bag = bag })
			end },
			{ 1.75, function()
				S.say(P + UP * 8, "PROSSIMA TAPPA!", cU, 0.7)
				S.part({ size = Vector3.new(2.8, 0.12, (B - A).Magnitude), cf = CFrame.lookAt((A + B) / 2 + UP * 0.1, B + UP * 0.1), color = c, neon = true, transp = 0.55, life = 1.4 })
				S.warn(P, 3, 0.7, c)
				S.anim(0.35, function(a)
					st.look = 1 - a
					st.mix = a
				end)
			end },
			{ 2.45, function()
				local seen = {}
				local last = A
				S.anim(0.7, function(a)
					st.s = a
					local now = A:Lerp(B, a)
					if u.alive then
						S.sweep(u, last, now, 2.4, 7 * k, { knock = 18, up = 8, fx = item.fx, bag = bag }, seen)
					end
					last = now
				end)
			end },
			{ 3.2, function()
				S.fade(canopy, 0.3)
				S.fade(stick, 0.3)
				for i = 1, N do
					S.fade(ppl[i].body, 0.3)
					S.fade(ppl[i].head, 0.3)
					S.fade(ppl[i].hat, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				tour(ps, item)
			end, "guida_turistica")
		end,
	}
end
