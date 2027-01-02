-- TZATZIKI (stella T, aura): la salsa fresca allo yogurt che rallenta chi ti sta vicino resta. In piu' sotto
-- il nemico si allarga una pozza di tzatziki bianca e cremosa, coi puntini verdi di cetriolo grattugiato e
-- aneto: "CREMOSO..." e lui ci resta impantanato (il cerchio e' l'avviso). Poi da dietro arriva una PITA
-- gigante a triangolo che scende di punta come per fare la scarpetta: "INZUPPA!", passa dritta nella pozza,
-- lo raccoglie e lo fa saltare via con uno spruzzo di crema. Alla fine: "FRESCO FRESCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(248, 248, 240)
	local GREEN = Color3.fromRGB(120, 190, 90)
	local PITA = Color3.fromRGB(225, 185, 120)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NSP = 6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CREAM
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.6
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = cC, mat = "Sand", life = L, cf = CFrame.new(P + UP * 0.1) * ROT })
		local specks = {}
		for i = 1, NSP do
			specks[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.15, 0.35), color = cG, transp = 1, life = L })
		end
		local pita = S.part({ shape = "Wedge", size = Vector3.new(0.45, 4.2, 3.4), color = PITA, mat = "Sand", transp = 1, life = L })
		-- r = raggio della pozza, pa = avanzamento della pita (0..1, nil = non c'e' ancora)
		local st = { r = 0.25, pa = nil }
		local A = P - d * 9 + UP * 7
		local C = P + d * 8 + UP * 6
		S.loop(function(dt, t)
			if not pool.Parent then
				return false
			end
			pool.Size = Vector3.new(0.2, st.r * 2, st.r * 2)
			for i = 1, NSP do
				local an = i * math.pi * 2 / NSP + t * 0.4
				specks[i].Transparency = (st.r > 1.5) and 0 or 1
				specks[i].CFrame = CFrame.new(P + Vector3.new(math.cos(an), 0, math.sin(an)) * st.r * (0.3 + (i % 3) * 0.2) + UP * 0.22)
			end
			if st.pa then
				local a = st.pa
				-- curva: scende dall'alto dietro, tocca la pozza, risale dall'altra parte
				local M = P - UP * 2.5
				local p = A:Lerp(M, a):Lerp(M:Lerp(C, a), a)
				local pitch = -0.9 + a * 1.6
				pita.Transparency = 0
				pita.CFrame = S.face(p, d) * CFrame.Angles(pitch, 0, 0)
			end
			return true
		end, L)
		S.show("bubble", u, { tx = "UN PO' DI TZATZIKI?", c = cC })
		S.anim(0.45, function(a)
			st.r = 0.25 + 3.4 * S.ease.out(a)
		end)
		S.warn(P, 3.6, 0.8, c)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "CREMOSO...", cC, 0.7)
				local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 0.9, 1, u)
				end
			end },
			{ 0.85, function()
				S.warn(P, 4, 0.75, c)
				S.say(A, "ARRIVA LA PITA!", PITA, 0.6)
				st.pa = 0
				S.anim(0.75, function(a)
					st.pa = a
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "INZUPPA!", c = PITA, size = 1.3 })
				S.show("props", P + UP, { c = cC, c2 = cG, n = 12, mode = "ball", size = 0.5 })
				S.fx("pop", { c = cC, pos = P + UP, r = 3.5 })
				S.hit(u, P, 4, 8 * k, { knock = 16, up = 22, fx = item.fx, bag = bag })
			end },
			{ 1.7, function()
				S.say(P + UP * 5, "FRESCO FRESCO!", cG, 0.7)
				S.show("sparkle", P + UP * 2, { c = cG, n = 10 })
				S.anim(0.5, function(a)
					st.r = 3.65 * (1 - a) + 0.1
				end)
			end },
			{ 2.2, function()
				S.fade(pool, 0.3)
				S.fade(pita, 0.3)
				for i = 1, NSP do
					S.fade(specks[i], 0.3)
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
			G.after(0.15, function()
				go(ps, item)
			end, "tzatziki")
		end,
	}
end
