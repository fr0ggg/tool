-- PRESSA PER AUTO (stella T, uproot): strappi da terra l'auto pressata a cubo e la scagli, come sempre. In piu'
-- accanto al nemico atterra un altro CUBO d'auto pressata... che si ricorda di essere stato una macchina!
-- "POP! POP! POP!": si stira a fisarmonica, spuntano quattro ruote QUADRATE, due fari tondi e il tettuccio.
-- "PE-PEEE!": parte a sobbalzi, "TUNK TUNK TUNK", lungo la corsia (l'avviso) e travolge il nemico. In fondo
-- inchioda, si richiude a cubo di colpo come una molla, "SQUISH!", e fa tre rimbalzi felici sul posto: chi
-- gli sta vicino viene sbalzato via dall'ultimo "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 95, 55)
	local BLUE = Color3.fromRGB(60, 110, 200)
	local GLASS = Color3.fromRGB(170, 220, 240)
	local LAMP = Color3.fromRGB(255, 240, 150)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RUST
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, LAMP)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.2
		local body = S.part({ size = Vector3.new(3, 2.6, 3), color = cB, mat = "Metal", life = L })
		local cabin = S.part({ size = Vector3.new(2.6, 1.2, 1.6), color = GLASS, mat = "Glass", transp = 1, life = L })
		local bands, wheels, lamps = {}, {}, {}
		for i = 1, 3 do
			bands[i] = S.part({ size = Vector3.new(3.1, 2.7, 0.25), color = cR, mat = "CorrodedMetal", life = L })
		end
		for i = 1, 4 do
			wheels[i] = S.part({ size = Vector3.new(0.5, 1.3, 1.3), color = BLACK, transp = 1, life = L })
		end
		for i = 1, 2 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LAMP, neon = true, transp = 1, life = L })
		end
		local A = S.ground(P - d * 7 + side * 0.5)
		-- pos = dove sta, len = lunghezza (3 = cubo), y = caduta/rimbalzi, car = 1 quando e' un'auto, roll = ruote
		local st = { pos = A, len = 3, y = 14, car = 0, roll = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not body.Parent or st.dead then
				return false
			end
			local bump = st.car > 0.5 and st.roll ~= 0 and math.abs(math.sin(st.roll * 2)) * 0.5 or 0
			local cf = S.face(st.pos + UP * (1.3 + st.y + bump), d) * CFrame.Angles(st.tilt, 0, 0)
			local sq = 3 / st.len
			body.Size = Vector3.new(3, 2.6 * math.clamp(sq, 0.6, 1.4), st.len)
			body.CFrame = cf
			for i = 1, 3 do
				bands[i].CFrame = cf * CFrame.new(0, 0, (i - 2) * st.len * 0.3)
			end
			cabin.Transparency = 1 - st.car * 0.6
			cabin.CFrame = cf * CFrame.new(0, 1.8, 0.3)
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 1.6 or -1.6
				local sz = ((i <= 2) and -0.35 or 0.35) * st.len
				wheels[i].Transparency = 1 - st.car
				wheels[i].CFrame = cf * CFrame.new(sx, -1.1, sz) * CFrame.Angles(st.roll, 0, 0)
			end
			for i = 1, 2 do
				lamps[i].Transparency = 1 - st.car
				lamps[i].CFrame = cf * CFrame.new((i == 1) and -0.9 or 0.9, 0.3, -st.len / 2)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.y = 14 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = A, r = 3 })
		end)
		for i = 1, 3 do
			G.after(0.35 + i * 0.15, function()
				st.len = 3 + i * 1.1
				st.car = i / 3
				S.show("label", st.pos + UP * (3.5 + i * 0.4), { tx = "POP!", c = cB, size = 0.7 })
			end, "pressa_per_auto pop")
		end
		local Z = P + d * 3.5
		S.seq({
			{ 0.85, function()
				local mid = (A + Z) / 2
				S.part({ size = Vector3.new(3.4, 0.12, (Z - A).Magnitude), cf = S.face(mid + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.95 })
				S.warn(P, 2.8, 0.95, c)
				S.say(body, "PE-PEEE!", LAMP, 0.6)
			end },
			{ 1.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local seen = {}
				S.show("label", st.pos + UP * 4, { tx = "TUNK TUNK TUNK", c = cR, size = 0.8 })
				S.anim(0.55, function(a, dt)
					local prev = st.pos
					st.pos = A:Lerp(Z, a)
					st.roll = st.roll + dt * 16
					S.sweep(u, prev + UP * 1.5, st.pos + UP * 1.5, 2.2, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec }, seen)
				end)
			end },
			{ 2.15, function()
				S.anim(0.12, function(a)
					st.tilt = -0.25 * math.sin(a * math.pi)
					st.len = 6.3 - 4.3 * a
				end, function()
					st.len = 2
					st.car = 0
					S.show("label", st.pos + UP * 4, { tx = "SQUISH!", c = cB, size = 1.1 })
					S.anim(0.2, function(a)
						st.len = 2 + S.ease.elastic(a)
					end)
				end)
				S.warn(Z, 4.5, 0.85, c)
			end },
			{ 2.4, function()
				S.anim(0.6, function(a)
					st.y = math.abs(math.sin(a * math.pi * 3)) * (3 - 1.5 * a)
				end)
			end },
			{ 3.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", Z + UP * 6, { tx = "BOING!", c = LAMP, size = 1.3 })
				S.fx("thud", { pos = Z, r = 4 })
				S.hit(u, Z, 4.5, 6 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
			end },
			{ 3.7, function()
				st.dead = true
				S.fade(body, 0.3)
				S.fade(cabin, 0.3)
				for i = 1, 3 do
					S.fade(bands[i], 0.3)
				end
				for i = 1, 4 do
					S.fade(wheels[i], 0.3)
				end
				for i = 1, 2 do
					S.fade(lamps[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "pressa_per_auto")
		end,
	}
end
