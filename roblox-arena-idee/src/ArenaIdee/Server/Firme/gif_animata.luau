-- GIF (stella O, strike): i tre colpi in loop restano. In piu' sopra il nemico si appende una CORNICE di foto
-- gigante con la rotellina del loop che gira: dentro c'e' una palla a strisce che gli casca in testa, "BOING!",
-- e poi torna su AL CONTRARIO fino al punto di partenza, lasciando dietro le sue copie trasparenti come i
-- fotogrammi. Il loop riparte sempre piu' veloce ("x2", "x4") finche' la GIF si inceppa: "FOTOGRAMMA
-- BLOCCATO", la palla trema, si gonfia e piomba giu' pesante (il cerchio e' sempre l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 70, 90)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local TOP, LOW = 10.5, 1.6
	-- la GIF: { inizio, fine, altezza da, altezza a }
	local TL = {
		{ 0, 0.5, TOP, TOP }, { 0.5, 1.0, TOP, LOW }, { 1.0, 1.5, LOW, TOP },
		{ 1.5, 1.8, TOP, LOW }, { 1.8, 2.1, LOW, TOP },
		{ 2.1, 2.3, TOP, LOW }, { 2.3, 2.5, LOW, TOP },
		{ 2.5, 3.0, TOP, TOP }, { 3.0, 3.15, TOP, LOW },
	}
	local function height(t)
		if t <= 0 then
			return TOP
		end
		for i = 1, #TL do
			local s = TL[i]
			if t <= s[2] then
				local a = (t - s[1]) / (s[2] - s[1])
				if s[4] < s[3] then
					a = a * a
				else
					a = 1 - (1 - a) * (1 - a)
				end
				return s[3] + (s[4] - s[3]) * a
			end
		end
		return LOW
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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or RED
			local cB = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local C = P + UP * 6.2
				local face = CFrame.lookAt(C, C - d)
				local spec = { { 0, 6.2, 11, 0.7 }, { 0, -6.2, 11, 0.7 }, { -5.2, 0, 0.7, 12.4 }, { 5.2, 0, 0.7, 12.4 } }
				local all = {}
				for i = 1, 4 do
					local s = spec[i]
					all[#all + 1] = S.part({ size = Vector3.new(s[3], s[4], 0.6), cf = face * CFrame.new(s[1], s[2], 0), color = WOOD, mat = "Wood", life = L })
				end
				all[#all + 1] = S.part({ size = Vector3.new(10, 11.8, 0.2), cf = face * CFrame.new(0, 0, 1.6), color = cB, transp = 0.45, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cA, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3.1, 3.1), color = cB, life = L })
				all[#all + 1] = ball
				all[#all + 1] = band
				local ghosts, dots = {}, {}
				for i = 1, 3 do
					ghosts[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cA, transp = 0.45 + i * 0.15, life = L })
					all[#all + 1] = ghosts[i]
				end
				for i = 1, 6 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i == 1) and cB or cA, neon = true, life = L })
					all[#all + 1] = dots[i]
				end
				-- big = palla gonfia, jit = la GIF inceppata trema
				local st = { big = 1, jit = false }
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					local h = height(t)
					local j = st.jit and side * math.sin(t * 70) * 0.3 or Vector3.new()
					local s = 3 * st.big
					ball.Size = Vector3.new(s, s, s)
					ball.CFrame = CFrame.new(P + UP * h + j)
					band.Size = Vector3.new(0.8, s + 0.1, s + 0.1)
					band.CFrame = CFrame.new(P + UP * h + j) * CFrame.Angles(0, t * 3, h * 0.6)
					for i = 1, 3 do
						ghosts[i].CFrame = CFrame.new(P + UP * height(t - i * 0.06))
					end
					local spin = t * (3 + t * 3)
					for i = 1, 6 do
						local a = spin + i * math.pi / 3
						dots[i].CFrame = face * CFrame.new(math.cos(a) * 1.6, 8.4 + math.sin(a) * 1.6, 0)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.6, 1.0, c)
				S.say(P + UP * 16, "GIF IN LOOP", cA, 0.8)
				local hits = { { 1.0, "BOING!" }, { 1.8, "BOING! x2" }, { 2.3, "BOING! x4" } }
				for i = 1, 3 do
					G.after(hits[i][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = hits[i][2], c = cB, size = 0.8 + i * 0.15 })
						S.show("ring", P + UP * 0.3, { c = c, r = 3.5, n = 1, dur = 0.3 })
						S.hit(u, P, 3.6, 4 * k, { knock = 4, fx = item.fx, bag = rec })
						if i < 3 then
							S.warn(P, 3.6, hits[i + 1][1] - hits[i][1], c)
							S.show("label", P + UP * 13, { tx = "<< RIAVVOLGI", c = cA, size = 0.6 })
						end
					end, "gif boing")
				end
				S.seq({
					{ 2.5, function()
						st.jit = true
						S.show("label", P + UP * 14, { tx = "FOTOGRAMMA BLOCCATO", c = cB, size = 1 })
						S.show("glitch", ball, { c = c, dur = 0.5 })
						S.warn(P, 4.6, 0.65, c)
					end },
					{ 2.95, function()
						st.jit = false
						S.anim(0.2, function(a)
							st.big = 1 + 0.6 * a
						end)
					end },
					{ 3.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BOOOING!", c = c, size = 1.4 })
						S.shake(P, 0.6)
						S.show("props", P + UP * 1, { c = cA, n = 6, mode = "ball" })
						S.hit(u, P, 4.6, 8 * k, { knock = 20, up = 14, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						for i = 1, #all do
							S.fade(all[i], 0.4)
						end
					end },
				})
			end, "gif_animata")
		end,
	}
end
