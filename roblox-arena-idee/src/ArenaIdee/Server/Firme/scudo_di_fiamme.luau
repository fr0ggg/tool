-- SCUDO DI FIAMME (stella M, buff): le fiamme che ti avvolgono, scottano chi ti colpisce e ti fanno prendere
-- meno danni restano. In piu' davanti a te si alza uno SCUDO DA CAVALIERE di fuoco con lo stemma del leone
-- rampante. "IN GUARDIA!": il leone si stacca dallo stemma e trotterella verso il nemico, piatto come un
-- ritaglio di carta. Arrivato li' si gira... "...PIATTO!", ruggisce e gli salta addosso (cerchio = avviso),
-- poi torna di corsa nel suo scudo: "CLANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local FIRE = Color3.fromRGB(255, 110, 30)
	local DEEP = Color3.fromRGB(170, 30, 20)

	-- pezzi del leone piatto: { taglia, posizione locale, forma }
	local BODY = {
		{ Vector3.new(0.25, 1.5, 2.8), Vector3.new(0, 2.4, 0.2) },
		{ Vector3.new(0.35, 2.6, 2.6), Vector3.new(0, 3.3, -1.5), "Cylinder" },
		{ Vector3.new(0.45, 1.5, 1.5), Vector3.new(0, 3.4, -1.9), "Cylinder" },
		{ Vector3.new(0.55, 0.3, 0.3), Vector3.new(0, 3.7, -2.3) },
		{ Vector3.new(0.2, 0.3, 1.9), Vector3.new(0, 3.2, 2.1) },
	}
	local LEGZ = { -1.0, -0.6, 0.9, 1.3 }

	local function lionPose(L, cf, swing, crouch)
		for i = 1, #BODY do
			local b = BODY[i]
			if L.b[i].Parent then
				local off = CFrame.new(b[2] - UP * crouch)
				if i == 5 then
					off = off * CFrame.Angles(0.7, 0, 0)
				end
				L.b[i].CFrame = cf * off
			end
		end
		for i = 1, 4 do
			if L.l[i].Parent then
				local s = swing * ((i % 2 == 0) and 1 or -1)
				L.l[i].CFrame = cf * CFrame.new(0, 2.2 - crouch, LEGZ[i]) * CFrame.Angles(s, 0, 0) * CFrame.new(0, -0.8, 0)
			end
		end
	end

	local function crest(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local cL = item.colors[2] or DEEP
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local base = S.ground(G.pos(u) + d * 3.5)
		local T = 3.2
		local shield = S.part({ size = Vector3.new(4.6, 5.6, 0.4), cf = S.face(base + UP * 4, d), color = c, neon = true, transp = 0.25, life = T })
		local rim = S.part({ size = Vector3.new(5.2, 6.2, 0.3), cf = S.face(base + UP * 4, d) * CFrame.new(0, 0, 0.3), color = GOLD, mat = "Metal", life = T })
		local L = { b = {}, l = {} }
		for i = 1, #BODY do
			L.b[i] = S.part({ size = BODY[i][1], color = (i == 4) and GOLD or cL, neon = i == 4, shape = BODY[i][3], life = T })
		end
		for i = 1, 4 do
			L.l[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.45), color = cL, life = T })
		end
		-- sullo stemma il leone guarda di lato, schiacciato contro lo scudo
		local home = CFrame.lookAt(base + UP * 1.3 - d * 0.35, base + UP * 1.3 - d * 0.35 + side)
		lionPose(L, home, 0, 0)
		S.fx("spawn", { c = c, pos = base, r = 3 })
		S.say(shield, "IN GUARDIA!", GOLD, 0.8)
		local st = { cf = home, swing = 0, crouch = 0, walk = false }
		S.loop(function(dt, t)
			if not L.b[1].Parent then
				return false
			end
			if st.walk then
				st.swing = math.sin(t * 16) * 0.5
			end
			lionPose(L, st.cf, st.swing, st.crouch)
			return true
		end, T)
		G.after(0.35, function()
			if not (u.alive and L.b[1].Parent) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
			local dd = G.flatDir(base, P)
			if dd.Magnitude < 0.1 then
				dd = d
			end
			local sd = Vector3.new(-dd.Z, 0, dd.X)
			local stop = P - dd * 3.2
			S.warn(P, 4.5, 1.25, c)
			S.show("label", base + UP * 7, { tx = "ROAR?", c = GOLD, size = 0.8 })
			local from = st.cf.Position
			st.walk = true
			local face = CFrame.lookAt(Vector3.new(), sd)
			S.anim(0.65, function(a)
				local p = from:Lerp(stop, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.6
				p = Vector3.new(p.X, S.ground(p).Y + math.abs(math.sin(a * math.pi * 3)) * 0.6, p.Z)
				st.cf = CFrame.new(p) * face
			end, function()
				st.walk = false
				st.swing = 0
				local p0 = st.cf.Position
				S.say(p0 + UP * 6, "...PIATTO!", GOLD, 0.6)
				-- si gira verso il nemico: di profilo era un leone, di fronte e' un foglio
				S.anim(0.25, function(a)
					st.cf = CFrame.new(p0) * CFrame.lookAt(Vector3.new(), sd:Lerp(dd, a).Unit)
					st.crouch = 0.6 * a
				end)
			end)
			G.after(1.0, function()
				if not (u.alive and L.b[1].Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ROOOAAAR!", c = c, size = 1.3 })
				local p0 = st.cf.Position
				st.crouch = 0
				S.anim(0.25, function(a)
					local p = p0:Lerp(P, a) + UP * (4 * a * (1 - a) * 3)
					st.cf = CFrame.new(p) * CFrame.lookAt(Vector3.new(), dd)
				end)
			end, "scudo fiamme balzo")
			G.after(1.27, function()
				if not u.alive then
					return
				end
				S.fx("boom", { c = c, pos = P + UP, r = 4.5 })
				S.show("smoke", P + UP, { c = c, n = 5 })
				S.hit(u, P, 4.5, 10 * k, { knock = 18, up = 10, burn = 2, fx = item.fx, bag = bag })
			end, "scudo fiamme colpo")
			G.after(1.65, function()
				if not L.b[1].Parent then
					return
				end
				local p0 = st.cf.Position
				S.anim(0.45, function(a)
					local p = p0:Lerp(home.Position, a) + UP * (4 * a * (1 - a) * 4)
					st.cf = CFrame.new(p) * CFrame.lookAt(Vector3.new(), side)
				end, function()
					if shield.Parent then
						S.say(shield, "CLANG!", GOLD, 0.6)
						S.flash(shield.Position, c, 4)
					end
				end)
			end, "scudo fiamme ritorno")
		end, "scudo fiamme leone")
		G.after(T - 0.5, function()
			for i = 1, #BODY do
				S.fade(L.b[i], 0.4)
			end
			for i = 1, 4 do
				S.fade(L.l[i], 0.4)
			end
			S.fade(shield, 0.4)
			S.fade(rim, 0.4)
		end, "scudo fiamme fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				crest(ps, item)
			end, "scudo di fiamme")
		end,
	}
end
