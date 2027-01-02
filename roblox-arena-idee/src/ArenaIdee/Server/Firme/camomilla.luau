-- CAMOMILLA (stella J, aura): la tisana fa sbadigliare e rallentare chi ti sta attorno, come sempre. In
-- piu' sotto il nemico sboccia un FIORE DI CAMOMILLA gigante, bottone giallo e petali bianchi stesi a terra
-- (l'avviso). "UAAAH..." sbadiglia il fiore, e i petali si chiudono piano attorno al nemico come un
-- bocciolo la sera: "BUONANOTTE!", e lui si addormenta (ZZZ). Poi il fiore si riapre di scatto,
-- "BUONGIORNO!", con uno sbuffo di polline che lo sveglia lanciandolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 245)
	local YELLOW = Color3.fromRGB(255, 205, 50)
	local NIGHT = Color3.fromRGB(110, 120, 220)
	local NP = 10

	local function bloom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cP = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, NIGHT)
		local P = S.ground(G.pos(e))
		local r0 = 1.5 * sz
		local L = 3.6 * sz
		local st = { close = 0, grow = 0.1 }
		local center = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2 * r0, 2 * r0), color = YELLOW, mat = "Sand", life = 3.6 })
		local petals = {}
		for i = 1, NP do
			petals[i] = S.part({ size = Vector3.new(1.1 * sz, 0.15, L), color = cP, life = 3.6 })
		end
		S.loop(function(dt, t)
			if not center.Parent then
				return false
			end
			local g = st.grow
			local base = CFrame.new(P + UP * 0.3)
			center.Size = Vector3.new(0.6, 2 * r0 * g, 2 * r0 * g)
			center.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, NP do
				local ang = i * math.pi * 2 / NP + math.sin(t * 2) * 0.03
				petals[i].Size = Vector3.new(1.1 * sz, 0.15, L * g)
				petals[i].CFrame = base * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -r0 * g) * CFrame.Angles(st.close * 1.4, 0, 0) * CFrame.new(0, 0, -L * g / 2)
			end
			return true
		end, 3.6)
		S.anim(0.4, function(a)
			st.grow = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, r0 + L, 1.1, c)
		S.say(P + UP * 4, "UAAAH...", YELLOW, 0.9)
		S.seq({
			{ 0.35, function()
				S.anim(0.75, function(a)
					st.close = S.ease.inOut(a)
				end)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BUONANOTTE!", c = NIGHT, size = 1.1 })
				local _, list = S.hit(u, P, r0 + 2, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1.4, 1, u)
					S.show("glyphs", list[i].u, { tx = "ZZZ", c = NIGHT, n = 6 })
				end
				S.show("spot", P, { c = NIGHT, r = 3 })
			end },
			{ 1.7, function()
				S.warn(P, r0 + L, 0.6, YELLOW)
				S.anim(0.6, function(a)
					st.close = 1 - 0.08 * math.sin(a * 30) * a
				end)
			end },
			{ 2.3, function()
				S.anim(0.2, function(a)
					st.close = 1 - S.ease.back(a) * 1.05
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BUONGIORNO!", c = YELLOW, size = 1.3 })
				S.fx("poof", { c = YELLOW, pos = P + UP, r = 4 })
				S.show("sparkle", P + UP * 2, { c = YELLOW, n = 10 })
				S.hit(u, P, r0 + L, 5 * k, { knock = 26, up = 14, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				if center.Parent then
					S.fade(center, 0.5)
					for i = 1, NP do
						S.fade(petals[i], 0.5)
					end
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
			G.after(0.2, function()
				bloom(ps, item)
			end, "camomilla")
		end,
	}
end
