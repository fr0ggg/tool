-- GALLERIA DEL VENTO (stella O, force): la bufera a cono davanti a te resta. Al primo uso e poi ogni tre, da te
-- al nemico si montano tre archi del tunnel del laboratorio e parte il TEST AERODINAMICO: tanti filetti di
-- fumo bianco scorrono nel tunnel e si aprono attorno al nemico come attorno a un mattone ("RESISTENZA:
-- ENORME!"). La corsia accesa e il cerchio avvisano; poi "VENTO MASSIMO!": il fumo diventa una raffica
-- che lo spara fuori dal fondo della galleria a gambe all'aria. "TEST FINITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 145, 155)
	local SKY = Color3.fromRGB(130, 210, 255)
	local SMOKE = Color3.fromRGB(245, 245, 250)
	local NS = 10

	local function tunnel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.ventoT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREY
		local cA = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = O + d * 3
		local Z = P + d * 7
		local len = (Z - A).Magnitude
		local L = 2.8
		local arches = {}
		for i = 1, 3 do
			local q = A:Lerp(Z, (i - 0.5) / 3)
			local f = S.face(q, d)
			arches[#arches + 1] = S.part({ size = Vector3.new(0.6, 7, 0.6), color = cG, mat = "Metal", life = L, cf = f * CFrame.new(-4, 3.5, 0) })
			arches[#arches + 1] = S.part({ size = Vector3.new(0.6, 7, 0.6), color = cG, mat = "Metal", life = L, cf = f * CFrame.new(4, 3.5, 0) })
			arches[#arches + 1] = S.part({ size = Vector3.new(8.6, 0.6, 0.6), color = cA, neon = true, life = L, cf = f * CFrame.new(0, 7, 0) })
		end
		local puffs = {}
		for i = 1, NS do
			puffs[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SMOKE, transp = 0.3, life = L }), lane = ((i - 1) % 5 - 2) * 1.4, ph = i / NS, y = 1.5 + ((i - 1) % 2) * 2.5 }
		end
		local st = { speed = 0.6, gust = false }
		S.loop(function(dt, t)
			if not puffs[1].p.Parent then
				return false
			end
			local tp = e.alive and G.pos(e) or P
			for i = 1, NS do
				local pf = puffs[i]
				pf.ph = (pf.ph + dt * st.speed) % 1
				local q = A + d * (pf.ph * len)
				-- il filetto si apre attorno al nemico, come intorno a un ostacolo
				local along = (q - tp):Dot(d)
				local push = st.gust and 0 or 2.6 * math.exp(-along * along / 8)
				local sg = pf.lane >= 0 and 1 or -1
				pf.p.Position = q + side * (pf.lane + sg * push) + UP * pf.y
				local stretch = st.gust and 3 or 0.6
				pf.p.Size = Vector3.new(0.6, 0.6, stretch)
				pf.p.CFrame = CFrame.lookAt(pf.p.Position, pf.p.Position + d)
			end
			return u.alive
		end, L)
		S.say(u.model, "TEST AERODINAMICO!", cA, 0.7)
		S.show("meter", P + UP * 6, { tx = "RESISTENZA", c = c, dur = 1 })
		local stripe
		G.after(0.55, function()
			local mid = (A + Z) / 2
			stripe = S.part({ size = Vector3.new(7, 0.1, len), color = c, neon = true, transp = 0.65, life = 1, cf = CFrame.lookAt(mid + UP * 0.07, Z + UP * 0.07) })
			S.warn(P, 4, 0.9, c)
			S.show("label", P + UP * 7, { tx = "RESISTENZA: ENORME!", c = cA, size = 0.8 })
		end, "vento avviso")
		G.after(1.45, function()
			if not u.alive then
				return
			end
			st.gust = true
			st.speed = 3
			S.show("label", A:Lerp(Z, 0.5) + UP * 9, { tx = "VENTO MASSIMO!", c = c, size = 1.3 })
			S.fx("cone", { c = SMOKE, dir = d, from = A + UP * 2, range = len })
			S.show("props", P + UP * 2, { mode = "wedge", c = SMOKE, n = 6, size = 0.4 })
			S.line(u, A + UP * 2, Z + UP * 2, 3.5, 9 * k, { knock = 55, up = 14, fx = item.fx, bag = bag })
		end, "vento raffica")
		G.after(2.3, function()
			S.say(arches[3], "TEST FINITO!", cG, 0.5)
			for i = 1, #arches do
				S.fade(arches[i], 0.4)
			end
			for i = 1, NS do
				S.fade(puffs[i].p, 0.4)
			end
		end, "vento via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.ventoT or 0) then
				return
			end
			tunnel(ps, item, w)
		end,
	}
end
