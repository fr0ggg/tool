-- CARTE DA GIOCO (stella G, sparo): i ventagli di carte normali restano. Al primo colpo e poi ogni sesto
-- le carte volano una dopo l'altra sopra il nemico e gli costruiscono attorno un CASTELLO DI CARTE a due
-- piani, che traballa ("NON RESPIRARE..."; cerchio d'avviso). Poi crolla di colpo: "CROLLO!", e il nemico
-- resta stordito. Le carte si alzano in un mulinello che taglia ("FRRRT!") e tornano nel mazzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local RED = Color3.fromRGB(210, 40, 50)

	-- le 7 carte del castello: { x, y, inclinazione, piatta }
	local LAYOUT = {
		{ -1.55, 1.35, 0.35 }, { -0.65, 1.35, -0.35 }, { 0.65, 1.35, 0.35 }, { 1.55, 1.35, -0.35 },
		{ 0, 2.8, 0, true }, { -0.45, 4.2, 0.35 }, { 0.45, 4.2, -0.35 },
	}

	local function castle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = G.fxColor(item.fx, item.colors[2] or RED)
		local foe = S.enemy(u, 40)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
		local fwd = G.flatDir(G.pos(u), P)
		if fwd.Magnitude < 0.5 then
			fwd = S.dir(u, ps.aim)
		end
		local R = 4 * math.clamp(item.size or 1, 0.8, 1.5)
		local base = S.face(P, fwd)
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "UN CASTELLO...", c2, 0.8)
		local cards, homes = {}, {}
		for i = 1, #LAYOUT do
			local L = LAYOUT[i]
			local size = L[4] and Vector3.new(3.4, 0.08, 2) or Vector3.new(0.08, 2.8, 2)
			cards[i] = S.part({ size = size, color = (i % 2 == 0) and c2 or c1, life = 3 })
			homes[i] = base * CFrame.new(L[1], L[2], 0) * CFrame.Angles(0, 0, L[3])
			local start = u.root.CFrame * CFrame.new(0, 1.5, -1)
			cards[i].CFrame = start
			G.after(i * 0.06, function()
				S.anim(0.35, function(a)
					if cards[i].Parent then
						cards[i].CFrame = start:Lerp(homes[i], S.ease.out(a)) * CFrame.Angles(0, (1 - a) * 8, 0)
					end
				end)
			end, "carte")
		end
		S.warn(P, R, 1.0, c2)
		S.seq({ { 0.15, function()
			S.say(P + UP * 6, "NON RESPIRARE...", c1, 0.8)
			S.loop(function(dt, t)
				if t > 0.85 then
					return false
				end
				local wob = math.sin(t * 25) * 0.06 * t
				for i = 1, #cards do
					if cards[i].Parent and t > 0.5 then
						cards[i].CFrame = homes[i] * CFrame.Angles(wob, 0, wob)
					end
				end
				return true
			end, 1)
		end } })
		S.seq({
			{ 1.15, function()
				if not (u.alive and u.root) then
					return
				end
				for i = 1, #cards do
					local h = homes[i]
					local out = (h.Position - P) * Vector3.new(1, 0, 1)
					local land = CFrame.new(S.ground(P + out * 1.6 + UP * 0.1)) * CFrame.Angles(0, i, 0)
					S.anim(0.3, function(a)
						if cards[i].Parent then
							cards[i].CFrame = h:Lerp(land, S.ease.bounce(a))
						end
					end)
				end
				S.show("label", P + UP * 5, { tx = "CROLLO!", c = c2 })
				S.fx("poof", { c = c1, pos = P + UP, r = R })
				S.hit(u, P, R, 9 * k, { knock = 18, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 1.6, function()
				S.warn(P, R, 0.6, c2)
				S.say(P + UP * 4, "FRRRT!", c2, 0.6)
			end },
			{ 1.6, function()
				S.anim(1.0, function(a)
					for i = 1, #cards do
						if cards[i].Parent then
							local ang = i / #cards * math.pi * 2 + a * 14
							local rr = R * (0.6 + 0.4 * math.sin(a * math.pi))
							cards[i].CFrame = CFrame.new(P + Vector3.new(math.cos(ang) * rr, 0.8 + a * 3 + (i % 3) * 0.5, math.sin(ang) * rr)) * CFrame.Angles(0, -ang, 0)
						end
					end
				end)
			end },
			{ 2.2, function()
				if u.alive then
					S.hit(u, P, R, 4 * k, { knock = 10, fx = item.fx, bag = w })
				end
			end },
			{ 2.6, function()
				for i = 1, #cards do
					local cd = cards[i]
					if cd.Parent and u.alive and u.root then
						S.fly(cd, cd.Position, u.root.Position + UP * 1.5, 0.3, 2, function()
							S.remove(cd)
						end, 2)
					end
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return castle(ps, item, w)
		end,
	}
end
