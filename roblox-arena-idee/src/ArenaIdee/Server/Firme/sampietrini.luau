-- SAMPIETRINI (stella K, lancio): i sampietrini che rimbalzano e fanno tremare restano. Al primo lancio e
-- poi ogni quarto, attorno al nemico la strada si scolla: uno dopo l'altro sei cubetti di porfido saltano
-- fuori da terra, "CLOC! CLOC!", lasciando i buchi, e gli girano attorno come una giostra (il cerchio e'
-- l'avviso). Poi si richiudono tutti insieme su di lui: "SELCIATO!", e la piazza trema.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(95, 85, 90)
	local STONE2 = Color3.fromRGB(135, 125, 120)
	local HOLE = Color3.fromRGB(40, 35, 35)

	local function pave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cA = item.colors[1] or STONE
		local cB = item.colors[2] or STONE2
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local N = 6
		local L = 2.6
		local cubes, holes = {}, {}
		-- st.r = raggio della giostra, st.h[i] = altezza di ogni cubetto
		local st = { r = 5, rot = 0, spd = 1.5, h = {} }
		for i = 1, N do
			st.h[i] = -1
		end
		S.loop(function(dt)
			if st.done then
				return false
			end
			st.rot = st.rot + st.spd * (dt or 0.03)
			for i = 1, #cubes do
				local a = st.rot + i * 2 * math.pi / N
				local p = P + Vector3.new(math.cos(a) * st.r, st.h[i], math.sin(a) * st.r)
				cubes[i].CFrame = CFrame.new(p) * CFrame.Angles(st.rot * 2 + i, st.rot + i, 0)
			end
			return true
		end, L)
		S.warn(P, 3.5, 1.4, c)
		for i = 1, N do
			G.after((i - 1) * 0.12, function()
				if not u.alive then
					return
				end
				local a = st.rot + i * 2 * math.pi / N
				local hp = P + Vector3.new(math.cos(a) * 5, 0.08, math.sin(a) * 5)
				holes[i] = S.part({ size = Vector3.new(1.2 * sz, 0.12, 1.2 * sz), color = HOLE, life = L + 0.3, cf = CFrame.new(hp) })
				cubes[i] = S.part({ size = Vector3.new(1.1 * sz, 1.1 * sz, 1.1 * sz), color = (i % 2 == 0) and cB or cA, mat = "Slate", life = L })
				S.anim(0.25, function(b)
					st.h[i] = -1 + 3.5 * S.ease.back(b)
				end)
				if i % 2 == 1 then
					S.show("label", hp + UP * 3, { tx = "CLOC!", c = cB, size = 0.6 })
				end
			end, "sampietrino")
		end
		S.anim(1.2, function(a)
			st.spd = 1.5 + 7 * a
		end)
		S.say(P + UP * 6, "LA STRADA SI SCOLLA!", cB, 0.9)
		S.seq({
			{ 1.2, function()
				S.anim(0.2, function(a)
					st.r = 5 - 4.3 * a * a
					for i = 1, N do
						st.h[i] = 2.5 - 1.5 * a
					end
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SELCIATO!", c = cA, size = 1.4 })
				S.fx("quake", { pos = P, r = 5 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.5, 9 * k, { knock = 12, up = 6, stun = 0.6, fx = item.fx, bag = w })
				st.spd = 0
			end },
			{ 1.7, function()
				st.done = true
				for i = 1, #cubes do
					local p = cubes[i].Position
					local a = i * 2 * math.pi / N
					S.fly(cubes[i], p, S.ground(p + Vector3.new(math.cos(a) * 3, 0, math.sin(a) * 3)) + UP * 0.5, 0.35, 2.5, nil, 1)
				end
			end },
			{ 2.2, function()
				for i = 1, #cubes do
					S.fade(cubes[i], 0.3)
				end
				for i = 1, #holes do
					if holes[i] then
						S.fade(holes[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.selciatoT or -10) < 3 then
				return
			end
			w.selciatoT = G.now()
			pave(ps, item, w)
		end,
	}
end
