-- VENTOSA SOLLEVAVETRI (stella Q, shoot): il "ciuc!" che attacca e tira resta. Al primo colpo e poi ogni
-- tre davanti a te compare una grande LASTRA di vetro con la doppia ventosa rossa attaccata: "CIUC! CIUC!".
-- La lastra vola dritta verso il nemico (il cerchio e' l'avviso) e gli si spiaccica addosso, "SMACK!": lui
-- resta appiccicato al vetro e trascinato un po'. Poi le ventose si staccano una alla volta, "POP!"...
-- "POP!", e la lastra, libera, trema tutta come una gelatina: "UOB-UOB-UOB!", finche' "BOING!" lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 220, 240)
	local RED = Color3.fromRGB(215, 50, 45)
	local BAR = Color3.fromRGB(200, 205, 215)

	local function pane(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.paneT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, GLASS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local glass = S.part({ size = Vector3.new(5, 6.5, 0.3), color = c, mat = "Glass", transp = 0.45, life = L })
		local shine = S.part({ size = Vector3.new(0.35, 5, 0.32), color = Color3.new(1, 1, 1), transp = 0.3, life = L })
		local bar = S.part({ size = Vector3.new(3.4, 0.4, 0.4), color = BAR, mat = "Metal", life = L })
		local cups = {}
		for i = 1, 2 do
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = cR, life = L })
		end
		-- st.pos: centro della lastra; st.wob: tremolio da gelatina; st.cup[i]: ventosa staccata (pos libera)
		local st = { pos = G.pos(u) + d * 4 + UP * 1.5, wob = 0, tilt = 0, cup = {} }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local sx = 1 + math.sin(t * 30) * 0.12 * st.wob
			local sy = 1 - math.sin(t * 30) * 0.12 * st.wob
			glass.Size = Vector3.new(5 * sx, 6.5 * sy, 0.3)
			local cf = S.face(st.pos, d) * CFrame.Angles(0, 0, st.tilt)
			glass.CFrame = cf
			shine.CFrame = cf * CFrame.new(-1.4 * sx, 0.3, 0) * CFrame.Angles(0, 0, 0.35)
			bar.CFrame = cf * CFrame.new(0, 1.6, 0.9)
			for i = 1, 2 do
				if st.cup[i] then
					cups[i].CFrame = CFrame.new(st.cup[i]) * CFrame.Angles(t * 9, 0, t * 5)
				else
					cups[i].CFrame = cf * CFrame.new((i - 1.5) * 2.6, 1.6, 0.4) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			return u.alive
		end, L)
		S.fx("spawn", { c = c, pos = st.pos, r = 3 })
		S.show("label", st.pos + UP * 4.5, { tx = "CIUC! CIUC!", c = cR, size = 0.9 })
		S.warn(P, 3, 0.85, c)
		local stop = P - d * 1.2 + UP * 3.3
		local from = st.pos
		S.anim(0.85, function(a)
			st.pos = from:Lerp(stop, S.ease.inOut(a))
		end)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SMACK!", c = c, size = 1.2 })
				local n, list = S.hit(u, P + d * 1.5, 3.5, 4 * k, { knock = 8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1)
				end
				local a0 = st.pos
				S.anim(0.5, function(a)
					st.pos = a0 - d * (2 * S.ease.out(a))
				end)
			end },
			{ 1.45, function()
				st.tilt = 0.25
				local p0 = (S.face(st.pos, d) * CFrame.new(-1.3, 1.6, 0.4)).Position
				st.cup[1] = p0
				S.show("label", p0 + UP * 2, { tx = "POP!", c = cR, size = 0.8 })
				S.anim(0.5, function(a)
					st.cup[1] = p0 - d * (4 * a) + UP * (4 * 4 * a * (1 - a)) - side * (2 * a)
				end)
				S.warn(P - d * 1.5, 4.5, 1.0, c)
			end },
			{ 1.85, function()
				st.tilt = 0
				local p0 = (S.face(st.pos, d) * CFrame.new(1.3, 1.6, 0.4)).Position
				st.cup[2] = p0
				S.show("label", p0 + UP * 2, { tx = "POP!", c = cR, size = 0.8 })
				S.anim(0.5, function(a)
					st.cup[2] = p0 - d * (4 * a) + UP * (4 * 4 * a * (1 - a)) + side * (2 * a)
				end)
				S.say(P + UP * 8, "UOB-UOB-UOB!", c, 0.6)
				S.anim(0.6, function(a)
					st.wob = 1 + a
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				st.wob = 0
				S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.3 })
				S.show("ring", st.pos, { c = c, r = 4 })
				S.hit(u, P - d * 1.5, 4.5, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
				local a0 = st.pos
				S.anim(0.25, function(a)
					st.pos = a0 + d * (2.5 * math.sin(a * math.pi))
				end)
			end },
			{ 2.8, function()
				for _, p in ipairs({ glass, shine, bar, cups[1], cups[2] }) do
					S.fade(p, 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.paneT or 0) then
				return
			end
			pane(ps, item, w)
		end,
	}
end
