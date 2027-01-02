-- AUTOBUS (stella B): l'autobus accosta di fianco, si ferma con un "PSSSS!" e la porta si apre.
-- Scendono tre passeggeri arrabbiati (una nonna, un turista, un muratore) che saltellano fino al nemico,
-- lo circondano (cerchio d'avviso) e lo spingono tutti insieme "PERMESSO!". Poi risalgono di corsa,
-- la porta si chiude, l'autobus gira il muso verso il nemico, segna la corsia e riparte travolgendo tutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local AIR = Color3.fromRGB(220, 240, 255)
	local ANGRY = Color3.fromRGB(255, 90, 70)
	local RIDERS = {
		{ "grandma", "PERMESSO!", Color3.fromRGB(180, 120, 200) },
		{ "tourist", "SCENDO QUI!", Color3.fromRGB(80, 200, 220) },
		{ "builder", "FATE LARGO!", Color3.fromRGB(255, 200, 40) },
	}

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.5, h
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ORANGE)
		local bus = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.6, 4, 8) })
		rec.model = bus
		local h = math.clamp(S.height(bus), 3, 10)
		local L, W = sizeOf(bus, h)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- di fianco: il lato destro (porta) guarda verso il nemico
		local P0 = S.ground(spot)
		local face = S.face(P0, -side)
		local extra = {}
		rec.extra = extra

		-- 1) accosta
		local from = P0 + side * 24
		S.anim(0.8, function(a)
			if bus.Parent then
				S.place(bus, face + (S.ground(from:Lerp(P0, S.ease.out(a))) - face.Position))
			end
		end)
		local door = S.lid(bus, {
			size = Vector3.new(0.3, h * 0.6, math.clamp(L * 0.14, 1.5, 3)),
			pos = Vector3.new(W * 0.5 + 0.1, h * 0.35, -L * 0.3),
			hinge = Vector3.new(0, 0, -math.clamp(L * 0.14, 1.5, 3) * 0.5),
			axis = "y",
			color = Color3.fromRGB(170, 220, 255),
			mat = "Glass",
		})
		extra[#extra + 1] = door.part

		local riders = {}
		local doorPos = function()
			return S.cf(bus) * Vector3.new(W * 0.5 + 1.5, 0, -L * 0.3)
		end
		local target = nil

		S.seq({
			-- 2) PSSSS e la porta si apre
			{ 0.9, function()
				if not okm(rec, bus) then
					return
				end
				S.say(bus, "PSSSSS!", AIR, 0.9)
				S.fx("poof", { pos = S.ground(doorPos()), r = 3, c = AIR })
				door:open(0.4, 100)
			end },
			-- 3) scendono i passeggeri arrabbiati e saltellano verso il nemico
			{ 1.3, function()
				if not okm(rec, bus) then
					return
				end
				local e = S.enemy(u, 50)
				target = e
				local center = e and S.ground(G.pos(e)) or S.ground(P0 + dir * 16)
				for i = 1, #RIDERS do
					local r = RIDERS[i]
					local m = S.prop("biped", r[1], { r[3], Color3.fromRGB(240, 210, 180) }, 4.5)
					extra[#extra + 1] = m
					riders[i] = m
					local d0 = S.ground(doorPos())
					S.place(m, S.face(d0, dir))
					local ang = (i - 2) * 0.9
					local spotI = center + CFrame.Angles(0, ang, 0):VectorToWorldSpace(-G.flatDir(P0, center)) * 4
					G.after((i - 1) * 0.2, function()
						if not (S.alive(rec) and m.Parent) then
							return
						end
						S.say(m, r[2], ANGRY, 1.1)
						local mid = d0:Lerp(spotI, 0.5)
						S.fly(m, d0, mid, 0.35, 3, function()
							if m.Parent then
								S.fly(m, mid, spotI, 0.35, 3, function()
									if m.Parent then
										S.place(m, S.face(spotI, G.flatDir(spotI, center)))
									end
								end)
							end
						end)
					end, "passeggero")
				end
				S.warn(center, 5, 1.2, ANGRY)
			end },
			-- 4) tutti insieme: SPINTA! (dal lato lontano: il nemico vola verso la strada)
			{ 2.5, function()
				if not okm(rec, bus) then
					return
				end
				local center = target and target.alive and G.pos(target) or (P0 + dir * 16)
				for i = 1, #riders do
					local m = riders[i]
					if m and m.Parent then
						local cf = S.cf(m)
						S.anim(0.3, function(a)
							if m.Parent then
								S.place(m, cf * CFrame.new(0, 0, -1.2 * math.sin(a * math.pi)) * CFrame.Angles(math.rad(-25) * math.sin(a * math.pi), 0, 0))
							end
						end)
					end
				end
				S.show("label", center + UP * 5, { tx = "SPINTONE!", c = ANGRY })
				S.fx("pulse", { pos = center, r = 5, c = ANGRY })
				S.hit(u, center + UP * 1.5, 5, 9 * k, { knock = 55, stun = 0.6, fx = item.fx, bag = rec })
			end },
			-- 5) risalgono di corsa
			{ 3.0, function()
				for i = 1, #riders do
					local m = riders[i]
					if m and m.Parent and bus.Parent then
						S.say(m, "TUTTI SU!", Color3.new(1, 1, 1), 0.6)
						S.fly(m, S.cf(m).Position, S.ground(doorPos()), 0.4, 4, function()
							if m.Parent then
								S.fx("poof", { pos = S.cf(m).Position, r = 1.5, c = AIR })
								m:Destroy()
							end
						end)
					end
				end
			end },
			{ 3.5, function()
				if okm(rec, bus) then
					door:close(0.25)
				end
			end },
			-- 6) gira il muso verso il nemico, corsia d'avviso e via travolgendo tutto
			{ 3.7, function()
				if not okm(rec, bus) then
					return
				end
				local p = S.cf(bus).Position
				local e = S.enemy(u, 50)
				local goal = e and G.pos(e) or (p + dir * 20)
				local rd = G.flatDir(p, goal)
				if rd.Magnitude < 0.1 then
					rd = dir
				end
				local endP = S.ground(p + rd * 30)
				local f0 = S.cf(bus)
				local f1 = S.face(S.ground(p), rd)
				S.anim(0.4, function(a)
					if bus.Parent then
						S.place(bus, f0:Lerp(f1, S.ease.inOut(a)))
					end
				end)
				S.say(bus, "PROSSIMA FERMATA: TU!", c, 1.2)
				S.fx("line", { from = p + UP * 0.3, to = endP + UP * 0.3, c = c, w = W })
				S.warn(S.ground(p + rd * 15), W * 0.6 + 2, 0.8, c)
				S.seq({
					{ 0.8, function()
						if not okm(rec, bus) then
							return
						end
						local seen = {}
						local last = p
						S.fx("dash", { model = bus, c = c })
						S.anim(0.7, function(a)
							if not bus.Parent then
								return
							end
							local q = S.ground(p:Lerp(endP, a * a))
							S.place(bus, f1 + (q - f1.Position))
							S.sweep(u, last + rd * (L * 0.4) + UP * 1.5, q + rd * (L * 0.4) + UP * 1.5, W * 0.5 + 1, 10 * k, { knock = 65, up = 20, fx = item.fx, bag = rec }, seen)
							last = q
						end, function()
							if bus.Parent then
								S.fade(bus, 0.4)
							end
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot or S.front(u, 7), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
