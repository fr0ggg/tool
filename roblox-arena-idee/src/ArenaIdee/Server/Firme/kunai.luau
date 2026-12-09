-- KUNAI (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni terzo, "TRE KUNAI!": tre
-- coltelli legati a una corda si piantano a triangolo attorno al nemico (il cerchio rosso e' l'avviso)
-- e la corda si stringe come un lazo ("LAZO!"): chi c'e' dentro resta impigliato. Poi tiri la corda,
-- sparisci in uno sbuffo di fumo e ricompari accanto a lui: un ultimo cerchio e ZAN! il fendente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 190)
	local ROPE = Color3.fromRGB(190, 150, 90)
	local SMOKE = Color3.fromRGB(90, 90, 100)

	local function lasso(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 50, 50))
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		local center = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), center)
		local r0 = 4.5
		S.say(u.model, "TRE KUNAI!", c, 0.7)
		S.warn(center, r0, 1.0, c)
		-- i tre kunai volano e si piantano a triangolo
		local knives, corners = {}, {}
		local from = u.root.Position + UP * 0.8 + dir * 1.5
		for i = 1, 3 do
			local ang = math.atan2(dir.Z, dir.X) + math.pi + (i - 1) * (math.pi * 2 / 3)
			corners[i] = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r0
			local kn = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = item.colors[1] or STEEL, mat = "Metal", life = 3 })
			knives[i] = kn
			S.fly(kn, from, corners[i] + UP * 0.6, 0.3, 2, nil, 2)
		end
		local ropes = {}
		local function drawRopes(r)
			for i = 1, 3 do
				local a = center + (corners[i] - center) * (r / r0) + UP * 0.8
				local nb = corners[i % 3 + 1]
				local b = center + (nb - center) * (r / r0) + UP * 0.8
				if ropes[i] and ropes[i].Parent then
					ropes[i].Size = Vector3.new(0.18, 0.18, (b - a).Magnitude)
					ropes[i].CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
				end
			end
		end
		S.seq({
			{ 0.32, function()
				for i = 1, 3 do
					ropes[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = ROPE, life = 2.4 })
				end
				drawRopes(r0)
				-- la corda si stringe
				S.anim(0.65, function(a)
					drawRopes(r0 - (r0 - 1.3) * S.ease.inOut(a))
				end)
			end },
			{ 1.0, function()
				if not (u.alive and u.root) then
					return
				end
				S.show("label", center + UP * 4, { tx = "LAZO!", c = ROPE })
				local _, list = S.hit(u, center, r0, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "glue", 0.9, 1, u)
				end
			end },
			-- tiri la corda: sbuffo di fumo e ricompari accanto a lui
			{ 1.25, function()
				if not (u.alive and u.root) then
					return
				end
				local p0 = G.pos(u)
				S.fx("poof", { pos = p0, r = 3, c = SMOKE })
				S.show("smoke", p0, { c = SMOKE, n = 4 })
				local dest = center - dir * 3 + UP * 3
				S.fx("blink", { c = c, from = p0, to = dest })
				u.root.CFrame = CFrame.lookAt(dest, dest + dir)
				S.fx("poof", { pos = dest, r = 3, c = SMOKE })
				S.say(u.model, "TIRA!", c, 0.6)
				S.warn(center, 3.2, 0.55, c)
			end },
			{ 1.8, function()
				for i = 1, 3 do
					S.remove(ropes[i])
					if knives[i].Parent then
						S.fade(knives[i], 0.4)
					end
				end
				if not (u.alive and u.root) then
					return
				end
				S.fx("swing", { model = u.model, c = c, arc = 200, reach = 4, n = 1 })
				S.hit(u, center, 3.2, 9 * k, { knock = 40, fx = item.fx, bag = w })
				S.show("label", center + UP * 4.5, { tx = "ZAN!", c = c })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return lasso(ps, item, w)
		end,
	}
end
