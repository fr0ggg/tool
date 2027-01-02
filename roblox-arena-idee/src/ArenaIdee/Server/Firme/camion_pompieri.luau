-- CAMION DEI POMPIERI (stella D): il camion arriva a sirene spiegate ("NII-NOO!") con le luci che
-- lampeggiano. La scala si allunga come un braccio sopra il nemico (cerchio azzurro) e dall'alto
-- piove acqua che spinge via chi c'e' sotto. Poi la scala si alza tutta ("ATTENZIONE!", cerchi lungo
-- la scala) e si abbassa di colpo come un martello: SBADABAM! Il camion riparte in retromarcia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 180, 255)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local RED = Color3.fromRGB(255, 50, 40)
	local BLUE = Color3.fromRGB(60, 120, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local truck = S.model(item, { height = 4.5 })
		local h = S.height(truck)
		rec.props = { truck }
		local from = S.ground(spot - dir * 28)
		local cur = spot
		S.place(truck, S.face(from, dir))
		local lights = {
			S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = RED, neon = true, life = 8 }),
			S.part({ size = Vector3.new(0.7, 0.7, 0.7), shape = "Ball", color = BLUE, neon = true, life = 8 }),
		}
		local ladder = S.part({ size = Vector3.new(1.4, 0.35, 1), color = STEEL, mat = "Metal", transp = 1, life = 8 })
		local drops = {}
		for i = 1, 4 do
			drops[i] = S.part({ size = Vector3.new(0.4, 1.4, 0.4), color = WATER, neon = true, transp = 1, life = 8 })
		end
		local base, tip, tgt = nil, nil, nil
		local raining = false
		S.say(truck, "NII-NOO! NII-NOO!", RED, 1.4)
		S.anim(0.9, function(a)
			if truck.Parent then
				cur = from:Lerp(spot, S.ease.out(a))
				S.place(truck, S.face(cur, dir))
			end
		end)
		-- sirene, scala e pioggia: un solo ciclo
		S.loop(function(dt, t)
			if not (truck.Parent and S.alive(rec)) then
				return false
			end
			local cf = S.cf(truck)
			local blink = (math.floor(t * 6) % 2 == 0)
			lights[1].CFrame = cf * CFrame.new(-0.7, h + 0.3, 0)
			lights[2].CFrame = cf * CFrame.new(0.7, h + 0.3, 0)
			lights[1].Transparency = blink and 0 or 0.8
			lights[2].Transparency = blink and 0.8 or 0
			base = cf.Position + UP * (h + 0.2)
			if tip then
				ladder.Transparency = 0
				ladder.Size = Vector3.new(1.4, 0.35, (tip - base).Magnitude)
				ladder.CFrame = CFrame.lookAt((base + tip) / 2, tip)
			end
			for i = 1, #drops do
				local d = drops[i]
				if raining and tgt then
					local ang = i * 1.7
					local fall = (t * 2 + i * 0.25) % 1
					d.Transparency = 0.2
					d.CFrame = CFrame.new(tgt + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (2 + i) + UP * (10 - fall * 10))
				else
					d.Transparency = 1
				end
			end
			return true
		end, 8)

		local function moveTip(to, dur, ease)
			local start = tip or base or (spot + UP * h)
			S.anim(dur, function(a)
				tip = start:Lerp(to, ease and ease(a) or a)
			end)
		end

		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				tgt = S.ground(e and G.pos(e) or (spot + dir * 16))
				S.say(truck, "SCALA SU!", STEEL, 0.8)
				moveTip(tgt + UP * 11, 0.7, S.ease.out)
				S.warn(tgt, 7, 0.9, WATER)
			end },
			{ 1.9, function()
				raining = true
			end },
			{ 1.95, function()
				if tgt and u.alive then
					S.hit(u, tgt, 7, 4 * k, { knock = 45, fx = item.fx, bag = rec })
					S.fx("geyser", { pos = tgt, r = 4, c = WATER })
				end
			end },
			{ 2.65, function()
				if tgt and u.alive then
					S.hit(u, tgt, 7, 4 * k, { knock = 45, fx = item.fx, bag = rec })
				end
			end },
			{ 3.2, function()
				raining = false
				if not (tgt and base and u.alive) then
					return
				end
				moveTip(tgt + UP * 20, 0.5, S.ease.out)
				S.say(truck, "ATTENZIONE!", RED, 0.8)
				local g0 = S.ground(base)
				for i = 1, 3 do
					S.warn(g0:Lerp(tgt, i / 3), 3, 0.9, RED)
				end
			end },
			{ 3.95, function()
				if tgt then
					moveTip(tgt + UP * 0.4, 0.15)
				end
			end },
			{ 4.1, function()
				if not (tgt and base and u.alive and S.alive(rec)) then
					return
				end
				S.line(u, S.ground(base), tgt, 3, 14 * k, { knock = 40, stun = 0.6, fx = item.fx, bag = rec })
				S.show("label", tgt + UP * 3, { tx = "SBADABAM!", c = RED })
				S.fx("quake", { pos = tgt, r = 6 })
				S.shake(tgt, 3)
			end },
			{ 4.7, function()
				if tgt and base then
					moveTip(base + dir * 2, 0.5)
				end
			end },
			{ 5.3, function()
				if not truck.Parent then
					return
				end
				tip = nil
				S.remove(ladder)
				local p0 = cur
				S.anim(0.8, function(a)
					if truck.Parent then
						S.place(truck, S.face(p0 - dir * 20 * a * a, dir))
					end
				end, function()
					if truck.Parent then
						S.fade(truck, 0.4)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot, dir or S.dir(S.owner(rec)))
		end,
		onEnd = function(rec)
			for _, m in ipairs(rec.props or {}) do
				S.remove(m, 0.5)
			end
		end,
	}
end
