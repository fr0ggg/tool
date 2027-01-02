-- OROLOGIO DA POLSO (stella R, buff): mandi avanti le lancette e corri al doppio, come sempre. In piu'
-- l'orologio ti salta giu' dal polso, vola dal nemico e diventa gigante: il CINTURINO gli si chiude attorno
-- come un braccialetto, "CLIC!" (il cerchio e' l'avviso), e lui resta li' incollato. Sul quadrante suona la
-- "SVEGLIA!" e l'orologio passa in MODALITA' VIBRAZIONE: "BZZZ... BZZZ...", trema sempre piu' forte, finche'
-- "BZZZAAAM!" vibra cosi' tanto che lo scaraventa via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local STRAP = Color3.fromRGB(35, 35, 40)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local RED = Color3.fromRGB(235, 50, 50)
	local NS = 8

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or SILVER
		local c2 = item.colors[2] or STRAP
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local segs = {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.4, 1.3, 1), color = c2, mat = "Fabric", life = L })
		end
		local bezel = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3.6, 3.6), color = c1, mat = "Metal", life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = WHITE, life = L })
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = c1, mat = "Metal", life = L })
		local hh = S.part({ size = Vector3.new(0.25, 0.9, 0.1), color = STRAP, life = L })
		local mh = S.part({ size = Vector3.new(0.18, 1.3, 0.1), color = STRAP, life = L })
		-- centro, raggio del cinturino, vibrazione, velocita' delle lancette
		local st = { pos = G.pos(u) + UP * 1, r = 0.6, vib = 0, spin = 6, red = false }
		S.loop(function(dt, t)
			if not bezel.Parent then
				return false
			end
			local jig = Vector3.new(math.sin(t * 71), math.sin(t * 53) * 0.5, math.cos(t * 67)) * st.vib
			local C = st.pos + jig
			for i = 1, NS do
				local th = -math.pi / 2 + i * 2 * math.pi / (NS + 1)
				local rad = side * math.cos(th) + d * math.sin(th)
				local tan = -side * math.sin(th) + d * math.cos(th)
				local p = C + rad * st.r + UP * 2.5
				segs[i].Size = Vector3.new(0.4, 1.3, math.max(0.2, 2 * math.pi * st.r / (NS + 1) * 1.1))
				segs[i].CFrame = CFrame.lookAt(p, p + tan)
			end
			local fp = C - d * (st.r + 0.3) + UP * 2.5
			local look = CFrame.lookAt(fp, fp - d)
			bezel.CFrame = look * CFrame.Angles(0, math.pi / 2, 0)
			face.CFrame = look * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, math.pi / 2, 0)
			face.Color = (st.red and math.floor(t * 8) % 2 == 0) and RED or WHITE
			crown.CFrame = look * CFrame.new(1.9, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			hh.CFrame = look * CFrame.new(0, 0, -0.45) * CFrame.Angles(0, 0, -t * st.spin * 0.1) * CFrame.new(0, 0.45, 0)
			mh.CFrame = look * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, 0, -t * st.spin) * CFrame.new(0, 0.65, 0)
			return true
		end, L)
		S.say(u.root, "AVANTI VELOCE!", c1, 0.6)
		S.warn(P, 3.6, 0.85, c)
		local from = st.pos
		S.anim(0.55, function(a)
			st.pos = from:Lerp(P, a) + UP * (6 * 4 * a * (1 - a))
			st.r = 0.6 + 4.4 * a
		end)
		S.seq({
			{ 0.55, function()
				S.anim(0.3, function(a)
					st.r = 5 - 2.6 * S.ease.back(a)
				end)
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "CLIC!", c = c1, size = 1.1 })
				local _, list = S.hit(u, P, 3.6, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.5)
				end
			end },
			{ 0.95, function()
				-- il cinturino e' chiuso attorno al nemico: l'orologio lo segue, poi il cerchio resta fermo
				if e.alive and (S.ground(G.pos(e)) - P).Magnitude < 12 then
					P = S.ground(G.pos(e))
					local p0 = st.pos
					S.anim(0.15, function(a)
						st.pos = p0:Lerp(P, a)
					end)
				end
				st.red = true
				st.spin = 30
				S.say(P + UP * 8, "SVEGLIA!", RED, 0.6)
				S.warn(P, 4.2, 0.95, c)
				S.anim(0.9, function(a)
					st.vib = 0.05 + 0.5 * a * a
				end)
			end },
			{ 1.35, function()
				S.say(P + UP * 8, "BZZZ... BZZZ...", c1, 0.6)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BZZZAAAM!", c = RED, size = 1.4 })
				S.fx("pulse", { c = c, pos = P + UP * 1, r = 5 })
				S.shake(P, 0.6)
				S.hit(u, P - d * 1.5, 4.5, 10 * k, { knock = 14, up = 22, fx = item.fx, bag = bag })
				st.vib = 0
				st.red = false
				S.anim(0.3, function(a)
					st.r = 2.4 + 3 * a
				end)
			end },
			{ 2.25, function()
				for _, p in ipairs({ bezel, face, crown, hh, mh }) do
					S.fade(p, 0.3)
				end
				for i = 1, NS do
					S.fade(segs[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "orologio_polso")
		end,
	}
end
