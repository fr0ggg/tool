-- GIGLIO (stella S, beam): il raggio di luce bianca resta. Al primo colpo e poi ogni quattro, sopra il
-- nemico si piazza una nuvoletta grigia che gli fa ombra: "CHE OMBRA...". Accanto a lui spunta un giglio
-- che cresce a scatti come un'antenna, altissimo, "PIU' SU! PIU' SU!", finche' la sua trombetta BUCA la
-- nuvola: "TROVATO IL SOLE!". Dal buco scende una colonna di luce sul nemico (il cerchio avvisa). Poi la
-- nuvola si sfalda e il giglio, finalmente in pieno sole, si spalanca: un anello di luce bianca parte dai
-- suoi piedi e spinge via chi c'e' attorno (secondo cerchio).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 245)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local STEM = Color3.fromRGB(95, 160, 80)
	local GREY = Color3.fromRGB(150, 155, 165)
	local NP = 6

	local function lily(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cW)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 3.5
		local st = { len = 0.5, open = 0.25, on = true, cloud = 1 }
		local CH = 14
		local cloud = {}
		for i = 1, 3 do
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(5, 3.4, 5), color = GREY, transp = 0.15, life = L })
		end
		local stem = S.part({ size = Vector3.new(0.35, 1, 0.35), color = STEM, mat = "Grass", life = L })
		local petals = {}
		for i = 1, NP do
			petals[i] = S.part({ size = Vector3.new(0.7, 2.4, 0.15), color = cW, life = L })
		end
		local core = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cG, neon = true, life = L })
		S.loop(function(dt, t)
			if not (st.on and stem.Parent) then
				return false
			end
			local C = P + side * 2 + UP * CH
			for i = 1, 3 do
				local off = (i - 2) * 2.6
				cloud[i].CFrame = CFrame.new(C + side * off + UP * (math.sin(t * 2 + i) * 0.2 + (i == 2 and 0.7 or 0)))
				cloud[i].Transparency = 1 - 0.85 * st.cloud
			end
			stem.Size = Vector3.new(0.35, st.len, 0.35)
			stem.CFrame = CFrame.new(B + UP * (st.len / 2))
			local T = B + UP * st.len
			for i = 1, NP do
				local a = i * math.pi * 2 / NP + t * 0.4
				petals[i].CFrame = CFrame.new(T) * CFrame.Angles(0, a, 0) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 1.2, 0)
			end
			core.CFrame = CFrame.new(T + UP * 0.6)
			return true
		end, L)
		S.say(P + UP * 7, "CHE OMBRA...", GREY, 0.8)
		local steps = { 3.5, 6.5, 10, CH + 0.5 }
		for i = 1, #steps do
			G.after(0.15 + i * 0.25, function()
				local from = st.len
				S.anim(0.12, function(a)
					st.len = from + (steps[i] - from) * S.ease.back(a)
				end)
				if i == 2 or i == 3 then
					S.show("label", B + UP * (steps[i] + 2), { tx = "PIU' SU!", c = STEM, size = 0.7 })
				end
			end, "giglio cresce")
		end
		S.seq({
			{ 1.2, function()
				P = S.ground((e.alive and G.pos(e)) or P)
				S.say(B + UP * (CH + 3), "TROVATO IL SOLE!", cG, 0.9)
				S.show("sparkle", B + UP * CH, { c = cG, n = 10 })
				S.warn(P, 3.2, 0.6, c)
			end },
			{ 1.8, function()
				if not (u.alive and w.item == item) then
					return
				end
				local col = S.part({ shape = "Cylinder", size = Vector3.new(CH, 6.4, 6.4), color = cG, neon = true, transp = 0.45, life = 0.8, cf = CFrame.new(P + UP * (CH / 2)) * CFrame.Angles(0, 0, math.pi / 2) })
				S.fade(col, 0.6)
				S.flash(P + UP * 2, cW, 5)
				S.hit(u, P, 3.2, 7 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 2.0, function()
				S.anim(0.4, function(a)
					st.cloud = 1 - a
					st.open = 0.25 + 1.05 * S.ease.out(a)
				end)
				S.fx("poof", { c = GREY, pos = P + side * 2 + UP * CH, r = 5 })
				S.say(B + UP * (CH + 3), "IN PIENO SOLE!", cW, 0.8)
				S.warn(B, 7, 0.6, c)
			end },
			{ 2.6, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("ring", B + UP, { c = cW, r = 7, n = 2 })
				S.hit(u, B, 7, 6 * k, { knock = 28, up = 8, fx = item.fx, bag = w })
			end },
			{ 3.0, function()
				st.on = false
				S.fade(stem, 0.4)
				S.fade(core, 0.4)
				for i = 1, NP do
					S.fade(petals[i], 0.4)
				end
				for i = 1, 3 do
					S.fade(cloud[i], 0.3)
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
			lily(ps, item, w)
		end,
	}
end
