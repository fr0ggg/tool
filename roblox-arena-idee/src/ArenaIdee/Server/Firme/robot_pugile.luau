-- ROBOT PUGILE (stella S, melee): l'uno-due-tre a pistone resta. Al primo colpo e poi ogni quattro fai
-- l'ALLENAMENTO CON L'OMBRA: la tua ombra si stacca da terra, scivola fino al nemico e si alza in piedi come
-- un robottino di cartone scuro con i guantoni rossi su due molle. "PIM!", "PAM!": due diretti a molla (il
-- cerchio avvisa). Poi carica il destro, la molla si schiaccia tutta tremando, "CARICO... CARICO..." e
-- "BOIOIOING!": il montante lo spara in alto. L'ombra si risdraia per terra e torna da te: "AL MIO POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(25, 25, 40)
	local RED = Color3.fromRGB(220, 40, 45)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function shadowBox(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.anT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Q = P - d * 3.2
		local L = 3.4
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = SHADOW, transp = 0.3, life = L })
		local body = S.part({ size = Vector3.new(1.8, 2.6, 0.3), color = SHADOW, transp = 0.25, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SHADOW, transp = 0.25, life = L })
		local gl, sp = {}, {}
		for i = 1, 2 do
			gl[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cR, transp = 1, life = L })
			sp[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = STEEL, mat = "Metal", transp = 1, life = L })
		end
		local st = { pos = S.ground(G.pos(u)), h = 0, ext = { 0, 0 }, up = { 0, 0 }, wob = 0, t = 0 }
		S.loop(function(dt)
			if not body.Parent then
				return false
			end
			st.t = st.t + dt
			local F = S.face(st.pos, d)
			disc.CFrame = F * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local h = st.h
			body.Size = Vector3.new(1.8, math.max(0.05, 2.6 * h), 0.3)
			body.CFrame = F * CFrame.new(0, 0.2 + 1.3 * h, 0)
			head.CFrame = F * CFrame.new(0, 0.2 + 3.2 * h, 0)
			head.Transparency = (h > 0.1) and 0.25 or 1
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local sh = F * CFrame.new(s * 1.1, 2.4 * h, 0)
				local wob = (i == 2) and math.sin(st.t * 40) * st.wob or 0
				local reach = 0.8 + st.ext[i] * 3 + wob
				local g = (sh * CFrame.new(0, st.up[i] * 2, -reach)).Position
				gl[i].CFrame = CFrame.new(g)
				gl[i].Transparency = (h > 0.5) and 0 or 1
				local a = sh.Position
				local len = math.max(0.2, (g - a).Magnitude)
				sp[i].Size = Vector3.new(0.25, 0.25, len)
				sp[i].CFrame = CFrame.lookAt((a + g) / 2, g)
				sp[i].Transparency = (h > 0.5) and 0 or 1
			end
			return true
		end, L)
		S.show("bubble", u.model or disc, { tx = "ALLENAMENTO CON L'OMBRA!", c = c, dur = 1 })
		local from = st.pos
		S.anim(0.35, function(a)
			st.pos = from:Lerp(Q, S.ease.out(a))
		end, function()
			S.anim(0.25, function(a)
				st.h = S.ease.back(a)
			end)
		end)
		S.warn(P, 3, 0.6, c)
		local function jab(t0, i, tx)
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.anim(0.24, function(a)
					st.ext[i] = math.sin(a * math.pi)
				end)
				G.after(0.1, function()
					if u.alive and w.item == item then
						S.show("label", P + UP * 5, { tx = tx, c = cR, size = 0.8 })
						S.hit(u, P, 3, 2 * k, { knock = 5, fx = item.fx, bag = bag })
					end
				end, "pugile diretto")
			end, "pugile jab")
		end
		jab(0.95, 1, "PIM!")
		G.after(0.8, function()
			S.warn(P, 3, 0.55, c)
		end, "pugile avviso2")
		jab(1.35, 2, "PAM!")
		S.seq({
			{ 1.65, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.say(head, "CARICO... CARICO...", cR, 0.7)
				S.warn(P, 3.6, 0.75, cR)
				st.wob = 0.15
				S.anim(0.6, function(a)
					st.ext[2] = -0.25 * a
					st.up[2] = -0.3 * a
				end)
			end },
			{ 2.4, function()
				if not (u.alive and w.item == item) then
					return
				end
				st.wob = 0
				S.anim(0.15, function(a)
					st.ext[2] = -0.25 + 1.25 * a
					st.up[2] = -0.3 + 1.6 * a
				end, function()
					st.wob = 0.6
					S.show("label", P + UP * 7, { tx = "BOIOIOING!", c = c, size = 1.3 })
					S.show("glyphs", P + UP * 4, { tx = "*", c = Color3.fromRGB(255, 240, 120), n = 8, r = 2, dur = 0.8, mode = "orbit" })
					S.hit(u, P, 3.6, 7 * k, { knock = 10, up = 26, stun = 0.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.85, function()
				st.wob = 0
				S.say(head, "AL MIO POSTO!", c, 0.6)
				S.anim(0.25, function(a)
					st.h = 1 - a
				end, function()
					local q = st.pos
					S.anim(0.3, function(a)
						if u.alive then
							st.pos = q:Lerp(S.ground(G.pos(u)), a)
						end
					end, function()
						S.fade(disc, 0.2)
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			shadowBox(ps, item, w)
		end,
	}
end
