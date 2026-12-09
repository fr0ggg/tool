-- ASSE DI LEGNO (stella Q, melee): il giro con l'asse in spalla che colpisce tutti resta. Al primo colpo e
-- poi ogni quattro, per terra davanti al nemico compare una seconda asse appoggiata in bilico su un mattone,
-- con la punta proprio sotto i suoi piedi: "OCCHIO ALL'ASSE...". Dal cielo cade un mattone sull'altra
-- punta (il cerchio e' l'avviso) e "TOC!": l'asse scatta su e gli da' una botta da cartone animato che lo
-- fa saltare, con le stelline attorno. Poi l'asse fa una capriola in aria e torna da te: "IN SPALLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local BRICK = Color3.fromRGB(180, 70, 50)
	local LEN = 11

	local function lever(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.asseT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cD = item.colors[2] or Color3.fromRGB(150, 105, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local C = P - d * 5 + UP * 2
		local N = C - d * (LEN / 2)
		local L = 3
		local pivot = S.part({ size = Vector3.new(1.4, 1.9, 0.8), cf = S.face(S.ground(C) + UP * 0.95, d), color = BRICK, life = L })
		local plank = S.part({ size = Vector3.new(1.5, 0.3, LEN), color = cW, mat = "Wood", life = L })
		local grain = S.part({ size = Vector3.new(0.2, 0.32, LEN - 1), color = cD, mat = "Wood", life = L })
		local drop = S.part({ size = Vector3.new(1.6, 0.9, 1), color = BRICK, life = L })
		-- th = inclinazione (negativa: punta del nemico giu'); free = l'asse vola via
		local st = { th = -0.36, free = false, by = 9 }
		S.loop(function(dt, t)
			if not plank.Parent then
				return false
			end
			if not st.free then
				local cf = CFrame.lookAt(C, C + d) * CFrame.Angles(st.th, 0, 0)
				plank.CFrame = cf
				grain.CFrame = cf
			end
			local nearY = (C + d * (-LEN / 2) * math.cos(st.th) - UP * (LEN / 2) * math.sin(st.th)).Y
			drop.CFrame = S.face(Vector3.new(N.X, math.max(nearY + 0.6, C.Y + st.by), N.Z), d)
			return u.alive
		end, L)
		S.say(plank, "OCCHIO ALL'ASSE...", cW, 0.7)
		S.warn(P, 3.2, 0.85, c)
		G.after(0.45, function()
			S.anim(0.35, function(a)
				st.by = 9 * (1 - a * a)
			end)
		end, "asse mattone")
		G.after(0.8, function()
			if not u.alive then
				return
			end
			S.anim(0.1, function(a)
				st.th = -0.36 + 0.72 * a
			end)
			S.show("label", P + UP * 6, { tx = "TOC!", c = cW, size = 1.4 })
			S.show("glyphs", P + UP * 5, { tx = "*", c = c, mode = "spin", n = 5 })
			S.show("props", P + UP, { mode = "cube", c = cD, n = 5, size = 0.3 })
			S.hit(u, P, 3.2, 8 * k, { knock = 10, up = 34, stun = 0.6, fx = item.fx, bag = bag })
		end, "asse toc")
		G.after(1.4, function()
			if not plank.Parent then
				return
			end
			st.free = true
			S.say(plank, "IN SPALLA!", cW, 0.6)
			local from = plank.Position
			local to = u.alive and (G.pos(u) + UP * 2) or from
			S.fly(plank, from, to, 0.6, 8, function()
				S.fade(plank, 0.2)
			end, 2)
			S.fly(grain, from, to, 0.6, 8, function()
				S.fade(grain, 0.2)
			end, 2)
			S.fade(drop, 0.4)
			S.fade(pivot, 0.4)
		end, "asse torna")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.asseT or 0) then
				return
			end
			lever(ps, item, w)
		end,
	}
end
