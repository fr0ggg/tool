-- PARASAUROLOFO (stella I, aura): il barrito che stordisce attorno resta. In piu' ti cresce in testa la
-- cresta a tubo e lanci il richiamo del branco: "HOOONK?". Ai due lati del nemico spuntano da terra due
-- teste di parasaurolofo che rispondono a turno ("HONK!" "HONK!") e intanto il cerchio si accende. Poi
-- trombettano insieme: le due onde si incrociano proprio sul nemico, "BWAAAM!", e lo sbalzano stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(240, 225, 180)

	-- una testa del branco fatta di pezzi: collo, testa a becco d'anatra e cresta a tubo all'indietro
	local function head(c1, c2, sz)
		return {
			neck = S.part({ shape = "Cylinder", size = Vector3.new(5 * sz, 1.3 * sz, 1.3 * sz), color = c1, life = 3.2 }),
			skull = S.part({ size = Vector3.new(1.3, 1.2, 2.2) * sz, color = c1, life = 3.2 }),
			beak = S.part({ size = Vector3.new(1.1, 0.5, 1) * sz, color = CREAM, life = 3.2 }),
			crest = S.part({ shape = "Cylinder", size = Vector3.new(3 * sz, 0.6 * sz, 0.6 * sz), color = c2, life = 3.2 }),
		}
	end

	local function placeHead(h, base, look, y, sz, open)
		local cf = CFrame.lookAt(base, base + look) * CFrame.new(0, y, 0)
		local top = cf * CFrame.new(0, 5 * sz, 0)
		h.neck.CFrame = cf * CFrame.new(0, 2.5 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
		h.skull.CFrame = top * CFrame.Angles(open * 0.4, 0, 0) * CFrame.new(0, 0, -0.6 * sz)
		h.beak.CFrame = top * CFrame.Angles(open * 0.4, 0, 0) * CFrame.new(0, -0.2 * sz, -2 * sz)
		h.crest.CFrame = top * CFrame.Angles(open * 0.4, 0, 0) * CFrame.new(0, 0.9 * sz, 1.2 * sz) * CFrame.Angles(0, math.rad(90), math.rad(-25))
	end

	local function call(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(80, 150, 70)
		local c2 = item.colors[2] or Color3.fromRGB(240, 140, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(180, 255, 160))
		local sz = math.clamp(item.size or 1, 0.7, 1.3)
		-- la cresta a tubo sulla tua testa
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.5, 0.5), color = c2, life = 1.6 })
		S.loop(function(dt, t)
			if not (tube.Parent and u.alive and u.root) then
				return false
			end
			tube.CFrame = u.root.CFrame * CFrame.new(0, 2.9, 0.9) * CFrame.Angles(0, math.rad(90), math.rad(-30))
			return t < 1.5
		end, 1.6)
		S.say(u.model, "HOOONK?", c, 0.8)
		S.show("ring", u.model, { c = c, r = 6 })
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local fwd = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local spots = { P + side * 9, P - side * 9 }
		local heads, st = {}, { y = -7 * sz, open = { 0, 0 } }
		for i = 1, 2 do
			heads[i] = head(c1, c2, sz)
		end
		local function put()
			for i = 1, 2 do
				if heads[i].neck.Parent then
					placeHead(heads[i], spots[i], G.flatDir(spots[i], P), st.y, sz, st.open[i])
				end
			end
		end
		put()
		S.fx("uproot", { pos = spots[1], r = 2 })
		S.fx("uproot", { pos = spots[2], r = 2 })
		S.anim(0.5, function(a)
			st.y = -7 * sz * (1 - S.ease.back(a))
			put()
		end)
		S.warn(P, 5, 1.3, c)
		local function honk(i, txt, dur)
			if not (u.alive and heads[i].neck.Parent) then
				return
			end
			S.say(heads[i].skull, txt, c, 0.6)
			S.anim(dur, function(a)
				st.open[i] = -math.sin(a * math.pi)
				put()
			end)
		end
		S.seq({
			{ 0.55, function()
				honk(1, "HONK!", 0.35)
			end },
			{ 0.9, function()
				honk(2, "HONK!", 0.35)
			end },
			-- insieme: le onde si incrociano sul nemico
			{ 1.35, function()
				if not u.alive then
					return
				end
				for i = 1, 2 do
					honk(i, "HOOOONK!", 0.5)
					S.fx("line", { big = true, c = c, from = spots[i] + UP * 5 * sz, to = P + UP * 2, w = 1.5 })
				end
				S.show("label", P + UP * 7, { tx = "BWAAAM!", c = c2, size = 1.4 })
				S.show("ring", P + UP, { c = c, r = 7, n = 3 })
				S.shake(P, 0.4)
				S.hit(u, P, 5, 9 * k, { knock = 30, up = 12, stun = 1.1, fx = item.fx, bag = bag })
			end },
			-- le teste tornano sotto terra
			{ 2.2, function()
				S.anim(0.5, function(a)
					st.y = -7 * sz * a
					put()
				end, function()
					for i = 1, 2 do
						for _, p in pairs(heads[i]) do
							S.remove(p)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			call(ps, item)
		end,
	}
end
