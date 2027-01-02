-- LUCCHETTO A COMBINAZIONE (stella P, shield): la bolla che ti chiude a combinazione resta. In piu' sopra la
-- tua testa girano le tre rotelle del lucchetto e scattano una alla volta, "CLIC! CLIC! CLIC!" (se ti colpiscono
-- girano piu' in fretta): "ZERO-ZERO-ZERO!". La combinazione e' giusta: le tre rotelle si staccano, cadono a
-- terra e partono rotolando come ruote, una dritta sul nemico e due di lato: "ZERO! ZERO! ZERO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(240, 60, 60)
	local RW = 1.6 -- raggio della rotella

	local function dials(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local e = S.enemy(u, 45)
		local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		local wheels, marks, st = {}, {}, {}
		for i = 1, 3 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, RW * 2, RW * 2), color = cS, mat = "Metal", life = L })
			marks[i] = S.part({ size = Vector3.new(0.95, 0.7, 0.35), color = cR, neon = true, life = L })
			local ang = (i - 2) * math.rad(35)
			local wd = d * math.cos(ang) + Vector3.new(-d.Z, 0, d.X) * math.sin(ang)
			st[i] = { spin = 0, speed = 14 + i * 3, locked = false, roll = false, pos = nil, dir = wd }
		end
		local boost = 0
		local stop = S.onHurt(u, function()
			boost = boost + 6
			S.say(u.model, "GIRA GIRA!", cS, 0.4)
		end, 1.4)
		S.loop(function(dt, t)
			if not wheels[1].Parent then
				return false
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 3 do
				local s = st[i]
				if not s.locked then
					s.spin = s.spin + (s.speed + boost) * dt
				end
				local cf
				if s.pos then
					local wside = Vector3.new(-s.dir.Z, 0, s.dir.X)
					cf = CFrame.fromMatrix(s.pos, wside, UP) * CFrame.Angles(-s.spin, 0, 0)
				else
					local base = G.pos(u) + UP * 5.5 + side * (i - 2) * 1.1
					cf = CFrame.fromMatrix(base, side, UP) * CFrame.Angles(s.spin, 0, 0)
				end
				wheels[i].CFrame = cf
				marks[i].CFrame = cf * CFrame.new(0, RW - 0.25, 0)
			end
			return u.alive
		end, L)
		S.say(u.model, "COMBINAZIONE...", cS, 0.6)
		for i = 1, 3 do
			S.seq({
				{ 0.25 + i * 0.25, function()
					st[i].locked = true
					st[i].spin = 0
					S.show("label", wheels[i].Position + UP * 2, { tx = "CLIC!", c = cR, size = 0.6 })
				end },
			})
		end
		local targets = {}
		S.seq({
			{ 0.55, function()
				for i = 1, 3 do
					local o = S.ground(G.pos(u)) + st[i].dir * 2
					targets[i] = S.ground(o + st[i].dir * ((e and (G.pos(e) - G.pos(u)).Magnitude or 14) + 3))
					S.warn(targets[i], 3, 1.25, c)
				end
			end },
			{ 1.05, function()
				stop()
				S.say(u.model, "ZERO-ZERO-ZERO!", cR, 0.6)
				S.show("ring", G.pos(u) + UP * 5, { c = cR, r = 3 })
				for i = 1, 3 do
					local from = wheels[i].Position
					local o = S.ground(G.pos(u)) + st[i].dir * 2 + UP * RW
					st[i].pos = from
					S.anim(0.35, function(a)
						st[i].pos = from:Lerp(o, a) + UP * math.sin(a * math.pi) * 1.5
					end)
				end
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				local seen = {}
				for i = 1, 3 do
					local s = st[i]
					local a0 = s.pos
					local a1 = targets[i] + UP * RW
					local prev = a0
					local done = false
					s.locked = false
					s.speed = 0
					S.anim(0.55, function(a)
						s.pos = a0:Lerp(a1, a)
						s.spin = a * (a1 - a0).Magnitude / RW
						if a > 0.4 and u.alive then
							local hl = S.sweep(u, prev, s.pos, RW + 0.6, 7 * k, { knock = 16, up = 6, fx = item.fx, bag = bag }, seen)
							if hl[1] and not done then
								done = true
								S.show("label", s.pos + UP * 4, { tx = "ZERO!", c = cR, size = 1.2 })
							end
						end
						prev = s.pos
					end, function()
						s.locked = true
						S.show("props", s.pos, { c = cS, n = 3, mode = "cyl" })
						S.fade(wheels[i], 0.5)
						S.fade(marks[i], 0.5)
					end)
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
			G.after(0.15, function()
				dials(ps, item)
			end, "lucchetto_combinazione")
		end,
	}
end
