-- SCARPE DA GINNASTICA (stella G, potere): lo scatto normale resta. Appena ti fermi le suole si
-- accendono ("SQUIK!") e le tue impronte luminose continuano a correre da sole, sinistra-destra,
-- fino al nemico piu' vicino, dove si accende il cerchio. Li' spunta una scarpa gigante che prende la
-- rincorsa e gli tira un "CALCIONE!" che lo spedisce in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "SQUIK!", item.colors[1] or WHITE, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 40, 50))
		local p0 = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local dir = G.flatDir(p0, P)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(p0.X, 0, p0.Z)).Magnitude
		S.say(u.model, "SQUIK!", c, 0.6)
		S.warn(P, 4, 0.9, c)
		-- le impronte corrono da sole fino al cerchio (8 passi in 0,7 s)
		local steps = 8
		for i = 1, steps do
			S.seq({ { i * 0.085, function()
				local at = p0:Lerp(P, i / steps) + side * ((i % 2 == 0) and 0.7 or -0.7) + UP * 0.08
				local print1 = S.part({ size = Vector3.new(0.8, 0.12, 1.5), cf = S.face(at, dir), color = c, neon = true, transp = 0.15, life = 1.2 })
				S.fade(print1, 1)
				if i % 3 == 0 then
					S.show("label", at + UP * 2, { tx = (i % 2 == 0) and "TAP" or "TIP", c = c, size = 0.5 })
				end
			end } })
		end
		-- la scarpa gigante prende la rincorsa e calcia
		local h = 2.6 * math.clamp(item.size or 1, 0.8, 1.6)
		local shoe = S.model(item, { height = h })
		S.remove(shoe, 2)
		local back = P - dir * 4 + UP * (h * 0.6)
		S.place(shoe, S.face(back, dir))
		S.anim(0.9, function(a)
			if shoe.Parent then
				-- carica all'indietro (punta alzata) e poi parte
				local tilt = math.rad(-35) * math.sin(math.min(a / 0.85, 1) * math.pi * 0.5)
				S.place(shoe, S.face(back - dir * 1.5 * a, dir) * CFrame.Angles(tilt, 0, 0))
			end
		end)
		S.seq({ { 0.9, function()
			if not u.alive then
				return
			end
			S.anim(0.25, function(a)
				if shoe.Parent then
					S.place(shoe, S.face((back - dir * 1.5):Lerp(P + dir * 2 + UP * 3, a), dir) * CFrame.Angles(math.rad(-35 + 95 * a), 0, 0))
				end
			end, function()
				S.fade(shoe, 0.4)
			end)
			S.show("label", P + UP * 5, { tx = "CALCIONE!", c = c })
			S.show("props", P + UP, { c = WHITE, n = 5, mode = "ball" })
			local n = S.hit(u, P, 4, 12 * k, { knock = 55, up = 22, fx = item.fx, bag = bag })
			if n == 0 then
				S.say(P + UP * 3, "FUORI!", c, 0.7)
			end
			if dist > 30 then
				S.say(u.model, "CHE CORSA!", c, 0.6)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- dopo lo scatto normale (0,3 s)
			G.after(0.35, function()
				run(ps, item)
			end, "scarpe impronte")
		end,
	}
end
