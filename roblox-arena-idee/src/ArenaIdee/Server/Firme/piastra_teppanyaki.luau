-- PIASTRA TEPPANYAKI (stella T, shield): la piastra d'acciaio che rimanda indietro i colpi resta. In piu'
-- ai lati del nemico compaiono due SPATOLE giganti che fanno i giocolieri con un uovo: "TAC!" "TAC!", se lo
-- passano a parabola sopra di lui sempre piu' svelte (il cerchio e' l'avviso). Poi battono insieme,
-- "TAC-TAC!", e lo lanciano altissimo: "OPLA'!"... ma nessuna lo prende. L'uovo si spiaccica per terra accanto
-- a lui in un enorme OCCHIO DI BUE: "SPLAT!", e chi c'e' sopra scivola sul tuorlo e fa una giravolta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local WOOD = Color3.fromRGB(120, 80, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local YOLK = Color3.fromRGB(255, 190, 40)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, YOLK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local blades, handles = {}, {}
		for i = 1, 2 do
			blades[i] = S.part({ size = Vector3.new(2.6, 0.2, 2.2), color = cS, mat = "Metal", life = L })
			handles[i] = S.part({ size = Vector3.new(0.4, 0.4, 3), color = WOOD, mat = "Wood", life = L })
		end
		local egg = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.9, 1.5), color = WHITE, life = L })
		-- gap: distanza delle spatole dal nemico; tap: spatole giu'; ex: posizione dell'uovo (0..1 fra le due)
		local st = { gap = 4.5, tap = { 0, 0 }, ex = 0, eh = 0, egg = true }
		S.loop(function(dt, t)
			if not egg.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local at = P + sd * s * st.gap + UP * (4 - st.tap[i] * 2.5)
				local cf = CFrame.lookAt(at, at - sd * s) * CFrame.Angles(st.tap[i] * 0.5, 0, 0)
				blades[i].CFrame = cf
				handles[i].CFrame = cf * CFrame.new(0, 0.3, 2.4) * CFrame.Angles(-0.4, 0, 0)
			end
			if st.egg then
				local a = P - sd * st.gap + UP * 4.6
				local b = P + sd * st.gap + UP * 4.6
				egg.CFrame = CFrame.new(a:Lerp(b, st.ex) + UP * st.eh) * CFrame.Angles(t * 6, 0, 0)
			end
			return u.alive
		end, L)
		local function toss(to, h, time)
			local from = st.ex
			S.anim(time, function(a)
				st.ex = from + (to - from) * a
				st.eh = h * 4 * a * (1 - a)
			end)
		end
		local function tap(i)
			S.anim(0.2, function(a)
				st.tap[i] = math.sin(a * math.pi) * 0.4
			end)
		end
		S.warn(P, 4, 1.1, c)
		S.say(blades[1], "SI CUCINA!", cS, 0.6)
		toss(1, 3, 0.4)
		S.seq({
			{ 0.4, function()
				tap(2)
				S.show("label", blades[2].Position + UP * 2, { tx = "TAC!", c = cS, size = 0.8 })
				toss(0, 2.5, 0.3)
			end },
			{ 0.7, function()
				tap(1)
				S.show("label", blades[1].Position + UP * 2, { tx = "TAC!", c = cS, size = 0.9 })
				toss(1, 2, 0.25)
				S.anim(0.4, function(a)
					st.gap = 4.5 - 2.5 * a
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.tap[1] = math.sin(a * math.pi)
					st.tap[2] = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 6, { tx = "TAC-TAC!", c = cS, size = 1.1 })
				S.hit(u, P, 4, 5 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
				toss(0.5, 9, 0.8)
				S.say(egg, "OPLA'!", YOLK, 0.6)
			end },
			{ 1.2, function()
				if e.alive and (G.pos(e) - P).Magnitude < 7 then
					P = S.ground(G.pos(e))
				end
				S.anim(0.3, function(a)
					st.gap = 2 + 3 * a
				end)
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				st.egg = false
				egg.Transparency = 1
				local white = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), color = WHITE, life = 1.5 })
				white.CFrame = CFrame.new(P + sd * 0.8 + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				S.fade(white, 1.4)
				local yolk = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.2, 2.6), color = YOLK, life = 1.5 })
				yolk.CFrame = CFrame.new(P + sd * 0.8 + UP * 0.4)
				S.fade(yolk, 1.4)
				S.show("label", P + UP * 6, { tx = "SPLAT! OCCHIO DI BUE!", c = YOLK, size = 1.2 })
				S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCIVOLA!", c = WHITE, size = 1.2 })
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 22, up = 12, stun = 0.7, fx = item.fx, bag = bag })
				for _, o in ipairs(list or {}) do
					S.show("glyphs", o.u, { tx = "@", c = YOLK, n = 3, mode = "orbit", dur = 1 })
				end
			end },
			{ 2.9, function()
				for i = 1, 2 do
					S.fade(blades[i], 0.4)
					S.fade(handles[i], 0.4)
				end
				S.fade(egg, 0.4)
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
				go(ps, item)
			end, "piastra teppanyaki")
		end,
	}
end
