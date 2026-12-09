-- TRATTORE (stella D): il trattore carica lento come sempre. In piu' abbassa l'aratro ("BRUM BRUM!"),
-- la corsia si segna a terra e lui ara dritto lasciando solchi scuri: chi e' sulla strada viene
-- rivoltato come una zolla. Dai solchi saltano fuori zucche e carote che volano sui nemici (ognuna col
-- suo cerchio), e alla fine dal retro sgancia una balla di fieno che rotola sull'ultimo rimasto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(95, 65, 40)
	local STEEL = Color3.fromRGB(110, 110, 115)
	local HAY = Color3.fromRGB(225, 190, 90)
	local ORANGE = Color3.fromRGB(255, 140, 30)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	-- una verdura che salta dal solco sul nemico piu' vicino
	local function veggie(me, rec, from, i)
		local item = rec.item
		local t = S.enemy(me, 22)
		if not t then
			return
		end
		local at = S.ground(G.pos(t))
		S.warn(at, 3, 0.6, ORANGE)
		local v
		if i == 2 then
			v = S.prop("food_round", "pumpkin", { ORANGE, Color3.fromRGB(60, 140, 40) }, 1.4)
		else
			v = S.part({ size = Vector3.new(0.6, 0.6, 2), color = ORANGE, life = 2 })
		end
		S.remove(v, 2)
		S.fly(v, from, at + UP, 0.6, 7, function()
			S.fx("pop", { pos = at + UP, r = 2, c = ORANGE })
			if t.alive and near(t, at, 3) then
				S.hitOne(me, t, 4 * S.mul(item), { knock = 15, fx = item.fx, bag = rec })
				S.show("label", t, { tx = i == 2 and "ZUCCATA!" or "CAROTA!", c = ORANGE })
			end
			S.fade(v, 0.3)
		end, 1.5)
	end

	local function plow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DIRT)
		S.hold(me, 4.2)
		local h = math.clamp(me.height or 4, 2, 10)
		local L = math.clamp((me.radius or 3) * 1.2, 2, 8)
		local a0 = me.pos
		local dir = G.flatDir(a0, G.pos(t))
		me.facing = dir
		local b0 = S.ground(a0 + dir * 18)
		S.say(model, "BRUM BRUM!", HAY, 0.9)
		for i = 1, 4 do
			S.warn(S.ground(a0:Lerp(b0, i / 4)), 3, 0.8, c)
		end
		-- l'aratro davanti che si abbassa
		local blade = S.part({ size = Vector3.new(h * 0.9, 0.9, 1.6), shape = "Wedge", color = STEEL, mat = "Metal", life = 3 })
		S.anim(2.4, function(a)
			if blade.Parent and me.alive then
				local drop = math.min(1, a * 4)
				blade.CFrame = S.face(me.pos + dir * (L + 0.8) + UP * (1.8 - 1.4 * drop), -dir)
			end
		end, function()
			S.remove(blade)
		end)
		S.seq({ { 0.8, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen = {}
			local last = a0 + dir * L
			local strips = 0
			local pops = 0
			S.anim(1.4, function(a)
				if not me.alive then
					return
				end
				local p = a0:Lerp(b0, a)
				me.pos = p
				me.facing = dir
				local tip = p + dir * L
				local got = S.sweep(me, last + UP, tip + UP, 2.6, 6 * k, { knock = 25, up = 35, fx = item.fx, bag = rec }, seen)
				if got[1] then
					S.show("label", got[1], { tx = "ZOLLA!", c = c })
				end
				last = tip
				-- i solchi dietro
				if a * 6 > strips and strips < 6 then
					strips = strips + 1
					local s = S.ground(p - dir * L)
					local f = S.part({ size = Vector3.new(h * 0.7, 0.2, 3), cf = S.face(s + UP * 0.1, dir), color = DIRT, mat = "Ground", life = 4 })
					S.fade(f, 3.8)
					S.fx("poof", { pos = s, r = 1.5, c = c })
				end
				-- e le verdure che ne saltano fuori
				if a * 3 > pops + 0.5 and pops < 3 then
					pops = pops + 1
					veggie(me, rec, S.ground(p - dir * L) + UP, pops)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la balla di fieno sganciata dal retro
				local e = S.enemy(me, 30)
				local from = S.ground(me.pos - dir * (L + 1.5))
				local rd = e and G.flatDir(from, G.pos(e)) or -dir
				local to = S.ground(from + rd * 16)
				S.say(model, "FIENO IN ARRIVO!", HAY, 0.8)
				for i = 1, 3 do
					S.warn(S.ground(from:Lerp(to, i / 3)), 3, 0.7, HAY)
				end
				local bale = S.part({ size = Vector3.new(3, 3, 3), shape = "Cylinder", color = HAY, mat = "Grass", life = 2.6 })
				local seen2 = {}
				local prev = from
				S.anim(0.7, function()
					if bale.Parent then
						bale.CFrame = CFrame.lookAt(from + UP * 1.5, from + UP * 1.5 + rd)
					end
				end, function()
					S.anim(0.7, function(a)
						if not bale.Parent then
							return
						end
						local p = from:Lerp(to, a)
						bale.CFrame = CFrame.lookAt(p + UP * 1.5, p + UP * 1.5 + rd) * CFrame.Angles(-a * 8, 0, 0)
						local got = S.sweep(me, prev + UP, p + UP, 2.2, 7 * k, { knock = 45, fx = item.fx, bag = rec }, seen2)
						if got[1] then
							S.show("label", got[1], { tx = "BALLA!", c = HAY })
						end
						prev = p
					end, function()
						S.show("props", to + UP, { c = HAY, n = 6, mode = "wedge" })
						S.fade(bale, 0.4)
					end)
				end)
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 24,
				pause = 4,
				next = G.now() + 0.8,
				fn = function(me, t)
					return plow(me, t, rec)
				end,
			}
		end,
	}
end
