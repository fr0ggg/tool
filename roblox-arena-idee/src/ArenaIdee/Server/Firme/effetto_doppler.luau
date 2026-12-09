-- EFFETTO DOPPLER (stella O, aura): corri piu' veloce e il suono stordisce chi ti sente, come sempre. In piu'
-- una grossa nota musicale prende la rincorsa di fianco al nemico e gli SFRECCIA ACCANTO cantando: mentre
-- arriva fa "NIIIII!" acutissimo (le onde davanti a lei si schiacciano, blu), appena passata fa "NOOOOO!"
-- grave (le onde dietro si allungano, rosse). La striscia per terra avvisa il passaggio; poi torna
-- indietro per un secondo giro, "NI-NOOO!", e chi resta sulla corsia gira la testa per lo stordimento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 120, 255)
	local RED = Color3.fromRGB(255, 60, 60)
	local NR = 8

	local function doppler(ps, item)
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
		local cB = item.colors[1] or BLUE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local ok, note = pcall(S.model, item, { height = 3 })
		if not ok or not note then
			note = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 1.6), color = cB })
		end
		S.remove(note, L)
		local rings = {}
		for i = 1, NR do
			rings[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cB, neon = true, transp = 1, life = L }), t = -1, at = P }
		end
		local stripe = S.part({ size = Vector3.new(3, 0.1, 34), color = c, neon = true, transp = 1, life = L, cf = CFrame.lookAt(P + UP * 0.07, P + UP * 0.07 + side) })
		local st = { pos = P - side * 17 + UP * 3, emit = false, nextR = 0, ri = 0, dir = side }
		S.loop(function(dt, t)
			if not stripe.Parent then
				return false
			end
			if note.Parent then
				S.place(note, CFrame.lookAt(st.pos, st.pos + st.dir) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.2))
			end
			-- onde sonore: ogni anello parte da dove era la nota e si allarga sempre uguale
			if st.emit and t >= st.nextR then
				st.nextR = t + 0.07
				st.ri = st.ri % NR + 1
				rings[st.ri].t = 0
				rings[st.ri].at = st.pos
				-- mentre arriva le onde sono fitte e acute (blu), dopo larghe e gravi (rosse)
				rings[st.ri].p.Color = st.late and cR or cB
			end
			for i = 1, NR do
				local r = rings[i]
				if r.t >= 0 then
					r.t = r.t + dt
					local D = 2 + r.t * 90
					r.p.Size = Vector3.new(0.12, D, D)
					r.p.CFrame = CFrame.new(r.at) * CFrame.Angles(0, 0, math.pi / 2)
					r.p.Transparency = 0.6 + r.t * 1.2
					if r.t > 0.32 then
						r.t = -1
						r.p.Transparency = 1
					end
				end
			end
			return u.alive
		end, L)
		S.say(note, "NI-NO?", cB, 0.6)
		local function pass(t0, from, to, dmg)
			G.after(t0, function()
				stripe.Transparency = 0.6
				S.warn(P, 3.5, 0.6, c)
			end, "doppler avviso")
			G.after(t0 + 0.6, function()
				if not u.alive then
					return
				end
				stripe.Transparency = 1
				st.dir = G.flatDir(from, to)
				st.emit = true
				local seen = {}
				local prev = from
				local said, ni = false, false
				st.late = false
				S.anim(0.7, function(a)
					st.pos = from:Lerp(to, a)
					S.sweep(u, prev, st.pos, 3, dmg * k, { knock = 14, up = 5, fx = item.fx, bag = bag }, seen)
					prev = st.pos
					if a > 0.25 and not ni then
						ni = true
						S.show("label", P + UP * 6 - st.dir * 4, { tx = "NIIIII!", c = cB, size = 0.8 })
					elseif a > 0.55 and not said then
						said = true
						st.late = true
						S.show("label", P + UP * 5 + st.dir * 4, { tx = "NOOOOO!", c = cR, size = 1.5 })
						for t, _ in pairs(seen) do
							S.status(t, "confuse", 1)
						end
					end
				end, function()
					st.emit = false
				end)
			end, "doppler passa")
		end
		local A = P - side * 17 + UP * 3
		local B = P + side * 17 + UP * 3
		pass(0.2, A, B, 5)
		pass(1.6, B, A, 6)
		G.after(3, function()
			if note.Parent then
				S.fx("poof", { c = cR, pos = st.pos, r = 2 })
				S.remove(note)
			end
		end, "doppler via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				doppler(ps, item)
			end, "doppler")
		end,
	}
end
