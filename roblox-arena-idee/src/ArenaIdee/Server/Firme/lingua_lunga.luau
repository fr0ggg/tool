-- LINGUA LUNGA (stella K, shoot): la linguona che afferra e tira resta. Al primo colpo e poi ogni quattro
-- apri il MENU' DEGUSTAZIONE: sopra il nemico galleggiano tre caramelle giganti (cerchio = avviso) e la
-- lingua le assaggia una alla volta, "SLURP!". Ogni caramella leccata scoppia sul nemico col suo gusto:
-- "DOLCE!" (zuccherini che rallentano), "ASPRO!" (limone che fa strizzare gli occhi e confonde) e per
-- finire "PICCANTE!": faccione rosso "HOT!" e il nemico salta in aria tenendosi la bocca.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 160)
	local RED = Color3.fromRGB(220, 60, 90)
	local FLAV = {
		{ c = Color3.fromRGB(255, 200, 230), tx = "DOLCE!" },
		{ c = Color3.fromRGB(250, 235, 70), tx = "ASPRO!" },
		{ c = Color3.fromRGB(235, 40, 30), tx = "PICCANTE!" },
	}

	local function taste(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.5
		local tongue = S.part({ size = Vector3.new(0.7, 0.35, 1), color = cP, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 0.6, 1), color = cP, life = L })
		local candy, CP = {}, {}
		for i = 1, 3 do
			CP[i] = P + UP * 4.2 + side * ((i - 2) * 2.4)
			candy[i] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = FLAV[i].c, mat = "Glass", transp = 0.1, life = L,
				cf = CFrame.new(CP[i]) })
		end
		-- st.ext = quanto e' fuori la lingua, st.goal = caramella da leccare
		local st = { ext = 0, goal = CP[1] }
		S.loop(function(dt, t)
			if not tongue.Parent then
				return false
			end
			for i = 1, 3 do
				if candy[i].Parent then
					candy[i].CFrame = CFrame.new(CP[i] + UP * math.sin(t * 5 + i) * 0.3) * CFrame.Angles(0, t * 2, 0)
				end
			end
			local from = G.pos(u) + UP * 1.4
			local to = from:Lerp(st.goal, st.ext)
			local len = math.max(0.2, (to - from).Magnitude)
			tongue.Size = Vector3.new(0.7, 0.35, len)
			tongue.CFrame = CFrame.lookAt((from + to) / 2, to + UP * 0.01)
			tip.CFrame = CFrame.new(to)
			return u.alive
		end, L)
		S.say(u.model, "MENU' DEGUSTAZIONE!", cP, 0.7)
		S.warn(P, 3.2, 0.7, c)
		local function lick(i)
			if not (u.alive and tongue.Parent) then
				return
			end
			st.goal = CP[i]
			S.anim(0.2, function(a)
				st.ext = S.ease.out(a)
			end, function()
				if not u.alive then
					return
				end
				S.say(CP[i] + UP * 1.5, "SLURP!", cP, 0.25)
				S.remove(candy[i])
				S.show("label", P + UP * 6, { tx = FLAV[i].tx, c = FLAV[i].c, size = (i == 3) and 1.4 or 1 })
				if i == 1 then
					S.show("props", P + UP * 3, { mode = "cube", c = FLAV[1].c, c2 = Color3.new(1, 1, 1), n = 10, size = 0.3 })
					S.hit(u, P, 3.2, 2 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = w })
				elseif i == 2 then
					S.show("glyphs", P + UP * 4, { tx = "><", c = FLAV[2].c, n = 4 })
					local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 4, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.2, 1, u)
					end
				else
					S.show("label", P + UP * 3.5, { tx = "HOT!", c = FLAV[3].c, size = 1 })
					S.show("tint", P + UP * 2, { c = FLAV[3].c, dur = 0.4 })
					S.hit(u, P, 3.5, 7 * k, { knock = 10, up = 20, fx = item.fx, bag = w })
				end
				S.anim(0.15, function(a)
					st.ext = 1 - 0.7 * a
				end)
			end)
		end
		S.seq({
			{ 0.5, function()
				lick(1)
			end },
			{ 0.85, function()
				if u.alive then
					S.warn(P, 3.2, 0.6, c)
				end
			end },
			{ 1.25, function()
				lick(2)
			end },
			{ 1.4, function()
				if u.alive then
					S.warn(P, 3.5, 0.6, c)
				end
			end },
			{ 1.8, function()
				lick(3)
			end },
			{ 2.2, function()
				S.anim(0.2, function(a)
					st.ext = 0.3 * (1 - a)
				end, function()
					S.remove(tongue)
					S.remove(tip)
				end)
				if u.alive then
					S.say(u.model, "SQUISITO!", cP, 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			taste(ps, item, w)
		end,
	}
end
