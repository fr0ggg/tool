-- GUERRIERO NINJA (stella A): i ninja appaiono in una nuvola di fumo, primo piano sugli occhi
-- rossi (cinematica). In battaglia un ninja fa uscire tre ombre dal fumo: tutti insieme lanciano
-- le stelle ninja sul punto segnato a terra. Poi ombre e ninja spariscono in uno sbuffo e il
-- ninja riappare alle spalle del nemico (fumo d'avviso 0,6 s prima) con un fendente.
return function(G, S)
	local SMOKE = Color3.fromRGB(70, 70, 80)
	local SHADOW = Color3.fromRGB(25, 25, 32)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local EYE = Color3.fromRGB(255, 40, 40)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		return t
	end

	local function shadowStrike(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local fx = fxOf(item)
		local h = math.clamp(me.height or 5, 3, 10)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local speed = me.speed
		me.speed = 0

		-- 1) tre ombre escono dal fumo attorno al ninja
		S.fx("poof", { c = SMOKE, pos = me.pos + UP * 2, r = 4 })
		local clones = {}
		local offs = { side * 3.5 - dir * 1.5, -side * 3.5 - dir * 1.5, -dir * 3.5 }
		for i = 1, 3 do
			local at = S.ground(me.pos + offs[i])
			local body = S.part({ size = Vector3.new(1.3, h * 0.6, 0.8), cf = S.face(at + UP * (h * 0.3), dir), color = SHADOW, transp = 0.35, life = 2.2 })
			local head = S.part({ size = Vector3.new(1.1, 1.1, 1.1) * (h / 5), pos = at + UP * (h * 0.7), shape = "Ball", color = SHADOW, transp = 0.35, life = 2.2 })
			clones[i] = { body = body, head = head, at = at }
			S.fx("poof", { c = SMOKE, pos = at + UP * 2, r = 2.5 })
		end
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.25)
		S.say(model, "OMBRE!", Color3.fromRGB(230, 230, 240), 0.7)
		S.warn(tp, 3.5, 0.6, EYE)

		-- 2) quattro stelle ninja insieme sul punto segnato
		S.seq({
			{ 0.6, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(40), 0, 0), 0.12)
				local froms = { me.pos + UP * (h * 0.6) }
				for i = 1, #clones do
					froms[#froms + 1] = clones[i].at + UP * (h * 0.6)
				end
				for i = 1, #froms do
					local star = S.part({ size = Vector3.new(0.15, 1.1, 1.1), color = STEEL, mat = "Metal", life = 1 })
					local land = tp + UP * 1 + side * ((i - 2.5) * 0.6)
					S.fly(star, froms[i], land, 0.35, 1.5, function()
						S.hit(me, land, 2.2, 3 * k, { fx = fx, knock = 8, bag = rec })
						S.remove(star)
					end, 3)
				end
				S.say(tp + UP * 3, "SHING!", STEEL, 0.5)
			end },
			-- 3) tutti spariscono nel fumo; dove riapparira' esce gia' il fumo
			{ 1.1, function()
				for i = 1, #clones do
					local cl = clones[i]
					if cl.body.Parent then
						S.fx("poof", { c = SMOKE, pos = cl.at + UP * 2, r = 2.5 })
						S.remove(cl.body)
						S.remove(cl.head)
					end
				end
				if not (me.alive and model.Parent and S.alive(rec)) then
					me.speed = speed
					return
				end
				S.fx("poof", { c = SMOKE, pos = me.pos + UP * 2, r = 3.5 })
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				local now = t.alive and S.ground(G.pos(t)) or tp
				local back = (t.root and t.root.Parent) and -Vector3.new(t.root.CFrame.LookVector.X, 0, t.root.CFrame.LookVector.Z) or G.flatDir(me.pos, now)
				if back.Magnitude < 0.1 then
					back = dir
				end
				local dest = S.ground(now + back.Unit * 3)
				rec.ninjaDest = rec.ninjaDest or {}
				rec.ninjaDest[me] = { dest = dest, hit = now }
				S.fx("cloud", { c = SMOKE, pos = dest + UP * 1.5, r = 2.5, time = 0.7 })
				S.warn(now, 3, 0.6, EYE)
			end },
			-- 4) alle spalle: fendente
			{ 1.7, function()
				me.speed = speed
				local d = rec.ninjaDest and rec.ninjaDest[me]
				if not (d and me.alive and model.Parent and S.alive(rec)) then
					return
				end
				me.pos = d.dest
				me.facing = G.flatDir(d.dest, d.hit)
				S.fx("poof", { c = SMOKE, pos = d.dest + UP * 2, r = 3 })
				S.say(model, "ALLE SPALLE!", Color3.fromRGB(230, 230, 240), 0.8)
				S.fx("swing", { arc = 140, c = STEEL, model = model, reach = 4 })
				S.hit(me, d.hit, 3, 6 * k, { fx = fx, knock = 35, bag = rec })
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			rec.life = 11
			rec.expires = G.now() + 11
			if not (u and first and first.model) then
				return
			end
			for _, me in ipairs(rec.units) do
				S.fx("poof", { c = SMOKE, pos = me.pos + UP * 2, r = 4 })
				S.fx("cloud", { c = SMOKE, pos = me.pos + UP * 1.5, r = 4, time = 1.2 })
			end
			local h = math.clamp(first.height or 5, 3, 10)
			local look = G.flatDir(G.pos(first), G.pos(u))
			local side = Vector3.new(-look.Z, 0, look.X)
			local head = first.pos + UP * (h * 0.86)
			-- occhi rossi che si accendono nel fumo
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ size = Vector3.new(0.35, 0.12, 0.1) * (h / 5), color = EYE, neon = true, transp = 1, life = 1.8 })
			end
			S.anim(1.7, function(a)
				for i = 1, 2 do
					local e = eyes[i]
					if e.Parent and first.alive then
						local hp = first.pos + UP * (h * 0.86) + look * (h * 0.13) + side * ((i - 1.5) * 0.45 * (h / 5))
						e.CFrame = CFrame.lookAt(hp, hp + look)
						e.Transparency = (a < 0.15 or (a > 0.55 and a < 0.6)) and 1 or 0
					end
				end
			end)
			S.cine(u, {
				title = "OMBRE IN AZIONE!",
				c = Color3.fromRGB(255, 120, 120),
				shots = {
					{ from = head + look * 2.6, at = head, t = 0.9, fov = 35 },
					{ from = G.pos(u) + UP * 3 - look * 2 + side * 3, at = first.pos + UP * 2, t = 1.0, fov = 65 },
				},
			})
			S.seq({
				{ 1.0, function()
					for i, me in ipairs(rec.units) do
						if me.alive and me.model then
							S.say(me.model, i == 1 and "..." or "HM.", Color3.fromRGB(230, 230, 240), 0.8)
						end
					end
				end },
			})
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 2,
				fn = function(me, t)
					return shadowStrike(me, t, rec)
				end,
			}
		end,
	}
end
