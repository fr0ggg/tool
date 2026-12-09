-- SCANNER (stella S, beam): il raggio di scansione largo che rallenta resta. Al primo colpo e poi ogni due,
-- accanto al nemico atterra uno SCANNER da scrivania gigante: alza il coperchio, "SCANSIONE...", e una barra
-- di luce verde passa per terra sotto il nemico rallentandolo. Poi sullo schermo si fa il RITAGLIO: attorno a
-- lui compare un riquadro tratteggiato con quattro maniglie agli angoli che si stringono (riquadro e cerchio
-- sono l'avviso). "RITAGLIA!": il riquadro scatta, il nemico resta piccolo piccolo e il pezzo ritagliato
-- vola dentro lo scanner: "SALVATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(170, 175, 185)
	local GREEN = Color3.fromRGB(80, 255, 140)
	local WHITE = Color3.fromRGB(245, 245, 255)
	local BIG, SMALL = 6, 1.8

	local function scan(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or GREY
		local cL = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cL)
		local L = 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = d:Cross(UP).Unit
		local Sc = P + sd * 8.5
		local face = CFrame.lookAt(Sc, Sc - sd)
		local base = S.part({ size = Vector3.new(6, 1.2, 4.5), color = cB, life = L, cf = face * CFrame.new(0, 0.6, 0) })
		local glass = S.part({ size = Vector3.new(5.2, 0.1, 3.7), color = cL, neon = true, transp = 0.5, life = L, cf = face * CFrame.new(0, 1.25, 0) })
		local lid = S.part({ size = Vector3.new(6, 0.4, 4.5), color = cB, life = L })
		-- il coperchio gira sulla cerniera del lato lontano
		local hinge = face * CFrame.new(0, 1.4, 2.25)
		local function setLid(deg)
			lid.CFrame = hinge * CFrame.Angles(math.rad(deg), 0, 0) * CFrame.new(0, 0, -2.25)
		end
		setLid(0)
		S.fx("thud", { pos = Sc, r = 3 })
		S.anim(0.3, function(a)
			setLid(100 * S.ease.back(a))
		end)
		S.say(lid, "SCANSIONE...", cL, 0.7)
		-- barra di luce che passa sotto il nemico
		local bar = S.part({ size = Vector3.new(BIG * 2, 0.2, 0.8), color = cL, neon = true, transp = 0.2, life = 0.9 })
		S.anim(0.6, function(a)
			local p = P - d * BIG + d * (BIG * 2 * a) + UP * 0.12
			bar.CFrame = CFrame.lookAt(p, p + d)
		end, function()
			S.remove(bar)
		end)
		G.after(0.3, function()
			if u.alive then
				S.hit(u, P, BIG, 0, { knock = 0, slow = 1.5, bag = w })
			end
		end, "scanner luce")
		-- riquadro del ritaglio: 4 lati tratteggiati e 4 maniglie
		local edges, handles = {}, {}
		local st = { h = BIG, on = false }
		for i = 1, 4 do
			edges[i] = S.part({ size = Vector3.new(0.25, 0.15, 1), color = WHITE, neon = true, transp = 1, life = L })
			handles[i] = S.part({ size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, transp = 1, life = L })
		end
		local CORN = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }
		S.loop(function(dt, t)
			if not edges[1].Parent then
				return false
			end
			if st.on then
				for i = 1, 4 do
					local a, b = CORN[i], CORN[(i % 4) + 1]
					local pa = P + d * (a[1] * st.h) + sd * (a[2] * st.h) + UP * 0.15
					local pb = P + d * (b[1] * st.h) + sd * (b[2] * st.h) + UP * 0.15
					edges[i].Transparency = (math.floor(t * 10) % 2 == 0) and 0.1 or 0.5
					edges[i].Size = Vector3.new(0.25, 0.15, (pb - pa).Magnitude)
					edges[i].CFrame = CFrame.lookAt((pa + pb) / 2, pb)
					handles[i].Transparency = 0
					handles[i].CFrame = CFrame.new(pa + UP * 0.4)
				end
			end
			return u.alive
		end, L)
		G.after(0.7, function()
			st.on = true
			S.say(P + UP * 7, "SELEZIONA AREA", WHITE, 0.7)
			S.warn(P, 4, 0.95, c)
			S.anim(0.6, function(a)
				st.h = BIG + (SMALL - BIG) * S.ease.inOut(a)
			end)
		end, "scanner riquadro")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			st.h = SMALL - 0.4
			S.show("label", P + UP * 5, { tx = "RITAGLIA!", c = WHITE, size = 1.3 })
			local n, list = S.hit(u, P, 4, 8 * k, { knock = 8, stun = 0.4, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "shrink", 2, 1, u)
			end
			-- il pezzo ritagliato vola dentro lo scanner
			local photo = S.part({ size = Vector3.new(3, 0.15, 3), color = cL, neon = true, transp = 0.3, life = 1, cf = CFrame.new(P + UP * 0.3) })
			S.fly(photo, P + UP * 0.3, Sc + UP * 1.6, 0.45, 4, function()
				S.remove(photo)
				S.say(lid, "SALVATO!", cL, 0.6)
				S.anim(0.2, function(a)
					setLid(100 * (1 - a))
				end)
			end)
		end, "scanner ritaglia")
		G.after(2.5, function()
			for _, p in ipairs({ base, glass, lid }) do
				S.fade(p, 0.3)
			end
			for i = 1, 4 do
				S.fade(edges[i], 0.3)
				S.fade(handles[i], 0.3)
			end
		end, "scanner fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() - (w.scanT or -10) < 3 then
				return
			end
			w.scanT = G.now()
			G.after(0.1, function()
				scan(ps, item, w)
			end, "scanner")
		end,
	}
end
