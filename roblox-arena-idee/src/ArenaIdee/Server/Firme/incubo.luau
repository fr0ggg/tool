-- INCUBO (stella H, aura): la nebbia che fa perdere la strada resta. In piu' dalla nebbia esce un CAVALLO
-- DI FUMO viola con gli occhi gialli: galoppa in tondo attorno al nemico, sempre piu' stretto, lasciando
-- sbuffi scuri (l'anello a terra e' l'avviso). Poi si impenna, nitrisce "HIIIII!" e gli passa attraverso
-- al galoppo: chi viene travolto si sveglia di soprassalto tutto confuso. Il cavallo svanisce in fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(45, 25, 75)
	local VIOLET = Color3.fromRGB(140, 70, 220)
	local EYE = Color3.fromRGB(255, 220, 60)

	local function ride(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or VIOLET)
		local e = S.enemy(u, 45)
		local C = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local Hh = 3.6
		local horse = S.prop("quad", "horse", { DARK, c }, Hh)
		S.remove(horse, 3)
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, neon = true, life = 3 })
		end
		local st = { ang = 0, r = 10, mode = "ring", pos = C, d = Vector3.new(1, 0, 0), rear = 0, lock = false }
		local function put()
			if not horse.Parent then
				return
			end
			local bob = math.abs(math.sin(G.now() * 14)) * 0.6
			local cf = S.face(st.pos + UP * bob, st.d) * CFrame.Angles(st.rear, 0, 0)
			S.place(horse, cf)
			for i = 1, 2 do
				if eyes[i].Parent then
					eyes[i].CFrame = cf * CFrame.new((i == 1) and -0.35 or 0.35, Hh * 0.85, -Hh * 0.55)
				end
			end
		end
		S.say(u.model, "BRUTTI SOGNI...", c, 0.8)
		local puff = 0
		S.loop(function(dt, t)
			if not (u.alive and horse.Parent) or st.mode ~= "ring" then
				return false
			end
			if e and e.alive and not st.lock then
				C = S.ground(G.pos(e))
			end
			st.ang = st.ang + dt * 5
			st.r = math.max(4.5, 10 - 4 * t)
			local p = C + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
			st.d = Vector3.new(-math.sin(st.ang), 0, math.cos(st.ang))
			st.pos = p
			put()
			puff = puff + dt
			if puff > 0.25 then
				puff = 0
				S.show("smoke", p + UP, { c = DARK, n = 2 })
			end
			return true
		end, 2)
		S.seq({
			{ 0.9, function()
				st.lock = true
				S.warn(C, 5, 0.8, c)
			end },
			-- si impenna e nitrisce
			{ 1.4, function()
				if not (u.alive and horse.Parent) then
					return
				end
				st.mode = "rear"
				st.d = G.flatDir(st.pos, C)
				S.say(horse, "HIIIII!", EYE, 0.7)
				S.anim(0.3, function(a)
					st.rear = -math.sin(a * math.pi) * 0.6
					put()
				end)
			end },
			-- carica attraverso il nemico
			{ 1.75, function()
				if not (u.alive and horse.Parent) then
					return
				end
				local from = st.pos
				local to = from + st.d * ((C - from).Magnitude * 2)
				local seen, last = {}, from
				S.anim(0.3, function(a)
					st.pos = from:Lerp(to, a)
					put()
					local hit = S.sweep(u, last + UP, st.pos + UP, 2.2, 9 * k, { knock = 30, up = 6, fx = item.fx, bag = bag }, seen)
					for j = 1, #hit do
						S.status(hit[j], "confuse", 2, 1, u)
						S.show("label", G.pos(hit[j]) + UP * 4, { tx = "AAAH!", c = c, size = 0.9 })
					end
					last = st.pos
				end, function()
					S.fx("poof", { c = DARK, pos = st.pos + UP * 2, r = 4 })
					S.fade(horse, 0.4)
					for i = 1, 2 do
						S.fade(eyes[i], 0.4)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ride(ps, item)
		end,
	}
end
