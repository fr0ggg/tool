-- LOKUM (stella T, aura): il profumo di rose che fa innamorare i nemici resta. In piu' da tre lati arrivano
-- saltellando tre CUBETTI DI LOKUM giganti, morbidi e rosa, e a ogni balzo sbuffano nuvolette di zucchero a
-- velo: "MORBIDI MORBIDI!". Attorno al nemico la nuvola di zucchero profuma di rose (il cerchio avvisa):
-- "CHE PROFUMO...", e lui si incanta tra i cuoricini. Poi i cubetti si allungano in punta di piedi, "SQUISH...",
-- e si stringono su di lui tutti insieme in un abbraccio morbido che lo fa schizzare via: "SQUISH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 140, 175)
	local SUGAR = Color3.fromRGB(255, 252, 248)
	local HEART = Color3.fromRGB(255, 100, 150)
	local NC = 3
	local SZ = 2.4

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local cS = item.colors[2] or SUGAR
		local c = G.fxColor(item.fx, HEART)
		local P = S.ground(G.pos(e))
		local L = 3.1
		local cubes = {}
		for i = 1, NC do
			local an = (i - 1) * math.pi * 2 / NC + 0.5
			local dir = Vector3.new(math.cos(an), 0, math.sin(an))
			cubes[i] = {
				dir = dir,
				r = 10,
				hop = 0,
				p = S.part({ size = Vector3.new(SZ, SZ, SZ), color = cP, life = L }),
				dust = S.part({ size = Vector3.new(SZ + 0.1, 0.2, SZ + 0.1), color = cS, mat = "Sand", life = L }),
			}
		end
		-- sx/sy = schiacciata (larghezza/altezza), spin = piccola rotazione
		local st = { sx = 1, sy = 1 }
		S.loop(function(dt, t)
			if not cubes[1].p.Parent then
				return false
			end
			for i = 1, NC do
				local q = cubes[i]
				local h = SZ * st.sy
				local pos = P + q.dir * q.r + UP * (h / 2 + q.hop)
				local cf = CFrame.lookAt(pos, pos - q.dir)
				q.p.Size = Vector3.new(SZ * st.sx, h, SZ * st.sx)
				q.p.CFrame = cf
				q.dust.Size = Vector3.new(SZ * st.sx + 0.1, 0.2, SZ * st.sx + 0.1)
				q.dust.CFrame = cf * CFrame.new(0, h / 2, 0)
			end
			return u.alive
		end, L)
		S.say(P + UP * 6, "MORBIDI MORBIDI!", cP, 0.7)
		S.warn(P, 3.8, 1.0, c)
		-- tre balzi per arrivare vicino: a ogni atterraggio uno sbuffo di zucchero
		for j = 1, 3 do
			G.after((j - 1) * 0.3, function()
				for i = 1, NC do
					local q = cubes[i]
					local r0 = q.r
					S.anim(0.28, function(a)
						q.r = r0 - 2.1 * a
						q.hop = 2 * math.sin(a * math.pi)
					end, function()
						S.show("smoke", P + q.dir * q.r + UP * 0.4, { c = cS, n = 3, r = 1 })
					end)
				end
			end, "lokum balzi")
		end
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "CHE PROFUMO...", HEART, 0.7)
				S.show("smoke", P + UP * 1.5, { c = cS, c2 = cP, n = 10, r = 3 })
				S.show("glyphs", P + UP * 3, { tx = "<3", c = HEART, n = 5, mode = "rise" })
				local _, list = S.hit(u, P, 3.8, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "charm", 1.1, 1, u)
				end
			end },
			{ 1.35, function()
				S.warn(P, 3.6, 0.7, c)
				S.show("label", P + UP * 6, { tx = "SQUISH...", c = cP, size = 0.9 })
				S.anim(0.6, function(a)
					st.sy = 1 + 0.6 * S.ease.out(a)
					st.sx = 1 - 0.25 * S.ease.out(a)
				end)
			end },
			{ 2.05, function()
				for i = 1, NC do
					local q = cubes[i]
					local r0 = q.r
					S.anim(0.12, function(a)
						q.r = r0 - (r0 - 1.6) * a
					end)
				end
				S.anim(0.25, function(a)
					st.sy = 1.6 - 1.0 * math.sin(a * math.pi) * 0.9 - 0.6 * a
					st.sx = 0.75 + 0.9 * math.sin(a * math.pi) + 0.25 * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SQUISH!", c = cP, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cS, c2 = cP, n = 12 })
				S.hit(u, P, 3.6, 7 * k, { knock = 24, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, NC do
					local q = cubes[i]
					local r0 = q.r
					S.anim(0.35, function(a)
						q.r = r0 + 4 * S.ease.out(a)
						q.hop = 1.5 * math.sin(a * math.pi)
					end)
				end
			end },
			{ 2.75, function()
				for i = 1, NC do
					S.fade(cubes[i].p, 0.3)
					S.fade(cubes[i].dust, 0.3)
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
			G.after(0.15, function()
				go(ps, item)
			end, "lokum")
		end,
	}
end
