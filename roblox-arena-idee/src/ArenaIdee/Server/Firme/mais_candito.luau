-- MAIS CANDITO (stella R, shoot): le raffiche di caramelle a punta che incollano i piedi restano. Al primo
-- colpo e poi ogni sei, tra te e il nemico piovono quattro MAIS CANDITI giganti che si piantano dritti per
-- terra come i paletti di una gara di sci: "SLALOM!". Poi parte un mais candito ancora piu' grande, sdraiato
-- come un razzetto, che fa lo slalom tra i paletti a zig-zag (il cerchio sotto il nemico e' l'avviso) e lo
-- centra appiccicandolo: "TRAGUARDO!". I paletti si piegano tutti verso di lui e scoppiano in briciole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local WHITE = Color3.fromRGB(252, 250, 240)
	local NP = 4

	local function slalom(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.slalomT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or YELLOW, item.colors[2] or ORANGE, item.colors[3] or WHITE }
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = math.max(8, (P - A).Magnitude)
		local L = 2.8
		-- i paletti: tre strati (giallo in basso, bianco in punta)
		local poles, spots = {}, {}
		for i = 1, NP do
			spots[i] = S.ground(A + d * (D * i / (NP + 1)))
			poles[i] = {}
			for j = 1, 3 do
				poles[i][j] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.5 - j * 0.35, 1.5 - j * 0.35), color = cols[j], life = L })
			end
		end
		local dart = {}
		for j = 1, 3 do
			dart[j] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.6 - j * 0.7, 2.6 - j * 0.7), color = cols[j], life = L })
		end
		local st = { drop = 12, lean = 0, dp = A + UP * 1.5, df = d }
		S.loop(function(dt, t)
			if not (dart[1].Parent and u.alive) then
				return false
			end
			for i = 1, NP do
				local base = spots[i] + UP * st.drop
				local cf = CFrame.lookAt(base, base + d) * CFrame.Angles(-st.lean, 0, 0)
				for j = 1, 3 do
					poles[i][j].CFrame = cf * CFrame.new(0, 0.45 + (j - 1) * 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			local f = CFrame.lookAt(st.dp, st.dp + st.df)
			for j = 1, 3 do
				dart[j].CFrame = f * CFrame.new(0, 0, -(j - 1) * 1.3) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.drop = 12 * (1 - a) * (1 - a)
		end, function()
			S.show("label", spots[2] + UP * 4, { tx = "SLALOM!", c = cols[2], size = 1 })
		end)
		S.warn(P, 3.4, 1.4, c)
		S.seq({
			{ 0.55, function()
				local p0 = A + UP * 1.5
				local prev = p0
				S.anim(0.85, function(a)
					local x = a * (D - 1)
					-- zig-zag attorno ai paletti: un lato e poi l'altro
					local off = math.sin(a * math.pi * (NP + 1)) * 1.8
					local p = A + d * x + side * off + UP * 1.5
					local mv = p - prev
					if mv.Magnitude > 0.05 then
						st.df = mv.Unit
					end
					prev = p
					st.dp = p
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TRAGUARDO!", c = cols[1], size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[2], n = 12 })
				local _, list = S.hit(u, P, 3.4, 7 * k, { knock = 8, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1, 1, u)
				end
				S.warn(P, 4, 0.6, c)
				S.anim(0.5, function(a)
					st.lean = 0.9 * a
				end)
				for j = 1, 3 do
					S.fade(dart[j], 0.3)
				end
			end },
			{ 2.1, function()
				S.show("props", P + UP * 1.5, { c = cols[1], c2 = cols[2], n = 10, mode = "wedge" })
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 10, fx = item.fx, bag = bag })
				end
				for i = 1, NP do
					for j = 1, 3 do
						S.fade(poles[i][j], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.slalomT or 0) then
				return
			end
			slalom(ps, item, w)
		end,
	}
end
