-- MARGHERITA (stella Q, shoot): i petali sparati che fanno innamorare restano. Al primo colpo e poi ogni
-- quattro, alle spalle del nemico si apre in piedi un grande ERBARIO, il librone verde per conservare i fiori.
-- I petali volano dentro uno alla volta, "M'AMA..." "NON M'AMA...", e si posano sulle pagine bianche (il
-- cerchio rosa e' l'avviso). Poi "CLAP!": il libro si chiude di scatto con lui dentro come un fiore da
-- seccare. Si riapre, lui esce tutto stirato e incantato: "FIORE PRESSATO!", e vola via tra i cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(252, 252, 248)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local COVER = Color3.fromRGB(70, 140, 80)
	local PINK = Color3.fromRGB(255, 120, 170)
	local H, W = 6, 4.6
	local SAY = { "M'AMA...", "NON M'AMA...", "M'AMA...", "NON M'AMA..." }

	local function herbarium(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.erbT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or WHITE
		local cC = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local v = G.flatDir(G.pos(u), P)
		if v.Magnitude < 0.1 then
			v = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-v.Z, 0, v.X)
		local spine = P + v * 1.6
		local L = 3.2
		local covers, pages = {}, {}
		for i = 1, 2 do
			covers[i] = S.part({ size = Vector3.new(0.35, H, W), color = COVER, mat = "Fabric", life = L })
			pages[i] = S.part({ size = Vector3.new(0.12, H - 0.5, W - 0.3), color = cP, mat = "Fabric", life = L })
		end
		local spineBar = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.6, 0.6), color = cC, life = L,
			cf = CFrame.new(spine + UP * H / 2) * CFrame.Angles(0, 0, math.pi / 2) })
		local petals = {}
		-- open = mezza apertura in radianti (1.25 = spalancato, 0.04 = chiuso), y = quanto e' spuntato
		local st = { open = 1.25, y = 0 }
		S.loop(function(dt, t)
			if not covers[1].Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local d = -v * math.cos(st.open) + side * s * math.sin(st.open)
				local n = side * s * math.cos(st.open) + v * math.sin(st.open)
				local ctr = spine + d * (W / 2) + UP * (H / 2 - H * (1 - st.y))
				covers[i].CFrame = CFrame.lookAt(ctr + n * 0.2, ctr + n * 0.2 + d)
				pages[i].CFrame = CFrame.lookAt(ctr - n * 0.05, ctr - n * 0.05 + d)
			end
			for j = 1, #petals do
				local p = petals[j]
				if p.part.Parent and p.stuck then
					local s = (p.side == 1) and 1 or -1
					local d = -v * math.cos(st.open) + side * s * math.sin(st.open)
					local n = side * s * math.cos(st.open) + v * math.sin(st.open)
					local pos = spine + d * p.r + UP * p.h - n * 0.15
					p.part.CFrame = CFrame.lookAt(pos, pos + n) * CFrame.Angles(0, 0, p.a)
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = S.ease.out(a)
		end)
		S.say(spine + UP * (H + 1.5), "ERBARIO!", COVER, 0.7)
		for j = 1, 4 do
			G.after(0.25 + j * 0.15, function()
				if not covers[1].Parent then
					return
				end
				local pt = S.part({ size = Vector3.new(0.6, 1.4, 0.1), color = cP, life = L - 0.3, pos = G.pos(u) + UP * 3 })
				local rec = { part = pt, side = (j % 2 == 1) and 1 or 2, r = 1.2 + (j % 3) * 1.1, h = 1.6 + j * 0.8, a = j * 0.9 }
				petals[j] = rec
				S.show("label", P + UP * (4 + j * 0.4), { tx = SAY[j], c = (j % 2 == 1) and PINK or cC, size = 0.6 })
				S.fly(pt, pt.Position, spine - v * 2 + UP * rec.h, 0.2, 1, function()
					rec.stuck = true
				end, 2)
			end, "margherita petalo")
		end
		S.seq({
			{ 0.6, function()
				S.warn(P, 3.4, 0.65, c)
			end },
			{ 1.2, function()
				S.anim(0.12, function(a)
					st.open = 1.25 - 1.21 * a * a
				end)
			end },
			{ 1.32, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CLAP!", c = COVER, size = 1.3 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.4, 6 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
				S.warn(P, 3.4, 0.6, PINK)
			end },
			{ 1.95, function()
				S.anim(0.2, function(a)
					st.open = 0.04 + 1.3 * S.ease.out(a)
				end)
			end },
			{ 2.0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 7, { tx = "FIORE PRESSATO!", c = cC, size = 1.1 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, n = 10, mode = "burst", r = 3 })
				local _, list = S.hit(u, P, 3.4, 6 * k, { knock = 18, up = 14, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "charm", 1.2, 1, u)
					S.status(list[j].u, "shrink", 1.2, 1, u)
				end
			end },
			{ 2.6, function()
				S.anim(0.4, function(a)
					st.y = 1 - a
				end)
				S.fade(spineBar, 0.4)
				for j = 1, #petals do
					S.fade(petals[j].part, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.erbT or 0) then
				return
			end
			herbarium(ps, item, w)
		end,
	}
end
