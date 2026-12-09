-- CUORE PIXEL (stella M, buff): il cuoricino che ti ridà vita resta. In piu' un CUORE A QUADRETTI vola
-- sopra il nemico e batte tre volte, "BA-DUM!", gonfiandosi a ogni battito. Al terzo fa "CRACK!" e si
-- spezza in due meta' che schizzano ai lati del nemico (il cerchio e' l'avviso)... poi le due meta' si
-- riattaccano di colpo con lui in mezzo: "SMACK! AGGIUSTATO!", e il nemico vola via stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 40, 60)
	local WHITE = Color3.fromRGB(255, 255, 255)
	-- il cuore a quadretti: { colonna, riga } (meta' sinistra: colonna < 0)
	local GRID = {
		{ -1.5, 2 }, { -2.5, 2 }, { 1.5, 2 }, { 2.5, 2 },
		{ -0.5, 1 }, { -1.5, 1 }, { -2.5, 1 }, { 0.5, 1 }, { 1.5, 1 }, { 2.5, 1 },
		{ -0.5, 0 }, { -1.5, 0 }, { 0.5, 0 }, { 1.5, 0 }, { -0.5, -1 }, { 0.5, -1 },
	}

	local function beat(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = G.pos(u) + UP * 4, scale = 0.5, split = 0, beat = 0 }
		local px = {}
		for i = 1, #GRID do
			px[i] = S.part({ size = Vector3.new(1, 1, 1), color = (i == 1) and WHITE or cR, neon = i ~= 1, life = L })
		end
		S.loop(function(dt, t)
			if not px[1].Parent then
				return false
			end
			local s = st.scale * (1 + 0.25 * st.beat)
			local cf = CFrame.lookAt(st.pos, st.pos - d)
			for i = 1, #GRID do
				local gx, gy = GRID[i][1], GRID[i][2]
				local push = (gx < 0) and -st.split or st.split
				px[i].Size = Vector3.new(s, s, s)
				px[i].CFrame = cf * CFrame.new(gx * s + push, gy * s, 0)
			end
			return true
		end, L)
		-- vola sopra il nemico
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(P + UP * 7, S.ease.out(a))
		end)
		for b = 1, 3 do
			G.after(0.35 + b * 0.3, function()
				st.scale = 0.5 + b * 0.2
				S.show("label", P + UP * 11, { tx = (b == 3) and "BA-DUM!!" or "BA-DUM!", c = cR, size = 0.6 + b * 0.15 })
				S.anim(0.22, function(a)
					st.beat = math.sin(a * math.pi)
				end)
			end, "cuore_pixel battito")
		end
		S.seq({
			{ 1.35, function()
				-- crack: le due meta' scendono ai lati del nemico
				S.say(P + UP * 9, "CRACK!", WHITE, 0.6)
				S.warn(P, 4.5, 0.75, c)
				local p0 = st.pos
				S.anim(0.35, function(a)
					st.pos = p0:Lerp(P + UP * 2.5, a)
					st.split = 5 * S.ease.out(a)
				end)
			end },
			{ 2.1, function()
				S.anim(0.12, function(a)
					st.split = 5 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SMACK!", c = c, size = 1.3 })
					S.show("glyphs", P + UP * 3, { tx = "♥", c = cR, n = 8, mode = "burst" })
					S.shake(P, 0.4)
					S.hit(u, P, 4.5, 13 * k, { knock = 26, up = 12, stun = 0.6, fx = item.fx, bag = bag })
					S.say(P + UP * 8, "AGGIUSTATO!", cR, 0.9)
				end)
			end },
			{ 2.8, function()
				for i = 1, #px do
					S.fade(px[i], 0.4)
				end
				S.show("props", P + UP * 2, { c = cR, n = 6, mode = "cube" })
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
				beat(ps, item)
			end, "cuore_pixel")
		end,
	}
end
