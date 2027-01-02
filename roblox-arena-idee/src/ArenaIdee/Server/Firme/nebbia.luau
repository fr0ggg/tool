-- NEBBIA (stella F, potere): sparisci nella nebbia come sempre, ma il nebbione non resta con te: rotola
-- via in sbuffi grigi e avvolge il nemico in una palla di foschia ("CHE NEBBIONE!"), che lo fa girare a
-- vuoto. Poi la nebbia si raffredda, diventa azzurrina, sale sopra la sua testa e si condensa in una
-- nuvoletta: "PLIC PLOC!", giu' una scarica di goccioline gelate che bagnano e rallentano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(205, 210, 215)
	local DROP = Color3.fromRGB(150, 205, 255)

	local function fog(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FOG
		local cd = G.fxColor(item.fx, DROP)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4.5 * sz
		local N = 8
		local puffs = {}
		local home = G.pos(u)
		for i = 1, N do
			local s = (2 + math.random() * 1.5) * sz
			puffs[i] = {
				p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = c1, transp = 0.45, mat = "SmoothPlastic", life = 4 }),
				ph = (i / N) * math.pi * 2,
				h = math.random() * 2,
				pos = home + Vector3.new(math.cos(i), 0, math.sin(i)) * 2,
			}
		end
		S.show("smoke", home, { c = c1, n = 10, dur = 1 })
		S.say(home + UP * 4, "FFFSSS...", c1, 0.7)
		local target, at = nil, nil
		local phase = 0 -- 0 rotola, 1 avvolge, 2 sale e si condensa
		S.loop(function(dt, t)
			if t > 3.6 then
				for i = 1, N do
					S.fade(puffs[i].p, 0.3)
				end
				return false
			end
			local centre = at
			if target and target.alive and phase == 1 then
				centre = G.pos(target)
			end
			for i = 1, N do
				local pf = puffs[i]
				if pf.p.Parent then
					local goal
					if not centre then
						goal = home + Vector3.new(math.cos(pf.ph + t), 0, math.sin(pf.ph + t)) * 3 + UP * pf.h
					elseif phase < 2 then
						local a = pf.ph + t * 3
						goal = centre + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.7 + UP * (pf.h + 0.5)
					else
						local a = pf.ph + t * 5
						goal = centre + UP * 8 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
					end
					pf.pos = pf.pos:Lerp(goal, math.min(1, dt * 6))
					pf.p.CFrame = CFrame.new(pf.pos)
				end
			end
			return true
		end, 4)
		S.seq({
			-- 1) rotola verso il nemico, avviso fermo
			{ 0.2, function()
				target = S.enemy(u, 45)
				at = target and S.ground(G.pos(target)) or S.ground(home + S.dir(u, ps.aim) * 14)
				S.warn(at, R, 0.8, c1)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				phase = 1
				S.say(at + UP * 5, "CHE NEBBIONE!", c1, 0.9)
				local _, list = S.hit(u, at, R, 5 * k, { knock = 5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.4, 1, u)
					S.show("glyphs", list[i].u, { tx = "?", c = c1, n = 4, mode = "orbit", dur = 1.2 })
				end
			end },
			-- 2) si raffredda e sale: la nuvoletta (mira bloccata di nuovo, avviso 0,7 s)
			{ 1.8, function()
				if target and target.alive then
					at = S.ground(G.pos(target))
				end
				phase = 2
				for i = 1, N do
					local pf = puffs[i]
					local p = pf.p
					local s0 = p.Size.X
					S.anim(0.6, function(a)
						if p.Parent then
							p.Color = c1:Lerp(cd, a)
							local s = s0 * (1 - 0.35 * a)
							p.Size = Vector3.new(s, s, s)
						end
					end)
				end
				S.warn(at, R, 0.7, cd)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", at + UP * 6, { tx = "PLIC PLOC!", c = cd, size = 1.2 })
				S.show("props", at + UP * 8, { c = cd, n = 12, mode = "ball" })
				S.show("ring", at, { c = cd, r = R + 1, n = 2 })
				local _, list = S.hit(u, at, R, 8 * k, { knock = 10, slow = 1.6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.show("tint", list[i].u, { c = cd, dur = 1 })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			fog(ps, item)
		end,
	}
end
