-- SMOG (stella K, aura): la nube grigia che fa tossire resta. In piu' arriva una NUVOLETTA grigia col
-- broncio e le sopracciglia aggrottate: si piazza sopra il nemico brontolando "UFFA... UFFA!", e a ogni
-- sbuffo diventa piu' grossa e piu' scura (l'ombra per terra e' l'avviso). Alla fine gli si siede sopra
-- di peso, "PUFF!"; poi si sfoga, torna bianca e sorride: "SCUSA, ERO DI MALUMORE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 155)
	local DARK = Color3.fromRGB(80, 80, 88)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local INK = Color3.fromRGB(30, 30, 35)

	local function grump(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREY
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cD)
		local e = S.enemy(u, 50)
		local L = 3.6
		local OFF = { Vector3.new(0, 0, 0), Vector3.new(1.4, -0.3, 0.3), Vector3.new(-1.4, -0.3, -0.2), Vector3.new(0.3, 0.6, -0.9) }
		local SIZE = { 2.8, 2, 2, 1.8 }
		local puffs = {}
		for i = 1, 4 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(SIZE[i], SIZE[i], SIZE[i]), color = cG, mat = "SmoothPlastic", life = L })
		end
		local face = {}
		for i = 1, 4 do
			-- 1-2 occhietti, 3-4 sopracciglia
			face[i] = S.part({ size = (i <= 2) and Vector3.new(0.3, 0.45, 0.1) or Vector3.new(0.6, 0.12, 0.1), color = INK, life = L })
		end
		-- st.at = sopra chi segue, st.g = grandezza, st.dk = quanto e' scura (0..1), st.mood = broncio (1) o sorriso (0)
		local st = { at = G.pos(u) + UP * 6, g = 0.8, dk = 0, mood = 1, h = 6, lock = false, squash = 1 }
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			if not st.lock and e and e.alive then
				P = S.ground(G.pos(e))
			end
			local goal = P + UP * st.h
			st.at = st.at:Lerp(goal, math.min(1, 6 * (dt or 0.03)))
			local col = cG:Lerp(cD, st.dk):Lerp(WHITE, 1 - st.mood)
			local base = CFrame.new(st.at + UP * math.sin(t * 4) * 0.2)
			for i = 1, 4 do
				local o = OFF[i] * st.g
				puffs[i].CFrame = base * CFrame.new(o.X, o.Y * st.squash, o.Z)
				puffs[i].Size = Vector3.new(SIZE[i], SIZE[i] * st.squash, SIZE[i]) * st.g
				puffs[i].Color = col
			end
			local fz = -1.35 * st.g
			face[1].CFrame = base * CFrame.new(0.5 * st.g, 0.1, fz)
			face[2].CFrame = base * CFrame.new(-0.5 * st.g, 0.1, fz)
			face[3].CFrame = base * CFrame.new(0.5 * st.g, 0.55 * st.g, fz) * CFrame.Angles(0, 0, 0.5 * st.mood)
			face[4].CFrame = base * CFrame.new(-0.5 * st.g, 0.55 * st.g, fz) * CFrame.Angles(0, 0, -0.5 * st.mood)
			return true
		end, L)
		local function huff(n, t0)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.say(puffs[1], (n < 2) and "UFFA..." or "UFFA!", cD, 0.5)
				S.show("smoke", st.at, { c = cD, n = 4 })
				S.anim(0.2, function(a)
					st.g = 0.8 + 0.25 * (n - 1) + 0.25 * S.ease.back(a)
					st.dk = math.min(1, (n - 1 + a) / 2)
				end)
			end, "smog uffa")
		end
		huff(1, 0.5)
		huff(2, 1)
		huff(3, 1.4)
		S.seq({
			{ 0.4, function()
				st.W = P
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1, function()
				if u.alive then
					S.hit(u, st.W or P, 3.5, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.4, function()
				st.lock = true
				S.warn(P, 4, 0.75, c)
			end },
			{ 2, function()
				S.anim(0.15, function(a)
					st.h = 6 - 4.5 * a * a
					st.squash = 1 - 0.45 * a
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PUFF!", c = cG, size = 1.4 })
				S.show("smoke", P + UP, { c = cG, n = 8 })
				S.hit(u, P, 4, 8 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.anim(0.5, function(a)
					st.h = 1.5 + 5 * a
					st.squash = 0.55 + 0.45 * a
					st.mood = 1 - a
					st.dk = 1 - a
					st.g = 1.5 - 0.6 * a
				end)
				S.say(puffs[1], "SCUSA, ERO DI MALUMORE.", WHITE, 1)
			end },
			{ 3.1, function()
				st.h = 9
				for i = 1, 4 do
					S.fade(puffs[i], 0.4)
					S.fade(face[i], 0.4)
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
			grump(ps, item)
		end,
	}
end
