-- INERZIA (stella L, move): parti di corsa e travolgi tutti, come sempre. In piu' dietro di te compare una
-- cassa di legno da libro di fisica, con sopra una grossa freccia luminosa: "ATTRITO ZERO!". Basta una
-- spintina e scivola sulla corsia accesa fino al nemico e oltre, "FERMATEMI!"; in fondo sbatte contro un
-- muro invisibile, "TOING!", la freccia si gira e torna indietro a ritravolgerlo. Poi se ne va di lato per
-- sempre: "UN CORPO IN MOTO... RESTA IN MOTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local ARROW = Color3.fromRGB(255, 220, 60)

	local function crate(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = WOOD
		local c = G.fxColor(item.fx, ARROW)
		local e = S.enemy(u, 60)
		local A = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 18))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = P + d * 10
		local A2 = A - d * 3
		local side = Vector3.new(-d.Z, 0, d.X)
		local box = S.part({ size = Vector3.new(4, 4, 4), color = cW, mat = "Wood", life = 3.8 })
		local band = S.part({ size = Vector3.new(4.1, 0.6, 4.1), color = Color3.fromRGB(110, 75, 40), mat = "Wood", life = 3.8 })
		local stick = S.part({ size = Vector3.new(0.5, 0.5, 2.4), color = c, neon = true, life = 3.8 })
		local head = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 1.4), color = c, neon = true, life = 3.8 })
		local st = { pos = A - d * 2, face = d, flip = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and box.Parent) then
				return false
			end
			local cf = CFrame.lookAt(st.pos + UP * 2, st.pos + UP * 2 + d)
			box.CFrame = cf
			band.CFrame = cf
			-- la freccia (vettore velocita') sopra la cassa: si gira quando rimbalza
			local acf = CFrame.new(st.pos + UP * 4.6) * CFrame.lookAt(Vector3.new(), st.face).Rotation * CFrame.Angles(0, st.flip, 0)
			stick.CFrame = acf * CFrame.new(0, 0, 0.3)
			head.CFrame = acf * CFrame.new(0, 0, -1.5) * CFrame.Angles(-math.pi / 2, 0, 0)
			return t < 3.8
		end, 3.8)
		S.fx("poof", { c = cW, pos = st.pos + UP * 2, r = 2 })
		S.say(box, "ATTRITO ZERO!", c, 0.8)
		S.fx("line", { c = c, from = A + UP * 0.2, to = B + UP * 0.2, w = 4 })
		S.warn(P, 3.5, 0.7, c)
		local function slide(from, to, t, seen, dmg)
			S.anim(t, function(a)
				local old = st.pos
				st.pos = from:Lerp(to, a)
				if u.alive then
					S.sweep(u, old + UP * 2, st.pos + UP * 2, 2.6, dmg, { knock = 22, up = 6, fx = item.fx, bag = bag }, seen)
				end
			end)
		end
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.say(box, "FERMATEMI!", cW, 0.6)
				slide(A - d * 2, B, 0.55, {}, 8 * k)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 6, { tx = "TOING!", c = c, size = 1.2 })
				S.show("ring", B + UP * 2, { c = c, r = 4 })
				S.anim(0.15, function(a)
					st.flip = a * math.pi
				end)
				S.fx("line", { c = c, from = B + UP * 0.2, to = A2 + UP * 0.2, w = 4 })
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				slide(B, A2, 0.5, {}, 7 * k)
			end },
			{ 2.4, function()
				S.show("label", A2 + UP * 6, { tx = "TOING!", c = c, size = 1 })
				S.say(box, "UN CORPO IN MOTO... RESTA IN MOTO!", c, 1.2)
				st.face = side
				st.flip = 0
				local from = st.pos
				S.anim(1.2, function(a)
					st.pos = from + side * 30 * a
				end)
				S.fade(box, 1.3)
				S.fade(band, 1.3)
				S.fade(stick, 1.3)
				S.fade(head, 1.3)
			end },
			{ 3.7, function()
				st.on = false
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			crate(ps, item)
		end,
	}
end
