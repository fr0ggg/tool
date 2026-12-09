-- DRAGHETTO (stella D): il draghetto sputa le sue palline di fuoco come sempre. In piu' ogni tanto
-- prova il colpo grosso: spalanca la bocca e... "PUFF?", solo uno sbuffo di fumo. Ci riprova e gli
-- viene il singhiozzo ("HIC!"), con un saltello. Alla terza si gonfia (cerchio sotto il nemico), e
-- parte una palla di fuoco enorme: il contraccolpo lo fa rotolare all'indietro a zampe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local SMOKE = Color3.fromRGB(150, 150, 150)

	local function mouth(me)
		local h = math.clamp(me.height or 3, 2, 8)
		return me.pos + UP * (h * 0.7 + (me.hover or 0)) + me.facing * (h * 0.5)
	end

	local function jaw(model, open)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(open and 35 or 0), 0, 0), 0.15)
		S.pose(model, "Head", CFrame.Angles(math.rad(open and -15 or 0), 0, 0), 0.15)
	end

	local function tryFire(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 2)
		local c = G.fxColor(item.fx, FIRE)
		S.hold(me, 3.4)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local base = me.hover or 0
		local target
		S.seq({
			-- 1) solo fumo
			{ 0, function()
				jaw(model, true)
				S.show("smoke", mouth(me), { c = SMOKE, n = 4 })
				S.say(model, "PUFF?", SMOKE, 0.7)
			end },
			{ 0.3, function()
				jaw(model, false)
			end },
			-- 2) il singhiozzo
			{ 0.6, function()
				if not me.alive then
					return
				end
				S.say(model, "HIC!", c, 0.6)
				S.fx("pop", { pos = mouth(me), r = 1, c = c })
				S.anim(0.3, function(a)
					if me.alive then
						me.hover = base + 1.6 * math.sin(a * math.pi)
					end
				end)
			end },
			-- 3) si gonfia: il cerchio si fissa sotto il nemico
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				target = S.ground(t.alive and G.pos(t) or (me.pos + me.facing * 12))
				me.facing = G.flatDir(me.pos, target)
				S.warn(target, 6 * sz, 0.9, c)
				S.say(model, "ORA SI'...", c, 0.8)
				S.show("meter", model, { tx = "FUOCO", c = c, dur = 0.9 })
				-- la fiamma che si gonfia in bocca
				local glow = S.part({ size = Vector3.new(0.4, 0.4, 0.4), shape = "Ball", color = c, neon = true, transp = 0.2, life = 1 })
				S.anim(0.85, function(a)
					if glow.Parent and me.alive then
						local d = 0.4 + 1.8 * a * sz
						glow.Size = Vector3.new(d, d, d)
						glow.CFrame = CFrame.new(mouth(me))
					end
				end, function()
					S.remove(glow)
				end)
			end },
			{ 2.0, function()
				if not (me.alive and S.alive(rec) and target) then
					return
				end
				jaw(model, true)
				local from = mouth(me)
				local ball = S.part({ size = Vector3.new(2.6, 2.6, 2.6) * sz, shape = "Ball", color = c, neon = true, cf = CFrame.new(from), life = 1 })
				S.fly(ball, from, target + UP, 0.4, 3, function()
					S.remove(ball)
					S.show("label", target + UP * 5, { tx = "FWOOOM!", c = c })
					S.boom(me, target, 6 * sz, 12 * k, { fx = item.fx, burn = 1.5, knock = 40, c = c, bag = rec })
				end)
				-- contraccolpo: rotola indietro con le zampe all'aria
				local a0 = me.pos
				local back = S.ground(a0 - me.facing * 6)
				for _, leg in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR", "LegL", "LegR" }) do
					S.pose(model, leg, CFrame.Angles(math.rad(-120), 0, 0), 0.2)
				end
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = a0:Lerp(back, S.ease.out(a))
						me.hover = base + 2 * math.sin(a * math.pi)
					end
				end, function()
					if not model.Parent then
						return
					end
					S.say(model, "UFF... CE L'HO FATTA!", c, 1)
					S.show("sparkle", mouth(me) + UP, { c = Color3.fromRGB(255, 240, 120), n = 5 })
				end)
			end },
			{ 3.1, function()
				if model.Parent then
					jaw(model, false)
					for _, leg in ipairs({ "LegFL", "LegFR", "LegBL", "LegBR", "LegL", "LegR" }) do
						S.pose(model, leg, CFrame.new(), 0.25)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return tryFire(me, t, rec)
				end,
			}
		end,
	}
end
