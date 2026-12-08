-- AQUILA (stella B): arriva dal cielo in picchiata con un "KRIIIEEE!" e una folata ad anello.
-- In battaglia sale altissima battendo le ali; sul nemico compare il suo "occhio": tre anelli dorati
-- che girano, lo seguono e si stringono mentre la sua ombra si allarga. Quando il mirino si blocca
-- (cerchio 0,6 s) chiude le ali e cala come un proiettile lasciando strisce d'aria: all'impatto un
-- boom sonico bianco lancia in aria chi e' sotto. Poi risale e con due colpi d'ala spazza via chi e'
-- davanti (solo spinta): "FWOOSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local WIND = Color3.fromRGB(235, 245, 255)
	local SHADOW = Color3.new(0, 0, 0)

	local function flap(model, n, speed)
		for i = 0, n - 1 do
			G.after(i * speed * 2, function()
				if model.Parent then
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(40)), speed)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-40)), speed)
				end
			end, "ali")
			G.after(i * speed * 2 + speed, function()
				if model.Parent then
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-30)), speed)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(30)), speed)
				end
			end, "ali")
		end
	end

	local function dive(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local high = 36
		local h0 = me.hover or 8
		S.hold(me, 3.4)
		S.say(model, "KRIII!", GOLD, 0.8)
		flap(model, 4, 0.12)
		S.anim(0.8, function(a)
			if me.alive then
				me.hover = h0 + (high - h0) * S.ease.out(a)
			end
		end)
		-- mirino: tre anelli che girano e si stringono + ombra che si allarga
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = c, neon = true, transp = 0.3, life = 2.4 })
		end
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = SHADOW, transp = 0.75, life = 2.4 })
		local spot = S.ground(G.pos(t))
		local locked = false
		S.anim(1.5, function(a, dt)
			if not locked and t.alive then
				spot = spot:Lerp(S.ground(G.pos(t)), math.min(1, (dt or 0.05) * 8))
			end
			if not locked and a >= 0.6 then
				locked = true
				S.warn(spot, 4.5, 0.6, c)
				S.say(spot + UP * 5, "!", GOLD, 0.6)
			end
			for i = 1, 3 do
				local r = (10 - i * 2) * (1 - 0.55 * a) + 1
				if rings[i].Parent then
					rings[i].Size = Vector3.new(0.2, r, r)
					rings[i].CFrame = CFrame.new(spot + UP * (0.2 + i * 0.05)) * CFrame.Angles(0, a * 6 * (i % 2 == 0 and -1 or 1), math.pi / 2)
				end
			end
			if shadow.Parent then
				local s = 1 + 6 * a
				shadow.Size = Vector3.new(0.15, s, s * 1.6)
				shadow.CFrame = CFrame.new(spot + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				shadow.Transparency = 0.75 - 0.3 * a
			end
		end, function()
			for i = 1, 3 do
				S.remove(rings[i])
			end
			S.remove(shadow)
		end)
		-- picchiata: ali chiuse, strisce d'aria, boom sonico
		S.seq({
			{ 1.1, function()
				if model.Parent then
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-80)), 0.15)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(80)), 0.15)
					S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.15)
				end
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local p0 = me.pos
				local hs = me.hover
				local trailAt = 0
				S.anim(0.3, function(a)
					if not me.alive then
						return
					end
					local e = a * a
					me.pos = S.ground(p0:Lerp(spot, e))
					me.hover = hs + (1.5 - hs) * e
					me.facing = G.flatDir(p0, spot)
					if a >= trailAt then
						trailAt = a + 0.25
						local here = me.pos + UP * me.hover
						local streak = S.part({ size = Vector3.new(0.15, 0.15, 4), cf = CFrame.lookAt(here, here + (spot - here)), color = WIND, neon = true, transp = 0.3, life = 0.5 })
						S.fade(streak, 0.4)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("nova", { pos = spot + UP, r = 6, c = WIND })
					S.show("ring", spot, { c = WIND, r = 7, n = 3 })
					S.show("label", spot + UP * 5, { tx = "SWOOSH... TAC!", c = c })
					S.shake(spot, 1.5)
					S.hit(me, spot, 4.5, 12 * k, { knock = 20, up = 70, fx = item.fx, bag = rec })
				end)
			end },
			-- risale e spazza via con due colpi d'ala (solo spinta)
			{ 1.75, function()
				if not me.alive then
					return
				end
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
				flap(model, 2, 0.15)
				local hs = me.hover
				S.anim(0.6, function(a)
					if me.alive then
						me.hover = hs + (10 - hs) * S.ease.out(a)
					end
				end)
				S.say(model, "FWOOSH!", WIND, 0.8)
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.fx("cone", { from = from + UP * 3, dir = me.facing, range = 14, c = WIND })
				local list = G.targets(me.team, from, 14)
				for i = 1, #list do
					local o = list[i].u
					if G.flatDir(from, G.pos(o)):Dot(me.facing) > 0.4 then
						G.knock(o, me.facing * 50 + UP * 15)
					end
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.hold(me, 1.2)
					local h1 = me.hover or 8
					S.anim(0.9, function(a)
						if me.alive then
							me.hover = 40 + (h1 - 40) * S.ease.out(a)
						end
					end, function()
						if me.alive and me.model then
							S.say(me.model, "KRIIIEEE!", GOLD, 1.2)
							S.show("ring", S.ground(me.pos), { c = WIND, r = 8, n = 2 })
							S.fx("pulse", { c = WIND, pos = me.pos + UP * 2, r = 8 })
						end
					end)
					flap(me.model, 3, 0.15)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 36,
				pause = 3,
				next = G.now() + 1.5,
				fn = function(me, t)
					if not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					return dive(me, t, rec)
				end,
			}
		end,
	}
end
