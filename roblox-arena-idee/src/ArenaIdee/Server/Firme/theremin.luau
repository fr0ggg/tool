-- THEREMIN (stella I, beam): il raggio di suono spettrale resta. Al primo colpo e poi ogni quattro accanto
-- a te si alza l'ANTENNA del theremin e la tua mano ondeggia nell'aria: "uuUUuuu...". Attorno al nemico
-- compare un anello di otto palline di suono che ondeggiano su e giu', sempre piu' veloci man mano che la
-- nota sale. Quando arriva all'acuto "IIIIIH!" l'anello va in risonanza, le palline gli si schiantano
-- addosso tutte insieme e lui resta col capogiro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(150, 255, 220)
	local WOOD = Color3.fromRGB(80, 50, 35)
	local N = 8

	local function resonate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GHOST)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- l'antenna del theremin (cassetta + asta + anello) accanto a te
		local B = S.ground(u.root.Position + side * 2.5 + d * 1)
		local box = S.part({ size = Vector3.new(1.6, 1, 1), cf = S.face(B + UP * 2.6, d), color = item.colors[1] or WOOD, mat = "Wood", life = 2.6 })
		local rod = S.part({ size = Vector3.new(0.12, 0.1, 0.12), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = 2.6 })
		S.anim(0.4, function(a)
			local h = 4 * S.ease.back(a)
			rod.Size = Vector3.new(0.12, math.max(h, 0.1), 0.12)
			rod.CFrame = CFrame.new(B + UP * (3.1 + h / 2) + side * 0.6)
		end)
		S.say(box, "uuUUuuu...", c, 1)
		-- l'anello di palline attorno al nemico (punto bloccato qui)
		local P = S.ground(G.pos(e))
		local R = 5
		local balls = {}
		for i = 1, N do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 0.2, life = 2 })
		end
		S.warn(P, R, 1.3, c)
		S.show("meter", u, { tx = "NOTA", c = GHOST, c2 = c, dur = 1.2 })
		local st = { pull = 0, phase = 0 }
		S.loop(function(dt, t)
			if not balls[1].Parent then
				return false
			end
			st.phase = st.phase + dt * (3 + t * 14)
			local amp = 0.4 + t * 1.2
			for i = 1, N do
				local a = (i - 1) * math.pi * 2 / N + t * 1.5
				local r = R * (1 - st.pull)
				local y = 2 + math.sin(st.phase + i * 1.6) * amp * (1 - st.pull)
				balls[i].Position = P + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
			end
			-- la mano che ondeggia sopra l'antenna
			if box.Parent then
				box.CFrame = S.face(B + UP * 2.6, d) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.06)
			end
			return t < 1.9
		end, 2)
		S.seq({
			{ 0.7, function()
				if u.alive then
					S.show("label", P + UP * 6, { tx = "uuUUII...", c = GHOST, size = 0.8 })
				end
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.pull = a
				end)
				S.show("label", P + UP * 7, { tx = "IIIIIH!", c = c, size = 1.3 })
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.fx("nova", { c = c, pos = P + UP * 2, r = R, big = false })
				S.show("ring", P + UP, { c = GHOST, r = R + 1, n = 2 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 12, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
				for i = 1, N do
					S.remove(balls[i])
				end
				S.fade(box, 0.6)
				S.fade(rod, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			resonate(ps, item, w)
		end,
	}
end
