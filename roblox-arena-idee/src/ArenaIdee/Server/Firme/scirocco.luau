-- SCIROCCO (stella K, aura): il vento caldo dal deserto che cuoce i nemici e ti fa correre resta. In piu'
-- accanto al nemico l'aria tremola e spunta un'OASI: una pozza blu fresca e una palma che ondeggia,
-- "ACQUA FRESCA!", e il vento lo spinge piano verso di lei. Ma e' un MIRAGGIO: l'oasi sfarfalla e sparisce,
-- e al suo posto resta solo sabbia rovente (il cerchio e' l'avviso): "SCOTTA!", lui salta su per il
-- caldo, e la sabbia sbuffa una seconda volta con un "AHI AHI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 170, 255)
	local TRUNK = Color3.fromRGB(150, 105, 60)
	local LEAF = Color3.fromRGB(70, 180, 80)
	local HOT = Color3.fromRGB(255, 120, 40)

	local function mirage(ps, item)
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
		local cS = item.colors[1] or Color3.fromRGB(235, 200, 130)
		local cH = G.fxColor(item.fx, item.colors[2] or HOT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = S.ground(P + side * 3)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = WATER, neon = true, transp = 0.35, life = 3.4 })
		local trunk = S.part({ size = Vector3.new(0.7, 6, 0.7), color = TRUNK, mat = "Wood", life = 3.4 })
		local leaves = {}
		for i = 1, 4 do
			leaves[i] = S.part({ size = Vector3.new(0.2, 0.25, 3.6), color = LEAF, life = 3.4 })
		end
		local palmAt = O + side * 2.5
		-- g = grandezza, wob = tremolio del miraggio, hot = quanto la pozza e' diventata sabbia rovente
		local st = { g = 0, wob = 1, ghost = 0.35, hot = 0 }
		S.loop(function(dt, t)
			if not pool.Parent then
				return false
			end
			local jit = side * math.sin(t * 23) * 0.25 * st.wob
			local r = 0.5 + 9 * st.g
			pool.Size = Vector3.new(0.15, r, r)
			pool.CFrame = CFrame.new(O + UP * 0.08 + jit) * CFrame.Angles(0, 0, math.pi / 2)
			pool.Color = WATER:Lerp(cH, st.hot)
			pool.Transparency = st.ghost + 0.15 * math.sin(t * 17) * st.wob
			local sway = math.sin(t * 3) * 0.12
			local top = palmAt + jit + Vector3.new(0, 6 * st.g, 0)
			trunk.CFrame = CFrame.new(palmAt + jit + UP * (3 * st.g)) * CFrame.Angles(sway, 0, sway * 0.5)
			trunk.Size = Vector3.new(0.7, math.max(0.2, 6 * st.g), 0.7)
			for i = 1, 4 do
				local lf = leaves[i]
				if lf.Parent then
					local ang = i * math.pi / 2 + 0.4
					lf.CFrame = CFrame.new(top) * CFrame.Angles(0, ang, 0) * CFrame.Angles(-0.45 + sway, 0, 0) * CFrame.new(0, 0, -1.6 * st.g)
					lf.Transparency = 0.6 - 0.4 * st.ghost + 0.2 * math.sin(t * 19 + i)
				end
			end
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.g = S.ease.back(a)
		end)
		S.say(u.model, "CHE CALDO...", cS, 0.7)
		S.say(trunk, "ACQUA FRESCA!", WATER, 1)
		S.show("sparkle", O + UP, { c = WATER, n = 6 })
		S.warn(O, 5, 1.4, cH)
		-- il vento caldo spinge piano verso l'oasi
		for i = 1, 2 do
			S.seq({ { 0.3 + i * 0.3, function()
				if not u.alive then
					return
				end
				local list = S.targets(u.team, O, 12)
				for j = 1, #list do
					local t = list[j].u
					local pull = G.flatDir(G.pos(t), O)
					G.knock(t, pull * 14)
				end
				S.fx("cone", { c = cS, dir = side, from = P - side * 4 + UP, range = 6 })
			end } })
		end
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", O + UP * 7, { tx = "MIRAGGIO!", c = cH, size = 1.2 })
				S.show("glitch", O + UP * 2, { c = WATER, c2 = cH, r = 3 })
				S.anim(0.2, function(a)
					st.hot = a
					st.ghost = 0.35 - 0.25 * a
				end)
				for i = 1, 4 do
					S.fade(leaves[i], 0.2)
				end
				S.fade(trunk, 0.2)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				st.wob = 0.3
				S.say(O + UP * 3, "SCOTTA!", cH, 0.7)
				S.show("smoke", O, { c = cS, n = 8, r = 4 })
				S.hit(u, O, 5.5, 7 * k, { knock = 0, up = 22, burn = 2, fx = item.fx, bag = bag })
				S.warn(O, 5.5, 0.7, cH)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", O + UP * 6, { tx = "AHI AHI!", c = cH, size = 1 })
				S.fx("geyser", { c = cS, pos = O, r = 4 })
				S.hit(u, O, 5.5, 4 * k, { knock = 18, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.fade(pool, 0.5)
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
				mirage(ps, item)
			end, "scirocco")
		end,
	}
end
