-- BANDERUOLA (stella I, force): il vento che soffia via tutti resta. Al primo colpo e poi ogni tre, accanto
-- al nemico spunta una banderuola gigante col gallo di ferro e le lettere N, E, S, O. Gira, gira... e si
-- ferma puntando da dove arriva il vento: a terra si accende la corsia, poi "TRAMONTANA!" (o LEVANTE,
-- OSTRO, PONENTE) e una folata lo spazza via. Poi "CAMBIA IL VENTO!": il gallo si gira e lo riporta indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 80)
	local SKY = Color3.fromRGB(200, 235, 255)
	local LETTERS = { { "N", Vector3.new(0, 0, -1) }, { "E", Vector3.new(1, 0, 0) }, { "S", Vector3.new(0, 0, 1) }, { "O", Vector3.new(-1, 0, 0) } }

	local function windName(o)
		if math.abs(o.Z) >= math.abs(o.X) then
			return (o.Z < 0) and "TRAMONTANA!" or "OSTRO!"
		end
		return (o.X > 0) and "LEVANTE!" or "PONENTE!"
	end

	local function vane(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SKY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local V = P + Vector3.new(-d.Z, 0, d.X) * 8
		local wd = G.flatDir(V, P)
		local model = S.prop("street", "weathervane", { item.colors[1] or IRON, item.colors[2] or IRON }, 7)
		S.remove(model, 3.2)
		local arrow = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 2.6), color = item.colors[1] or IRON, mat = "Metal", life = 3.2 })
		local st = { ang = 0, speed = 14, rise = 0, target = nil }
		S.loop(function(dt, t)
			if not (model.Parent and arrow.Parent) or t > 3.1 then
				return false
			end
			if st.target then
				st.ang = st.ang + (st.target - st.ang) * math.min(1, dt * 10)
			else
				st.ang = st.ang + dt * st.speed
			end
			local base = V - UP * (7 * (1 - st.rise))
			S.place(model, CFrame.new(base) * CFrame.Angles(0, st.ang, 0))
			local top = base + UP * 7.6
			local look = Vector3.new(math.sin(st.ang), 0, math.cos(st.ang))
			arrow.CFrame = CFrame.lookAt(top, top + look)
			return true
		end, 3.2)
		S.anim(0.35, function(a)
			st.rise = S.ease.out(a)
		end)
		for i = 1, 4 do
			S.say(V + UP * 6 + LETTERS[i][2] * 2.6, LETTERS[i][1], Color3.new(1, 1, 1), 2.8)
		end
		S.say(V + UP * 9, "GIRA... GIRA...", c, 0.9)
		-- si ferma puntando da dove viene il vento (verso la banderuola, dal nemico)
		local o = -wd
		local function angOf(v)
			return math.atan2(v.X, v.Z)
		end
		local function settle(v)
			local a = angOf(v)
			while a < st.ang do
				a = a + math.pi * 2
			end
			st.target = a
		end
		S.seq({
			{ 0.3, function()
				st.speed = 6
				local len = 16
				S.part({ size = Vector3.new(4, 0.12, len), color = c, neon = true, transp = 0.6, life = 1.0, cf = S.face(V + wd * (len / 2) + UP * 0.08, wd) })
				S.warn(P, 3.5, 1.0, c)
			end },
			{ 0.7, function()
				settle(o)
			end },
			-- prima folata
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", V + UP * 10, { tx = windName(o), c = c, size = 1.1 })
				S.fx("cone", { c = c, dir = wd, from = V + UP * 2, range = 16 })
				S.show("smoke", P + UP, { c = SKY, n = 4 })
				S.line(u, V + UP * 2, P + wd * 5 + UP * 2, 3, 6 * k, { knock = 55, up = 8, fx = item.fx, bag = w })
			end },
			-- il vento cambia: avviso dove e' finito
			{ 1.6, function()
				if not (u.alive and e.alive) then
					return
				end
				st.target = nil
				st.speed = 10
				G.after(0.3, function()
					settle(wd)
				end, "banderuola gira")
				S.say(V + UP * 9, "CAMBIA IL VENTO!", c, 0.9)
				st.Q = S.ground(G.pos(e))
				S.warn(st.Q, 3.5, 0.7, c)
			end },
			{ 2.35, function()
				if not (u.alive and st.Q) then
					return
				end
				local back = G.flatDir(st.Q, V)
				S.show("label", st.Q + UP * 6, { tx = windName(back), c = c, size = 1 })
				S.fx("cone", { c = c, dir = back, from = st.Q - back * 6 + UP * 2, range = 14 })
				S.line(u, st.Q - back * 6 + UP * 2, V + UP * 2, 3, 4 * k, { knock = 35, fx = item.fx, bag = w })
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			vane(ps, item, w)
		end,
	}
end
