-- RAGGIO TRAENTE (stella H, force): il raggio verde risucchia i nemici verso di te come sempre, e lungo
-- il raggio scorrono anelli verdi che vengono verso di te. Al primo uso e poi uno si' e uno no, a meta'
-- risucchio: "POLARITA' INVERTITA!". Gli anelli diventano rossi e tornano indietro, a terra si accende
-- la corsia di lancio (l'avviso) e chi hai tirato vicino viene sparato via lungo la corsia: "SBALZO!".
-- In fondo alla corsia un cerchio rosso aspetta chi atterra: "PLAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)

	local function flip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local gc = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(80, 255, 120))
		local L = 26
		local st = { d = S.dir(u, ps.aim), red = false }
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3, 3), color = gc, neon = true, transp = 0.45, life = 2.3 })
		end
		S.say(u.model, "AGGANCIO...", gc, 0.8)
		-- gli anelli scorrono lungo il raggio: verso di te (verdi), poi via da te (rossi)
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 2.2 then
				for i = 1, 3 do
					S.remove(rings[i])
				end
				return false
			end
			if not st.red then
				st.d = S.dir(u, ps.aim)
			end
			local o = st.o or (u.root.Position + UP * 0.5)
			for i = 1, 3 do
				local ph = ((t * 1.6) + i / 3) % 1
				local f = st.red and ph or (1 - ph)
				local p = o + st.d * (2 + f * (st.red and L or 14))
				if rings[i].Parent then
					rings[i].CFrame = CFrame.lookAt(p, p + st.d) * CFrame.Angles(0, math.pi / 2, 0)
					rings[i].Size = Vector3.new(0.25, 3, 3) * (st.red and (1 + f) or (0.6 + f))
				end
			end
			return true
		end, 2.3)
		-- inversione: la corsia si accende e la mira resta ferma
		G.after(1.2, function()
			if not (u.alive and u.root) then
				return
			end
			st.red = true
			st.o = u.root.Position + UP * 0.5
			for i = 1, 3 do
				if rings[i].Parent then
					rings[i].Color = RED
				end
			end
			local from = S.ground(st.o)
			S.show("label", st.o + UP * 4, { tx = "POLARITA' INVERTITA!", c = RED, size = 1 })
			S.show("glitch", u, { c = RED, dur = 0.4 })
			S.part({ size = Vector3.new(3, 0.1, L), color = RED, neon = true, transp = 0.5, life = 0.75,
				cf = S.face(from + st.d * (L / 2) + UP * 0.08, st.d) })
			S.warn(from + st.d * L, 5, 1.1, RED)
		end, "traente")
		G.after(1.9, function()
			if not (u.alive and st.o) then
				return
			end
			S.show("label", st.o + st.d * 6 + UP * 4, { tx = "SBALZO!", c = RED, size = 1.2 })
			S.fx("line", { big = true, c = RED, from = st.o, to = st.o + st.d * L, w = 0.6 })
			S.sweep(u, st.o + st.d, st.o + st.d * L, 3, 8 * k, { knock = 75, up = 10, fx = item.fx, bag = w }, {})
		end, "traente")
		G.after(2.3, function()
			if not (u.alive and st.o) then
				return
			end
			local P = S.ground(st.o + st.d * L)
			S.show("label", P + UP * 4, { tx = "PLAF!", c = RED, size = 1 })
			S.show("ring", P + UP, { c = RED, r = 5, n = 1 })
			S.hit(u, P, 5, 4 * k, { knock = 15, fx = item.fx, bag = w })
		end, "traente")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			flip(ps, item, w)
		end,
	}
end
