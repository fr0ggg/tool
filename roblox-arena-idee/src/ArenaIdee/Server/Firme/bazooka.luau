-- BAZOOKA (stella B, arma): al primo colpo e poi un colpo si' e uno no, il colpo speciale. Metti il
-- bazooka in spalla ("IN SPALLA!") e sul bersaglio compare un mirino a quattro tacche che si stringe
-- (0,7 s, l'avviso). Poi il razzo parte girando a spirale e lasciando sbuffi di fumo; l'esplosione fa
-- volare in alto i nemici e il rinculo spinge indietro te. Gli altri colpi sono normali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 50)
	local SMOKE = Color3.fromRGB(190, 190, 190)
	local FLAME = Color3.fromRGB(255, 170, 60)

	-- bocca dell'arma (se l'arma in mano non e' ancora al suo posto, davanti al petto)
	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function special(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLAME)
		local aim = S.aim(u, ps.aim, 80)
		local first = G.nearestEnemy(u.team, aim, 10)
		local to = first and G.pos(first) or aim
		local g = S.ground(to)
		S.say(u.model, "IN SPALLA!", RED, 0.7)
		-- mirino a 4 tacche che si stringe sul bersaglio
		S.warn(g, 6, 0.7, RED)
		local ticks = {}
		for i = 1, 4 do
			ticks[i] = S.part({ size = Vector3.new(0.3, 0.3, 2), color = RED, neon = true, life = 1 })
		end
		S.anim(0.7, function(a)
			local r = 7 - 4.5 * S.ease.out(a)
			for i = 1, 4 do
				local ang = (i - 1) * math.pi * 0.5 + a * math.pi * 0.5
				local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
				if ticks[i].Parent then
					ticks[i].CFrame = CFrame.lookAt(g + UP * 0.4 + d * r, g + UP * 0.4 + d * (r + 1))
				end
			end
		end, function()
			for i = 1, 4 do
				S.remove(ticks[i])
			end
		end)
		S.seq({
			{ 0.7, function()
				if not (u.alive and u.root) then
					return
				end
				local from = muzzleOf(u)
				local back = -S.dir(u, ps.aim)
				S.fx("muzzle", { pos = from, c = FLAME })
				S.fx("poof", { pos = from + back * 2, r = 3, c = SMOKE })
				S.say(u.model, "FWOOOSH!", FLAME, 0.7)
				-- rinculo
				G.knock(u, back * 35 + UP * 8)
				local rocket = S.part({ size = Vector3.new(0.6, 0.6, 2), color = item.colors[1] or Color3.fromRGB(110, 120, 70), mat = "Metal", life = 3 })
				local fire = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = FLAME, neon = true, life = 3 })
				local d = to - from
				local len = d.Magnitude
				if len < 1 then
					return
				end
				local fwd = d.Unit
				local right = fwd:Cross(UP)
				if right.Magnitude < 0.01 then
					right = Vector3.new(1, 0, 0)
				end
				right = right.Unit
				local upv = right:Cross(fwd).Unit
				local travel = math.clamp(len / 45, 0.35, 1.1)
				local prev = from
				local puff = 0
				S.anim(travel, function(a)
					if not rocket.Parent then
						return
					end
					-- spirale che si stringe arrivando al bersaglio
					local r = 1.6 * (1 - a)
					local ang = a * math.pi * 6
					local p = from + fwd * (len * a) + (right * math.cos(ang) + upv * math.sin(ang)) * r
					if (p - prev).Magnitude > 0.01 then
						rocket.CFrame = CFrame.lookAt(p, p + (p - prev))
						fire.CFrame = CFrame.new(p - (p - prev).Unit * 1.2)
					end
					prev = p
					if a >= puff then
						puff = a + 0.08
						S.fx("poof", { pos = p, r = 1.2, c = SMOKE })
					end
				end, function()
					S.remove(rocket)
					S.remove(fire)
					if not u.alive then
						return
					end
					S.fx("boom", { pos = g, r = 6, c = c })
					S.fx("crater", { pos = g, r = 3 })
					S.show("label", g + UP * 6, { tx = "KABAAM!", c = FLAME })
					S.shake(g, 2)
					S.hit(u, g + UP * 1.5, 6, 18 * k, { knock = 30, up = 70, fx = item.fx, bag = w })
				end)
			end },
		})
		item.ready = G.now() + math.max(item.cd or 3.5, 2)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return special(ps, item, w)
		end,
	}
end
