-- BLASTER (stella D, arma): ogni colpo normale accende una delle tre lucine verdi sopra la mano.
-- Con le tre lucine accese ("VZZZ...") il colpo dopo e' il FLIPPER: davanti a te spuntano quattro
-- respingenti al neon a zig-zag fino al punto mirato (percorso e cerchio d'avviso, 0,6 s), poi parte
-- una grossa sfera di energia che rimbalza da un respingente all'altro ("DING!") e in fondo scoppia
-- respingendo tutti ("TILT!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 120)
	local OFF = Color3.fromRGB(40, 70, 45)

	-- le tre lucine seguono la mano finche' hai il blaster
	local function lights(ps, w)
		if w.lights then
			return
		end
		w.lights = {}
		for i = 1, 3 do
			w.lights[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = OFF, life = 90 })
		end
		S.loop(function(dt, t)
			local u = ps.unit
			if ps.weapon ~= w or not (u and u.alive and u.root) then
				for i = 1, 3 do
					S.remove(w.lights[i])
				end
				return false
			end
			local base = u.root.CFrame * CFrame.new(1.2, 1.7, -0.5)
			for i = 1, 3 do
				local on = (w.charge or 0) >= i
				local p = w.lights[i]
				p.CFrame = base * CFrame.new((i - 2) * 0.45, on and math.sin(t * 25 + i) * 0.06 or 0, 0)
				if (p.Color == GREEN) ~= on then
					p.Color = on and GREEN or OFF
					p.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
				end
			end
			return true
		end, 90)
	end

	local function pinball(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local from = G.pos(u)
		local aimP = (ps.aim and typeof(ps.aim.pos) == "Vector3") and ps.aim.pos or (from + S.dir(u) * 20)
		local d = G.flatDir(from, aimP)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = math.clamp((Vector3.new(aimP.X - from.X, 0, aimP.Z - from.Z)).Magnitude, 12, 32)
		local last = S.ground(from + d * L)
		local pts = { from + d * 2 + UP * 1.5 }
		for i = 1, 4 do
			local sgn = (i % 2 == 1) and 1 or -1
			local p = S.ground(from + d * (L * i / 5) + side * (sgn * 4))
			pts[#pts + 1] = p + UP * 1.5
			S.part({ shape = "Cylinder", size = Vector3.new(3, 1.3, 1.3), cf = CFrame.new(p + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 1.6 })
		end
		pts[#pts + 1] = last + UP * 1.5
		for i = 1, #pts - 1 do
			S.fx("line", { from = pts[i] - UP * 1.3, to = pts[i + 1] - UP * 1.3, c = c, w = 0.5 })
		end
		S.warn(last, 6, 0.6, c)
		S.say(u.model, "FLIPPER!", c, 0.8)
		G.after(0.6, function()
			if not (u.alive and ps.weapon == w) then
				return
			end
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, neon = true, life = 2 })
			local seen = {}
			local function go(i)
				if i >= #pts or not ball.Parent then
					S.remove(ball)
					S.boom(u, last + UP, 6, 10 * k, { knock = 70, up = 30, fx = item.fx, c = c, bag = w })
					S.show("label", last + UP * 4, { tx = "TILT!", c = c })
					return
				end
				local a, b = pts[i], pts[i + 1]
				local prev = a
				S.anim(0.11, function(t)
					if not ball.Parent then
						return
					end
					local p = a:Lerp(b, t)
					ball.CFrame = CFrame.new(p)
					S.sweep(u, prev, p, 2.5, 6 * k, { knock = 20, fx = item.fx, bag = w }, seen)
					prev = p
				end, function()
					if i < #pts - 1 then
						S.show("label", b + UP * 2, { tx = "DING!", c = c })
						S.flash(b, c, 3)
					end
					go(i + 1)
				end)
			end
			go(1)
		end)
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not (w and ps.unit) then
				return false
			end
			lights(ps, w)
			w.charge = w.charge or 0
			if w.charge < 3 then
				w.charge = w.charge + 1
				if w.charge == 3 then
					S.say(ps.unit.model, "VZZZ...", GREEN, 0.6)
				end
				return false
			end
			w.charge = 0
			pinball(ps, item, w)
			item.ready = G.now() + 1.4
			return true
		end,
	}
end
