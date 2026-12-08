-- LANCIAFIAMME (stella B, arma): al primo colpo e poi un colpo si' e uno no, la vampata guidata. La
-- fiammella pilota si accende ("FSSST..."), a terra si vede il ventaglio arancione (0,6 s, l'avviso), poi
-- parte un getto di fuoco a ventaglio che segue la tua mira mentre lo muovi. Chi viene preso schizza via col
-- sedere in fiamme ("AHIAHI!") e per un paio di secondi incendia gli altri nemici che tocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local YELLOW = Color3.fromRGB(255, 220, 80)
	local BLUE = Color3.fromRGB(90, 160, 255)
	local CRIES = { "AHIAHI!", "SCOTTA!", "ACQUA!", "AHIA!" }

	local function muzzleOf(u)
		local m = G.muzzle and G.muzzle(u)
		local chest = u.root.Position + UP * 1.5
		if typeof(m) ~= "Vector3" or (m - chest).Magnitude > 8 then
			return chest + u.root.CFrame.LookVector * 1.5
		end
		return m
	end

	local function blaze(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local range = math.clamp((item.p and item.p.range) or 22, 14, 30)
		local torches = {} -- unita' -> scadenza: chi brucia e incendia gli altri
		local hitOnce = {}
		-- fiammella pilota
		local pilot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLUE, neon = true, life = 2.8 })
		S.say(u.model, "FSSST...", BLUE, 0.6)
		local d0 = S.dir(u, ps.aim)
		S.warn(S.ground(u.root.Position + d0 * (range * 0.5)), range * 0.35, 0.6, c)
		S.fx("cone", { from = u.root.Position, dir = d0, range = range, c = YELLOW })

		local nextPuff, nextHit, nextSpread = 0, 0, 0
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 2.6 then
				S.remove(pilot)
				return false
			end
			local m = muzzleOf(u)
			if pilot.Parent then
				local s = 0.4 + math.random() * 0.3
				pilot.Size = Vector3.new(s, s, s)
				pilot.CFrame = CFrame.new(m)
			end
			-- dopo l'avviso: il getto segue la mira
			if t >= 0.6 and t <= 2.2 then
				local dir = S.dir(u, ps.aim)
				if t >= nextPuff then
					nextPuff = t + 0.06
					-- palle di fuoco che volano lungo il getto e si allargano
					local spread = (math.random() - 0.5) * 0.7
					local dd = CFrame.Angles(0, spread, 0):VectorToWorldSpace(dir)
					local ball = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (math.random() < 0.5) and FIRE or YELLOW, neon = true, transp = 0.15, life = 0.6 })
					local from = m
					local to = m + dd * range * (0.7 + math.random() * 0.3) - UP * 1
					S.anim(0.45, function(a)
						if ball.Parent then
							local s = 0.8 + a * 3.2
							ball.Size = Vector3.new(s, s, s)
							ball.CFrame = CFrame.new(from:Lerp(to, a) + UP * (a * a * 1.5))
							ball.Transparency = 0.15 + a * 0.8
						end
					end, function()
						S.remove(ball)
					end)
				end
				if t >= nextHit then
					nextHit = t + 0.25
					local base = u.root.Position
					local list = G.targets(u.team, base, range)
					local cosA = math.cos(math.rad(30))
					for i = 1, #list do
						local o = list[i].u
						local fd = G.flatDir(base, G.pos(o))
						if fd:Dot(dir) >= cosA or list[i].d < 2 then
							S.hitOne(u, o, (hitOnce[o] and 2 or 6) * k, { knock = 8, burn = 2.5, fx = item.fx, bag = w })
							if not hitOnce[o] then
								hitOnce[o] = true
								torches[o] = G.now() + 2.5
								S.say(o.model or G.pos(o), CRIES[math.random(1, #CRIES)], YELLOW, 1)
								S.fx("aura", { model = o.model, c = FIRE, r = 2, time = 2.5 })
								-- schizza via correndo
								G.knock(o, (fd + Vector3.new(-fd.Z, 0, fd.X) * (math.random() - 0.5)) * 40 + UP * 10)
							end
						end
					end
				end
			end
			-- chi brucia incendia gli altri che tocca (una volta ciascuno)
			if t >= nextSpread then
				nextSpread = t + 0.2
				local now = G.now()
				for o, untilT in pairs(torches) do
					if not o.alive or now > untilT then
						torches[o] = nil
					else
						local p = G.pos(o)
						S.fx("poof", { pos = p, r = 1.2, c = FIRE })
						for _, e in ipairs(G.targets(u.team, p, 3.5)) do
							if e.u ~= o and not hitOnce[e.u] then
								hitOnce[e.u] = true
								torches[e.u] = now + 2
								S.hitOne(u, e.u, 4 * k, { knock = 15, burn = 2, fx = item.fx, bag = w })
								S.say(e.u.model or G.pos(e.u), "NOOO, ANCHE IO!", YELLOW, 1)
							end
						end
					end
				end
			end
			return true
		end, 3)
		S.seq({
			{ 0.6, function()
				if u.alive and u.model then
					S.say(u.model, "FWOOOOSH!", FIRE, 0.9)
				end
			end },
		})
		item.ready = G.now() + math.max(item.cd or 6, 3)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return blaze(ps, item, w)
		end,
	}
end
