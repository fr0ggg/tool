-- RUSPA (stella B): la ruspa abbassa la pala con un "CLONK", la corsia si segna a terra e lei avanza
-- spingendo un'onda di terra che cresce: chi ci finisce dentro viene raccolto e spinto avanti con lei.
-- In fondo alza la pala in alto (cerchio marrone dove scarichera'), la rovescia e copre tutti con un
-- mucchio di terra ("SEPOLTI!") che li rallenta. Poi fa marcia indietro col cicalino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(125, 85, 50)
	local DARK = Color3.fromRGB(85, 60, 35)
	local YELLOW = Color3.fromRGB(255, 200, 40)
	local STEEL = Color3.fromRGB(120, 120, 125)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.6, h * 2)
		end
		return h * 2, h * 1.2
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YELLOW)
		local dozer = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.6, 3.5, 7) })
		rec.model = dozer
		local h = math.clamp(S.height(dozer), 3, 9)
		local L, W = sizeOf(dozer, h)
		local P0 = S.ground(spot - dir * 2)
		local runDir = dir
		S.place(dozer, S.face(P0, dir) - UP * h)
		S.fx("uproot", { pos = P0, r = W * 0.7 })
		S.anim(0.5, function(a)
			if dozer.Parent then
				S.place(dozer, S.face(P0, dir) - UP * (h * (1 - S.ease.out(a))))
			end
		end)
		local extra = {}
		rec.extra = extra

		-- la pala davanti (una lastra che sale e scende) e l'onda di terra
		local blade = S.part({ size = Vector3.new(W * 1.15, h * 0.45, 0.4), color = STEEL, mat = "DiamondPlate", life = 8 })
		local wave = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DIRT, mat = "Ground", transp = 1, life = 8 })
		extra[1], extra[2] = blade, wave
		local st = { lift = 0.5, tilt = 0, wave = 0 }
		S.loop(function()
			if not okm(rec, dozer) then
				return false
			end
			local cf = S.cf(dozer)
			local bcf = cf * CFrame.new(0, h * (0.2 + st.lift * 0.9), -L * 0.5 - 0.6) * CFrame.Angles(math.rad(st.tilt), 0, 0)
			blade.CFrame = bcf
			if st.wave > 0.05 then
				wave.Transparency = 0
				local r = st.wave
				wave.Size = Vector3.new(W * 1.1, r, r * 1.2)
				wave.CFrame = cf * CFrame.new(0, r * 0.3, -L * 0.5 - 1 - r * 0.6)
			else
				wave.Transparency = 1
			end
			return true
		end, 8)

		local endP
		S.seq({
			-- 1) pala giu' e corsia d'avviso
			{ 0.6, function()
				if not okm(rec, dozer) then
					return
				end
				local e = S.enemy(u, 45)
				local goal = e and G.pos(e) or (P0 + dir * 18)
				runDir = G.flatDir(P0, goal)
				if runDir.Magnitude < 0.1 then
					runDir = dir
				end
				S.place(dozer, S.face(P0, runDir))
				local len = math.clamp((Vector3.new(goal.X, P0.Y, goal.Z) - P0).Magnitude + 6, 14, 30)
				endP = S.ground(P0 + runDir * len)
				S.anim(0.3, function(a)
					st.lift = 0.5 * (1 - a)
				end)
				S.say(dozer, "CLONK!", STEEL, 0.7)
				S.fx("line", { from = P0 + UP * 0.2, to = endP + UP * 0.2, c = DIRT, w = W + 1 })
				S.warn(S.ground((P0 + endP) / 2), W * 0.6 + 1, 0.8, c)
			end },
			-- 2) avanza con l'onda di terra che cresce e raccoglie i nemici
			{ 1.4, function()
				if not (okm(rec, dozer) and endP) then
					return
				end
				S.say(dozer, "SI SCAVA!", YELLOW, 0.9)
				local face = S.face(P0, runDir)
				local caught = {}
				st.caught = caught
				local puff = 0
				S.anim(1.3, function(a, dt)
					if not dozer.Parent then
						return
					end
					local p = S.ground(P0:Lerp(endP, S.ease.inOut(a)))
					S.place(dozer, face + (p - face.Position) + UP * (math.sin(a * 40) * 0.08))
					st.wave = 1 + a * h * 0.7
					local front = p + runDir * (L * 0.5 + 1.5 + st.wave * 0.5)
					-- chi e' davanti alla pala viene preso e spinto
					for _, o in ipairs(G.targets(u.team, front + UP, W * 0.6 + 1.5)) do
						if not caught[o.u] then
							caught[o.u] = true
							S.hitOne(u, o.u, 7 * k, { knock = 0, fx = item.fx, bag = rec })
							S.show("label", o.u, { tx = "RACCOLTO!", c = DIRT })
						end
					end
					for t in pairs(caught) do
						if t.alive then
							local tp = G.pos(t)
							local want = front + runDir * 1
							local d = Vector3.new(want.X - tp.X, 0, want.Z - tp.Z)
							if d.Magnitude > 0.3 then
								G.pull(t, d.Unit * math.min(d.Magnitude, 30 * dt))
							end
						end
					end
					if a >= puff then
						puff = a + 0.15
						S.fx("poof", { pos = front, r = 2.5, c = DIRT })
					end
				end)
			end },
			-- 3) alza la pala: cerchio dove scarica
			{ 2.8, function()
				if not (okm(rec, dozer) and endP) then
					return
				end
				-- scarica dove sono finiti i nemici raccolti (o davanti alla pala)
				local drop = S.ground(endP + runDir * (L * 0.5 + 3))
				local sum, n = Vector3.new(), 0
				for t in pairs(st.caught or {}) do
					if t.alive and (G.pos(t) - drop).Magnitude < 16 then
						sum = sum + G.pos(t)
						n = n + 1
					end
				end
				if n > 0 then
					drop = S.ground(sum / n)
				end
				st.dropAt = drop
				S.anim(0.5, function(a)
					st.lift = 2.4 * S.ease.out(a)
					st.wave = math.max(0, (1 + h * 0.7) * (1 - a))
				end)
				S.warn(drop, 6, 0.8, DIRT)
				S.say(dozer, "OPLA'!", YELLOW, 0.8)
				-- la terra sale con la pala
				local load = S.part({ shape = "Ball", size = Vector3.new(W, h * 0.4, h * 0.5), color = DIRT, mat = "Ground", life = 3 })
				extra[#extra + 1] = load
				S.anim(0.8, function()
					if load.Parent and blade.Parent then
						load.CFrame = blade.CFrame * CFrame.new(0, h * 0.3, -0.6)
					end
				end)
				st.load = load
			end },
			-- 4) rovescia la terra: SEPOLTI!
			{ 3.6, function()
				if not (okm(rec, dozer) and st.dropAt) then
					return
				end
				local drop = st.dropAt
				S.anim(0.25, function(a)
					st.tilt = -100 * a
				end)
				local load = st.load
				if load and load.Parent then
					S.fly(load, load.Position, drop + UP * 1, 0.3, 1, function()
						S.remove(load)
					end)
				end
				S.seq({
					{ 0.3, function()
						if not S.alive(rec) then
							return
						end
						local mound = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(drop), color = DARK, mat = "Ground", life = 4 })
						extra[#extra + 1] = mound
						S.anim(0.3, function(a)
							if mound.Parent then
								local r = 1 + 9 * S.ease.back(a)
								mound.Size = Vector3.new(r, r * 0.5, r)
							end
						end)
						S.show("props", drop + UP * 2, { c = DIRT, n = 12, mode = "cube", size = 0.6 })
						S.show("label", drop + UP * 5, { tx = "SEPOLTI!", c = YELLOW })
						S.fx("thud", { pos = drop, r = 6 })
						S.shake(drop, 1.5)
						local _, list = S.hit(u, drop + UP * 1.5, 6, 12 * k, { knock = 10, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "slow", 2.5, 0.5, u)
						end
						S.seq({
							{ 2.0, function()
								if mound.Parent then
									S.fade(mound, 1)
								end
							end },
						})
					end },
				})
			end },
			-- 5) marcia indietro col cicalino
			{ 4.6, function()
				if not okm(rec, dozer) then
					return
				end
				st.tilt = 0
				st.lift = 0.5
				local f0 = S.cf(dozer)
				S.say(dozer, "BIP... BIP... BIP...", Color3.fromRGB(255, 160, 60), 1.2)
				S.anim(1.0, function(a)
					if dozer.Parent then
						S.place(dozer, f0 - runDir * (14 * a))
					end
				end, function()
					if dozer.Parent then
						S.fade(dozer, 0.4)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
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
