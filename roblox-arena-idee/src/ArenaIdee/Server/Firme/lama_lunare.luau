-- LAMA LUNARE (stella M, throw): la falce di luna che torna come un boomerang resta. Al primo lancio e poi
-- ogni tre la luna atterra in piedi accanto al nemico e le spuntano due manici: e' diventata una MEZZALUNA
-- da cucina! "TRITA... TRITA...": per terra si accende la striscia del tagliere (l'avviso) e la luna dondola
-- avanti e indietro tritando chi ci sta sopra, "TRIC! TRAC!", con prezzemolo e stelline che volano. Alla fine
-- si alza e cala di colpo: "TRITATO!". Poi torna da te girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 225, 240)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local PARSLEY = Color3.fromRGB(80, 170, 70)
	local WORDS = { "TRIC!", "TRAC!", "TRIC!" }

	local function chop(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SILVER)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local ax = Vector3.new(-d.Z, 0, d.X) -- la mezzaluna dondola di traverso
		local Rr = 3 * math.clamp(item.size or 1, 0.8, 1.3)
		local arc, hand = {}, {}
		for i = 1, 7 do
			arc[i] = S.part({ size = Vector3.new(0.3, 1.1, 1.25), color = c, mat = "Metal", life = 3.3 })
		end
		for i = 1, 2 do
			hand[i] = S.part({ size = Vector3.new(0.55, 0.55, 1.5), color = item.colors[2] or WOOD, mat = "Wood", transp = 1, life = 3.3 })
		end
		local st = { C = u.root.Position + UP, th = 0, done = false }
		local function radial(a)
			return ax * math.sin(a) - UP * math.cos(a)
		end
		S.loop(function()
			if st.done or not arc[1].Parent then
				return false
			end
			for i = 1, 7 do
				local a = -1.25 + 2.5 * (i - 1) / 6 + st.th
				local r = radial(a)
				local p = st.C + r * Rr
				arc[i].CFrame = CFrame.lookAt(p, p + ax * math.cos(a) + UP * math.sin(a), r)
			end
			for j = 1, 2 do
				local sg = j == 1 and -1 or 1
				local a = 1.25 * sg + st.th
				local r = radial(a)
				local tan = (ax * math.cos(a) + UP * math.sin(a)) * sg
				local p = st.C + r * Rr + tan * 0.9
				hand[j].CFrame = CFrame.lookAt(p, p + tan, r)
			end
			return true
		end, 3.3)
		-- volo fino al tagliere, girando
		local from, to = st.C, P + UP * Rr
		S.say(u.model, "MEZZALUNA!", c, 0.6)
		S.anim(0.4, function(a)
			st.C = from:Lerp(to, a) + UP * (3 * math.sin(a * math.pi))
			st.th = a * 9
		end, function()
			st.th = 0
			for j = 1, 2 do
				hand[j].Transparency = 0
			end
			S.show("label", P + UP * 6, { tx = "TOC!", c = c, size = 0.7 })
			S.say(arc[4], "TRITA... TRITA...", c, 1.2)
			S.warn(P, 3.5, 0.75, c)
			for i = -2, 2 do
				S.part({ size = Vector3.new(1.1, 0.1, 2.4), cf = S.face(P + ax * (i * 1.2) + UP * 0.06, d), color = c, neon = true, transp = 0.4, life = 1.9 })
			end
		end)
		local function rock(i)
			if not (u.alive and arc[1].Parent) then
				return
			end
			local s0 = (i % 2 == 1) and -0.65 or 0.65
			S.anim(0.3, function(a)
				st.th = s0 - 2 * s0 * S.ease.inOut(a)
				st.C = P + UP * Rr + ax * (Rr * st.th)
			end)
			S.line(u, P - ax * 3, P + ax * 3, 2.2, 5 * k, { knock = 4, fx = item.fx, bag = w })
			S.show("label", P + UP * 5, { tx = WORDS[i], c = c, size = 0.8 + i * 0.1 })
			S.show("glyphs", P + UP * 1.5, { tx = "*", c = PARSLEY, n = 5 })
		end
		S.seq({
			{ 1.15, function() rock(1) end },
			{ 1.5, function() rock(2) end },
			{ 1.85, function() rock(3) end },
			{ 1.75, function()
				if u.alive then
					S.warn(P, 3.5, 0.55, c)
				end
			end },
			-- su... e giu' di colpo
			{ 2.0, function()
				local c0 = st.C
				S.anim(0.3, function(a)
					st.C = c0:Lerp(P + UP * (Rr + 3), S.ease.out(a))
					st.th = 0
				end)
			end },
			{ 2.32, function()
				if not (u.alive and arc[1].Parent) then
					return
				end
				st.C = P + UP * Rr
				S.show("label", P + UP * 7, { tx = "TRITATO!", c = c, size = 1.2 })
				S.show("confetti", P + UP, { c = PARSLEY, c2 = c, n = 12 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.5, 8 * k, { knock = 18, up = 12, fx = item.fx, bag = w })
			end },
			-- torna da te
			{ 2.55, function()
				local c0 = st.C
				S.anim(0.4, function(a)
					if u.alive and u.root then
						st.C = c0:Lerp(u.root.Position + UP, a)
						st.th = a * 9
					end
				end, function()
					st.done = true
					for i = 1, 7 do
						S.remove(arc[i])
					end
					S.remove(hand[1])
					S.remove(hand[2])
					S.fx("poof", { c = c, pos = G.pos(u), r = 1.5 })
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			chop(ps, item, w)
		end,
	}
end
