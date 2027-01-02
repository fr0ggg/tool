-- MANTA (stella F, movimento): plani come sempre, ma accanto a te nuota una manta gigante che batte le ali
-- come in acqua. Dopo un attimo si stacca, sale sopra il nemico piu' vicino e ci fa una capriola: a terra
-- la sua ombra blu si allarga (l'avviso). Poi si lascia cadere di pancia come una coperta bagnata:
-- "SPLAFF!", chi c'e' sotto resta spiaccicato e incollato a terra, e la manta riparte via ondeggiando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 90, 170)
	local FOAM = Color3.fromRGB(200, 235, 255)

	local function swim(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SEA)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local ray = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.8, 1.6) })
		S.remove(ray, 3.6)
		local mode = "side" -- side: nuota accanto; up: sale e gira; drop: cade; away: se ne va
		local at, target, pos0 = nil, nil, nil
		local t = 0
		-- un solo ciclo muove la manta: ondeggio delle ali (rollio) in ogni fase
		S.loop(function(dt)
			if not ray.Parent or not u.alive then
				return false
			end
			t = t + dt
			local flap = math.sin(t * 9) * 0.35
			if mode == "side" then
				local cf = u.root.CFrame
				local p = cf.Position + cf.RightVector * 4 + UP * (1 + math.sin(t * 4) * 0.4)
				S.place(ray, S.face(p, cf.LookVector) * CFrame.Angles(0, 0, flap))
			elseif mode == "up" and at then
				local a = math.min(1, (t - 0.9) / 0.9)
				local p = pos0:Lerp(at + UP * 9, S.ease.out(math.min(1, a * 1.6)))
				S.place(ray, CFrame.new(p) * CFrame.Angles(a * math.pi * 2, t * 2, flap))
			elseif mode == "drop" and at then
				S.place(ray, CFrame.new(at + UP * 0.6) * CFrame.Angles(0, t, 0))
			elseif mode == "away" then
				local p = S.cf(ray).Position + UP * dt * 6 + S.cf(ray).LookVector * dt * 20
				S.place(ray, S.face(p, S.cf(ray).LookVector) * CFrame.Angles(-0.4, 0, flap * 1.5))
			end
			return true
		end, 4)
		S.say(ray, "FLAP FLAP!", FOAM, 0.8)
		S.seq({
			-- sceglie il nemico e sale sopra di lui (punto bloccato)
			{ 0.9, function()
				if not (ray.Parent and u.alive) then
					return
				end
				target = S.enemy(u, 45)
				at = S.ground(target and G.pos(target) or S.front(u, 12, ps.aim))
				pos0 = S.cf(ray).Position
				mode = "up"
				S.warn(at, R, 0.9, c)
				S.show("ring", at, { c = c, r = R, n = 2, dur = 0.9 })
				S.say(at + UP * 5, "OMBRA IN ARRIVO...", c, 0.9)
			end },
			{ 1.8, function()
				if not (ray.Parent and u.alive and at) then
					return
				end
				mode = "drop"
				S.show("label", at + UP * 4, { tx = "SPLAFF!", c = FOAM, size = 1.4 })
				S.show("props", at + UP, { mode = "ball", c = FOAM, c2 = c, n = 12, r = R })
				S.fx("geyser", { c = FOAM, pos = at, r = R * 0.7 })
				S.shake(at, 1)
				local _, list = S.hit(u, at, R, 9 * k, { knock = 10, fx = item.fx, bag = { item = item } })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2, 1, u)
					S.show("bubble", list[i].u, { tx = "BLUB...", c = FOAM })
				end
			end },
			-- riparte ondeggiando e sparisce
			{ 2.6, function()
				if not ray.Parent then
					return
				end
				mode = "away"
				S.say(ray, "TORNO AL MARE!", FOAM, 0.8)
				S.fade(ray, 0.9)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			swim(ps, item)
		end,
	}
end
