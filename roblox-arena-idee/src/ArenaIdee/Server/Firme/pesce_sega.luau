-- PESCE SEGA (stella P, melee): le segate avanti e indietro restano. Al primo colpo e poi ogni quarto il
-- pesce sega ti salta di mano e si pianta dritto sulla coda davanti al nemico: e' una SEGA MUSICALE!
-- Un archetto luminoso lo struscia e lui ondeggia a S, "UIIIUUU~": la nota tremolante fa barcollare chi
-- e' nel cerchio. Poi si piega all'indietro sempre di piu', "PIEGA... PIEGA..." (secondo cerchio),
-- finche' "SBOING!": torna dritto di scatto come una molla e lo spedisce lontano con uno schiaffone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 145, 150)
	local BEIGE = Color3.fromRGB(220, 200, 160)
	local NOTE = Color3.fromRGB(180, 140, 255)
	local N = 8
	local H = 7

	local function concert(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.sawT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or GREY
		local cR = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, NOTE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = P - d * 3.5
		local L = 2.9
		local segs = {}
		for i = 1, N do
			local body = i <= 3
			segs[i] = S.part({ size = body and Vector3.new(1.5, 1, 0.8) or Vector3.new(0.6, 1, 0.25), color = body and cB or cR, mat = "SmoothPlastic", life = L })
		end
		local bow = S.part({ size = Vector3.new(0.15, 0.15, 3.2), color = c, neon = true, transp = 1, life = L })
		-- bend = piega della punta (verso il nemico se positiva), wob = ondeggiare a S, rise = uscita da terra
		local st = { bend = 0, wob = 0, rise = 0, bowing = false }
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			local prev = R
			for i = 1, N do
				local h = i / N
				local off = st.bend * h * h + st.wob * math.sin(h * math.pi * 2 + t * 14) * h
				local p = R + UP * (h * H * st.rise) + d * off
				local tan = p - prev
				if tan.Magnitude < 0.01 then
					tan = UP
				end
				local mid = (p + prev) / 2
				segs[i].Size = Vector3.new(segs[i].Size.X, math.max(0.1, tan.Magnitude + 0.1), segs[i].Size.Z)
				segs[i].CFrame = CFrame.fromMatrix(mid, side, tan.Unit)
				prev = p
			end
			if st.bowing then
				local y = H * 0.55 * st.rise
				bow.Transparency = 0
				bow.CFrame = CFrame.lookAt(R + UP * y + d * 0.6, R + UP * y + d * 0.6 + side) * CFrame.new(0, 0, math.sin(t * 16) * 1.2)
			else
				bow.Transparency = 1
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(R + UP * 9, "SEGA MUSICALE!", cR, 0.7)
		S.warn(P, 4, 0.6, c)
		st.bowing = true
		st.wob = 0.7
		S.show("glyphs", R + UP * 5, { tx = "♪", c = NOTE, mode = "rise", n = 6 })
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "UIIIUUU~", c = NOTE, size = 1 })
				S.show("ring", P + UP * 2, { c = NOTE, r = 4, dur = 0.5 })
				local _, list = S.hit(u, P, 4, 3 * k, { knock = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1)
				end
			end },
			{ 0.75, function()
				st.bowing = false
				st.wob = 0
				S.say(R + UP * 9, "PIEGA... PIEGA...", cR, 0.6)
				S.warn(P, 4.5, 0.75, c)
				S.anim(0.65, function(a)
					st.bend = -2.6 * S.ease.out(a)
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.anim(0.6, function(a)
					st.bend = -2.6 + 6 * math.min(1, a * 6) - 3.4 * a + math.sin(a * 25) * 1.2 * (1 - a)
				end, function()
					st.bend = 0
				end)
				S.show("label", P + UP * 6, { tx = "SBOING!", c = cR, size = 1.3 })
				S.fx("swing", { c = c, model = segs[N], n = 1, reach = 4 })
				S.hit(u, P, 4.5, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				S.anim(0.35, function(a)
					st.rise = 1 - a
				end)
				S.show("props", R, { mode = "cube", c = cR, n = 4, size = 0.3 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.sawT or 0) then
				return
			end
			concert(ps, item, w)
		end,
	}
end
