-- VENTAGLIO (stella L, melee): la sventagliata che solleva resta. Al primo colpo e poi ogni quattro, per
-- terra davanti al nemico si pianta un VENTAGLIO gigante chiuso che si apre stecca dopo stecca, "CLIC CLIC
-- CLIC!", come una ruota di pavone rossa e oro. Fa una prima sventolata ("FFFUH!") che lo spinge, si richiude
-- di scatto, "CLAC!"... poi si riapre in un lampo e cala in avanti su di lui come un'onda: "FLAAAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 30, 40)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local WOOD = Color3.fromRGB(90, 50, 25)
	local N = 7
	local LEN = 8
	local SPREAD = math.rad(70)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 240, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - d * 4.5) + UP * 0.4
		local L = 3.2
		local ribs, papers = {}, {}
		for i = 1, N do
			ribs[i] = S.part({ size = Vector3.new(0.35, 0.18, LEN), color = WOOD, mat = "Wood", life = L })
			papers[i] = S.part({ size = Vector3.new(2.9, 0.1, 4.6), color = (i % 2 == 1) and cR or cG, mat = "Fabric", life = L })
		end
		local pin = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, mat = "Metal", life = L })
		-- open: 0 = chiuso (stecche tutte dritte), 1 = aperto; tilt: quanto si piega in avanti verso il nemico
		local st = { open = 0, tilt = 0, rise = 0 }
		S.loop(function(dt, t)
			if not pin.Parent then
				return false
			end
			local tau = st.tilt
			local up2 = UP * math.cos(tau) + d * math.sin(tau)
			local nrm = d * math.cos(tau) - UP * math.sin(tau)
			local base = Q - UP * (LEN * (1 - st.rise))
			for i = 1, N do
				local frac = (i - 1) / (N - 1) * 2 - 1
				local o = math.clamp(st.open * N - math.abs(frac) * (N - 1) * 0.5, 0, 1)
				local phi = frac * SPREAD * o
				local v = up2 * math.cos(phi) + side * math.sin(phi)
				local mid = base + v * (LEN / 2)
				ribs[i].CFrame = CFrame.lookAt(mid, mid + v, nrm)
				local pm = base + v * (LEN - 2.4) + nrm * 0.12
				papers[i].CFrame = CFrame.lookAt(pm, pm + v, nrm)
			end
			pin.CFrame = CFrame.new(base)
			return true
		end, L)
		S.anim(0.2, function(a)
			st.rise = S.ease.out(a)
		end)
		S.say(Q + UP * 9, "CLIC CLIC CLIC!", cG, 0.7)
		S.warn(P, 5, 0.9, c)
		S.seq({
			{ 0.2, function()
				S.anim(0.45, function(a)
					st.open = a
				end)
			end },
			{ 0.65, function()
				S.anim(0.45, function(a)
					st.tilt = math.sin(a * math.pi) * 0.5
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FFFUH!", c = c, size = 0.9 })
				S.fx("cone", { c = c, dir = d, from = Q + UP * 2, range = 9 })
				S.hit(u, P, 5, 2.5 * k, { knock = 18, fx = item.fx, bag = w })
			end },
			{ 1.2, function()
				S.anim(0.12, function(a)
					st.open = 1 - a
				end)
				S.say(Q + UP * 9, "CLAC!", cR, 0.5)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 5.5, 0.85, Color3.fromRGB(255, 230, 90))
			end },
			{ 1.6, function()
				S.anim(0.15, function(a)
					st.open = a
				end)
			end },
			{ 1.75, function()
				S.anim(0.3, function(a)
					st.tilt = 1.45 * a * a
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FLAAAP!", c = cG, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cR, c2 = cG, n = 10, size = 0.6 })
				S.fx("vortex", { c = c, pos = P, r = 5, time = 0.6 })
				S.hit(u, P, 5.5, 6 * k, { knock = 22, up = 24, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.tilt = 1.45 * (1 - a)
					st.open = 1 - a
				end)
			end },
			{ 2.75, function()
				for i = 1, N do
					S.fade(ribs[i], 0.3)
					S.fade(papers[i], 0.3)
				end
				S.fade(pin, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.ventT or -10) < 3.5 then
				return
			end
			w.ventT = G.now()
			play(ps, item, w)
		end,
	}
end
