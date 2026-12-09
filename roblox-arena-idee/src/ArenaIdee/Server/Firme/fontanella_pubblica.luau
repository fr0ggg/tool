-- FONTANELLA PUBBLICA (stella M, buff): il sorso fresco che ti rimette in sesto resta. In piu' accanto a te
-- spunta la fontanella di ghisa che gocciola, e tu fai IL TRUCCO DEL DITO: tappi la cannella e l'acqua esce
-- dal forellino in cima con un arco lunghissimo! Lo zampillo cerca il nemico: "SPRUZZ!" e poi "SPLASH!",
-- ognuno sul suo cerchio. Sotto i suoi piedi resta una pozzanghera... "SCIVOLONE!", e gambe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(40, 80, 55)
	local WATER = Color3.fromRGB(120, 200, 255)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local NB = 10

	local function fountain(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or IRON
		local cS = item.colors[2] or Color3.fromRGB(200, 200, 205)
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 45)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = O + side * 2.6
		local L = 3.4
		local col = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1.3, 1.3), color = cI, mat = "Metal", life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cI, mat = "Metal", life = L })
		local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.35, 0.35), color = cS, mat = "Metal", life = L })
		local drip = S.part({ size = Vector3.new(0.15, 2, 0.15), color = WATER, neon = true, transp = 0.3, life = L })
		local finger = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.9), color = SKIN, transp = 1, life = L })
		local drops = {}
		for i = 1, NB do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WATER, neon = true, transp = 1, life = L })
		end
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.2, 0.2), color = WATER, mat = "Glass", transp = 0.35, life = L })
		local st = { rise = 0, reach = 0, E = P, arc = 6, plug = false }
		S.loop(function(dt, t)
			if not col.Parent then
				return false
			end
			local base = F - UP * (3.6 * (1 - st.rise))
			col.CFrame = CFrame.new(base + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2)
			cap.CFrame = CFrame.new(base + UP * 3.3)
			local sp = base + UP * 2.3 + d * 0.9
			spout.CFrame = CFrame.lookAt(sp, sp + d) * CFrame.Angles(0, math.pi / 2, 0)
			drip.Transparency = st.plug and 1 or 0.3
			drip.CFrame = CFrame.new(sp + d * 0.5 - UP * 1.1)
			finger.Transparency = st.plug and 0 or 1
			finger.CFrame = CFrame.lookAt(sp + d * 0.7, sp + d * 2)
			local H = base + UP * 4
			for i = 1, NB do
				local f = i / NB
				local vis = st.plug and f <= st.reach
				local p = H:Lerp(st.E, f * st.reach) + UP * (st.arc * 4 * f * (1 - f) * st.reach) + UP * math.sin(t * 20 + i) * 0.1
				drops[i].CFrame = CFrame.new(p)
				drops[i].Transparency = vis and 0.15 or 1
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(F + UP * 5, "GLU GLU...", c, 0.6)
		local function jet(at, word, dmg)
			G.after(at - 0.65, function()
				if e and e.alive then
					P = S.ground(G.pos(e))
				end
				local goal = P
				S.warn(goal, 3.2, 0.65, c)
				local E0 = st.E
				local r0 = st.reach
				S.anim(0.6, function(a)
					st.E = E0:Lerp(goal, a)
					st.reach = r0 + (1 - r0) * a
				end)
				G.after(0.65, function()
					if not u.alive then
						return
					end
					S.show("label", goal + UP * 5, { tx = word, c = c, size = 1 })
					S.show("props", goal + UP, { mode = "ball", c = WATER, n = 6, size = 0.4 })
					S.hit(u, goal, 3.2, dmg * k, { knock = 8, fx = item.fx, bag = bag })
				end, "fontanella spruzzo")
			end, "fontanella getto")
		end
		S.seq({
			{ 0.45, function()
				st.plug = true
				S.say(F + UP * 5, "IL TRUCCO DEL DITO!", cS, 0.8)
			end },
			{ 1.95, function()
				st.arc = 3
				S.warn(P, 4, 0.65, c)
				S.anim(0.4, function(a)
					puddle.Size = Vector3.new(0.1, 7 * a, 7 * a)
					puddle.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
				end)
			end },
			{ 2.6, function()
				st.plug = false
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIVOLONE!", c = c, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "★", c = Color3.fromRGB(255, 230, 90), n = 4, mode = "spin" })
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 4, up = 10, stun = 0.5, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "slow", 1.5, 1, u)
				end
			end },
			{ 2.9, function()
				S.fade(puddle, 0.4)
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
		jet(1.25, "SPRUZZ!", 4)
		jet(1.9, "SPLASH!", 4)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				fountain(ps, item)
			end, "fontanella pubblica")
		end,
	}
end
