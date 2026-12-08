-- CARRO ARMATO (stella A): il carro si gira lentamente verso la camera col cannone puntato
-- (cinematica), sbuffa e suona la tromba. In battaglia alterna due mosse:
--  - COLPO ENORME: mirino rosso e cerchio a terra (0,8 s), poi la cannonata col rinculo che fa
--    sobbalzare il carro all'indietro;
--  - SCHIACCIASASSI: la corsia si illumina (0,7 s), poi parte in avanti sui cingoli e chi
--    travolge resta schiacciato come una frittella ("SPLAT!") per poi rigonfiarsi ("POP!").
return function(G, S)
	local RED = Color3.fromRGB(255, 60, 40)
	local ORANGE = Color3.fromRGB(255, 160, 60)
	local SMOKE = Color3.fromRGB(90, 90, 90)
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

	local function muzzle(me)
		local root = me.model and me.model.PrimaryPart
		local a = root and root:FindFirstChild("Muzzle")
		if a and a:IsA("Attachment") then
			return a.WorldPosition
		end
		local h = me.height or 5
		return me.pos + UP * (h * 0.55) + me.facing * (h * 0.9)
	end

	-- COLPO ENORME
	local function bigShot(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local r = 6 * sz
		local tp = S.ground(G.pos(t))
		local speed = me.speed
		me.speed = 0
		me.facing = G.flatDir(me.pos, tp)
		S.fx("line", { c = RED, from = muzzle(me), to = tp + UP, w = 0.25 })
		S.warn(tp, r, 0.8, RED)
		S.say(me.model, "PUNTAMENTO...", ORANGE, 0.8)
		S.seq({
			{ 0.8, function()
				if not (me.alive and me.model and me.model.Parent and S.alive(rec)) then
					me.speed = speed
					return
				end
				local m = muzzle(me)
				S.fx("muzzle", { c = ORANGE, pos = m })
				S.fx("poof", { c = SMOKE, pos = m, r = 3 })
				local shell = S.part({ size = Vector3.new(0.9, 0.9, 0.9), pos = m, shape = "Ball", color = Color3.fromRGB(50, 50, 45), life = 1 })
				S.fly(shell, m, tp + UP * 0.5, 0.22, 1, function()
					S.remove(shell)
					S.fx("boom", { c = ORANGE, pos = tp, r = r })
					S.shake(tp, 2)
					S.hit(me, tp + UP, r, 12 * k, { fx = fxOf(item), knock = 55, bag = rec })
					S.say(tp + UP * 3, "KA-BOOM!", ORANGE, 0.8)
				end)
				-- rinculo: il carro sobbalza e arretra
				local back = -me.facing
				local start = me.pos
				S.anim(0.45, function(a)
					if me.alive then
						me.hover = 1.8 * math.sin(a * math.pi)
						me.pos = S.ground(start + back * 2.5 * S.ease.out(a))
					end
				end, function()
					if me.alive then
						me.hover = 0
					end
				end)
				S.say(me.model, "BADABOOM!", ORANGE, 0.7)
			end },
			{ 1.4, function()
				me.speed = speed
			end },
		})
		return true
	end

	-- SCHIACCIASASSI
	local function roller(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local dir = G.flatDir(me.pos, G.pos(t))
		local start = me.pos
		local len = 18
		local stop = S.ground(start + dir * len)
		local speed = me.speed
		me.speed = 0
		me.facing = dir
		S.fx("line", { c = ORANGE, from = start + UP * 0.5, to = stop + UP * 0.5, w = (me.radius or 2) * 2 })
		S.warn(stop, 4, 0.7, ORANGE)
		S.say(me.model, "VRRRUUUM!", ORANGE, 0.8)
		S.fx("poof", { c = SMOKE, pos = start - dir * 4 + UP * 2, r = 2.5 })
		local flat = {}
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					me.speed = speed
					return
				end
				S.fx("dash", { c = ORANGE, model = me.model })
				S.anim(0.7, function(a)
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.facing = dir
					me.pos = S.ground(start:Lerp(stop, a))
					local _, list = S.hit(me, me.pos + UP, (me.radius or 2) + 1.5, 8 * k, { fx = fxOf(item), stun = 1, knock = 20, skip = flat, bag = rec })
					for i = 1, #list do
						local o = list[i].u
						if not flat[o] then
							flat[o] = true
							local at = G.pos(o)
							S.say(at + UP * 2, "SPLAT! FRITTELLA!", ORANGE, 1)
							G.after(1.2, function()
								if o.alive then
									S.fx("pop", { c = Color3.new(1, 1, 1), pos = G.pos(o) + UP, r = 2.5 })
									S.say(G.pos(o) + UP * 3, "...POP!", Color3.new(1, 1, 1), 0.8)
								end
							end, "frittella")
						end
					end
				end, function()
					me.speed = speed
				end)
			end },
		})
		return true
	end

	return {
		spec = { atk = "tank" },
		onSpawn = function(rec)
			local u = S.owner(rec)
			local me = rec.units[1]
			rec.life = 11
			rec.expires = G.now() + 11
			if not (u and me and me.model) then
				return
			end
			local p = me.pos
			local h = math.clamp(me.height or 6, 3, 20)
			local toCam = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toCam.Z, 0, toCam.X)
			-- si gira piano verso la camera
			local speed = me.speed
			me.speed = 0
			S.anim(1.2, function(a)
				if me.alive then
					local d = side:Lerp(toCam, S.ease.inOut(a))
					if d.Magnitude > 0.05 then
						me.facing = d.Unit
					end
				end
			end, function()
				if me.alive then
					me.speed = speed
				end
			end)
			S.cine(u, {
				title = "CINGOLI PRONTI!",
				c = ORANGE,
				shots = {
					{ from = p + toCam * (h * 1.6) + UP * (h * 0.45), at = p + UP * (h * 0.5), t = 1.2, fov = 50 },
					{ from = p + side * (h * 2.5) + UP * (h * 0.8), at = p + UP * (h * 0.4), t = 0.9, fov = 65 },
				},
			})
			S.seq({
				{ 0.3, function()
					if me.alive then
						S.say(me.model, "PRRRM PRRRM!", Color3.fromRGB(220, 220, 220), 0.9)
						S.fx("poof", { c = SMOKE, pos = me.pos - me.facing * h + UP * 2, r = 3 })
					end
				end },
				{ 1.3, function()
					if me.alive then
						S.say(me.model, "TUU-TUUU!", ORANGE, 0.9)
						S.shake(me.pos, 1)
					end
				end },
			})
			-- niente attacchi durante l'entrata
			if me.special then
				me.special.next = G.now() + 1.8
			end
		end,
		onUnit = function(u, rec)
			-- la botta normale (da vicino) e' leggera: le mosse vere sono cannonata e schiacciasassi
			u.dmg = math.max(5, (rec.item.d or 30) * 0.4)
			u.special = {
				every = 4.5,
				range = 45,
				pause = 2,
				fn = function(me, t)
					rec.tankN = (rec.tankN or 0) + 1
					if rec.tankN % 2 == 1 then
						return bigShot(me, t, rec)
					end
					return roller(me, t, rec)
				end,
			}
		end,
	}
end
