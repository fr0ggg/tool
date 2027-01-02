-- SCHELETRO (stella A): un mucchio di ossa saltella e si ricompone (cinematica). Gli scheletri ballano,
-- poi lanciano le proprie ossa come boomerang; oppure si smontano e si ricompongono di colpo accanto al
-- nemico piu' vicino. Se uno cade resta un mucchietto di ossa: se nessuno lo rompe, si rimonta (una volta).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 228, 205)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	local function bone(len, life)
		return S.part({ shape = "Cylinder", size = Vector3.new(len or 1.6, 0.35, 0.35), color = BONE, life = life or 3 })
	end

	-- ossa sparse che saltellano e volano su a formare lo scheletro
	local function assemble(rec, me, withCine)
		local u = S.owner(rec)
		local p = me.pos
		local h = math.clamp(me.height or 5, 2, 15)
		local speed = me.speed
		me.speed = 0
		me.hover = -(h + 3)
		me.cool = G.now() + 2.2
		if me.special then
			me.special.next = G.now() + 2.8
		end
		local bones = {}
		for i = 1, 5 do
			local a = i * 1.26
			local b = bone(1 + (i % 3) * 0.4, 2.5)
			local g = S.ground(p + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2) + UP * 0.2
			b.CFrame = CFrame.new(g) * CFrame.Angles(0, a, 0)
			bones[i] = { part = b, pos = g }
		end
		S.say(p + UP * 2, "CLACK CLACK...", BONE, 1)
		if withCine and u then
			local toward = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toward.Z, 0, toward.X)
			S.cine(u, {
				title = "OSSA IN PIEDI!",
				c = BONE,
				shots = {
					{ from = p + toward * 7 + side * 2 + UP * 1.5, at = p + UP * 0.5, t = 0.9, fov = 50 },
					{ from = p + toward * 8 - side * 3 + UP * h * 0.8, at = p + UP * h * 0.6, t = 1.0, fov = 55 },
				},
			})
		end
		-- due saltelli
		for j = 0, 1 do
			S.seq({
				{ j * 0.4, function()
					for i = 1, #bones do
						local b = bones[i]
						if b.part.Parent then
							S.fly(b.part, b.pos, b.pos, 0.35, 1 + (i % 2), nil, 1)
						end
					end
				end },
			})
		end
		-- su a formare il corpo
		S.seq({
			{ 0.9, function()
				for i = 1, #bones do
					local b = bones[i]
					if b.part.Parent then
						S.fly(b.part, b.pos, p + UP * (h * (0.2 + i * 0.14)), 0.4, 1, function()
							S.remove(b.part)
						end, 1)
					end
				end
			end },
			{ 1.3, function()
				if not me.alive then
					return
				end
				me.hover = 0
				me.speed = speed
				S.fx("poof", { pos = p + UP * h * 0.5, r = 2.5, c = BONE })
				if me.model then
					S.say(me.model, "ECCOMI!", BONE, 0.8)
					S.pose(me.model, "ArmL", CFrame.Angles(0, 0, math.rad(-120)), 0.2)
					S.pose(me.model, "ArmR", CFrame.Angles(0, 0, math.rad(120)), 0.2)
					G.after(0.5, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmL", CFrame.new(), 0.2)
							S.pose(me.model, "ArmR", CFrame.new(), 0.2)
						end
					end, "scheletro")
				end
			end },
		})
	end

	-- balletto (avviso con le scie) e tre ossa boomerang a ventaglio
	local function boneRang(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 5, 2, 15)
		local dir = G.flatDir(me.pos, G.pos(t))
		local from = me.pos + UP * h * 0.6
		local reach = 20
		S.say(model, "TIP TAP!", BONE, 0.7)
		for i = 0, 3 do
			S.seq({
				{ i * 0.15, function()
					if model.Parent then
						local s = i % 2 == 0 and 1 or -1
						S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-90 * s)), 0.12)
						S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(90 * s)), 0.12)
					end
				end },
			})
		end
		local dirs = {}
		for i = 1, 3 do
			dirs[i] = CFrame.Angles(0, math.rad((i - 2) * 22), 0):VectorToWorldSpace(dir)
			S.fx("line", { from = from, to = from + dirs[i] * reach, c = BONE, w = 0.25 })
		end
		S.warn(S.ground(from + dir * reach * 0.6), 4, 0.6, BONE)
		S.seq({
			{ 0.6, function()
				if not live(rec, me) then
					return
				end
				S.pose(model, "ArmL", CFrame.new(), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.1)
				S.say(model, "OSSA VOLANTI!", BONE, 0.8)
				for i = 1, 3 do
					local b = bone(1.8, 1.6)
					local out, back = {}, {}
					local far = from + dirs[i] * reach
					S.anim(1.1, function(a)
						if not (b.Parent and me.alive) then
							return
						end
						local home = me.pos + UP * h * 0.6
						local pp
						if a < 0.5 then
							pp = from:Lerp(far, S.ease.out(a * 2))
						else
							pp = far:Lerp(home, S.ease.inOut((a - 0.5) * 2))
						end
						b.CFrame = CFrame.new(pp) * CFrame.Angles(0, a * 30, 0)
						local set = a < 0.5 and out or back
						local _, list = S.hit(me, pp, 2.5, 3 * k, { knock = 15, fx = item.fx, skip = set, bag = rec })
						for j = 1, #list do
							set[list[j].u] = true
						end
					end, function()
						S.remove(b)
					end)
				end
			end },
			{ 1.8, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	-- si smonta e si ricompone accanto al nemico: avviso dove ricompare
	local function popNext(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 5, 2, 15)
		local start = me.pos
		local tp = G.pos(t)
		local side = Vector3.new(-(tp - start).Z, 0, (tp - start).X)
		side = side.Magnitude > 0.1 and side.Unit or Vector3.new(1, 0, 0)
		local dest = S.ground(tp + side * 3)
		local speed = me.speed
		me.speed = 0
		S.say(me.model, "CRAC!", BONE, 0.6)
		S.fx("poof", { pos = start + UP * h * 0.5, r = 2.5, c = BONE })
		me.hover = -(h + 3)
		me.untargetable = true
		S.warn(dest, 4, 0.7, BONE)
		for i = 1, 4 do
			local b = bone(1.2, 1.2)
			S.fly(b, start + UP * (h * 0.2 * i), dest + UP * (0.3 * i), 0.65, 6 + i, function()
				S.remove(b)
			end, 2)
		end
		S.seq({
			{ 0.7, function()
				me.untargetable = nil
				me.speed = speed
				if not live(rec, me) then
					return
				end
				me.pos = dest
				me.hover = 0
				me.facing = G.flatDir(dest, G.pos(t))
				S.fx("poof", { pos = dest + UP * h * 0.5, r = 3, c = BONE })
				S.say(me.model, "SORPRESA!", BONE, 0.8)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.08)
				S.hit(me, dest, 4, 5 * k, { knock = 35, fx = item.fx, bag = rec })
				G.after(0.4, function()
					if me.model and me.model.Parent then
						S.pose(me.model, "ArmR", CFrame.new(), 0.2)
					end
				end, "scheletro")
			end },
		})
		return true
	end

	local setup

	-- cade: mucchietto di ossa (si puo' rompere); se resta, si rimonta con meta' vita
	local function onFall(me, rec)
		if rec.bonesUsed or not S.alive(rec) then
			return
		end
		rec.bonesUsed = true
		local at = me.pos
		local item = rec.item
		local pile = G.spawnNpc({ item = item, pos = at, team = me.team, owner = me.owner, hp = 25, speed = 0, dmg = 0, atk = "cast", still = true, castRange = 0, life = 3, scale = 0.45, quiet = true })
		if not pile then
			return
		end
		pile.isBones = true
		pile.idea = rec
		rec.units[#rec.units + 1] = pile
		local bones = {}
		for i = 1, 5 do
			local a = i * 1.26
			local b = bone(1.2, 3)
			b.CFrame = CFrame.new(S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6) + UP * 0.2) * CFrame.Angles(0, a, 0)
			bones[i] = b
		end
		S.say(at + UP * 2, "CRIC... CRAC...", BONE, 1.4)
		S.seq({
			{ 1.5, function()
				for i = 1, #bones do
					if bones[i].Parent then
						S.fly(bones[i], bones[i].Position, at + UP * (0.5 + i * 0.4), 0.6, 2, function()
							S.remove(bones[i])
						end, 1)
					end
				end
			end },
			{ 2.2, function()
				if not (pile.alive and S.alive(rec)) then
					for i = 1, #bones do
						S.remove(bones[i])
					end
					return
				end
				G.dismissNpc(pile)
				local back = G.spawnNpc({ item = item, pos = at, team = me.team, owner = me.owner, hp = math.floor((me.maxHp or 55) * 0.5), speed = me.speed, dmg = me.dmg, atk = me.atk or "shoot", fx = item.fx, life = 10, quiet = true })
				if not back then
					return
				end
				back.reassembled = true
				back.aggro = 150
				back.idea = rec
				rec.units[#rec.units + 1] = back
				if G.Ideas and G.Ideas.decorate then
					pcall(G.Ideas.decorate, back.model, rec)
				end
				setup(back, rec)
				if back.special then
					back.special.next = G.now() + 1.5
				end
				S.fx("poof", { pos = at + UP * 2, r = 4, c = BONE })
				S.say(back.model, "DI NUOVO IO!", BONE, 1)
			end },
		})
	end

	setup = function(u, rec)
		local n = 0
		u.special = {
			every = 4.5,
			range = 26,
			pause = 1.6,
			next = G.now() + 2.8,
			fn = function(me, t)
				if not live(rec, me) then
					return false
				end
				n = n + 1
				if n % 2 == 1 then
					return boneRang(me, t, rec)
				end
				return popNext(me, t, rec)
			end,
		}
		if not u.reassembled then
			local old = u.onDeath
			u.onDeath = function(me, killer)
				if old then
					old(me, killer)
				end
				onFall(me, rec)
			end
		end
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model and not me.isBones and not me.reassembled then
					assemble(rec, me, i == 1)
				end
			end
		end,
		onUnit = function(u, rec)
			if u.isBones then
				return
			end
			setup(u, rec)
		end,
	}
end
