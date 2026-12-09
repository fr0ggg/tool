-- OROLOGIAIO (stella K, aura): gli orologi dei nemici rallentano come sempre. In piu' l'orologiaio da'
-- un'occhiata al nemico con la sua LENTE gigante ("VEDIAMO..."), poi dietro di lui spunta una grossa
-- CHIAVETTA DI CARICA d'ottone che gira a scatti: "CRIC... CRIC... CRIC...", e l'anello d'oro a terra si
-- stringe (l'avviso). "TROPPO CARICO!": la molla scatta, "SBOING!", lui vola via girando come un
-- giocattolo e poi cammina a scatti, tutto confuso, fra rotelline e vitine che saltano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 70)
	local CREAM = Color3.fromRGB(245, 235, 210)
	local GLASS = Color3.fromRGB(200, 230, 255)

	local function wind(ps, item)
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
		local cB = item.colors[1] or BRASS
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local T = 3.4
		-- la lente
		local lensCf = CFrame.lookAt(P + UP * 5 - d * 3, P + UP * 5 - d * 8)
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.6, 4.6), color = cB, mat = "Metal", life = 1.1,
			cf = lensCf * CFrame.Angles(0, math.pi / 2, 0) })
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = GLASS, mat = "Glass", transp = 0.5, life = 1.1,
			cf = lensCf * CFrame.Angles(0, math.pi / 2, 0) })
		S.say(P + UP * 9, "VEDIAMO...", c, 0.8)
		S.show("sparkle", P + UP * 5, { c = GLASS, n = 6 })
		G.after(0.85, function()
			S.fade(rim, 0.25)
			S.fade(lens, 0.25)
		end, "orologiaio lente")
		-- la chiavetta di carica, piantata dietro il nemico
		local st = { ang = 0, out = 1 }
		local shaft = S.part({ size = Vector3.new(0.6, 0.6, 2.4), color = cB, mat = "Metal", life = T })
		local bows = {}
		for i = 1, 2 do
			bows[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = cB, mat = "Metal", life = T })
		end
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = item.colors[2] or CREAM, life = T })
		S.loop(function(dt, t)
			if not shaft.Parent then
				return false
			end
			local base = CFrame.lookAt(P + UP * 3 + d * (1.6 + st.out * 4), P + UP * 3) * CFrame.Angles(0, 0, st.ang)
			shaft.CFrame = base * CFrame.new(0, 0, 1.2)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				bows[i].CFrame = base * CFrame.new(1.1 * s, 0, 2.8) * CFrame.Angles(0, math.pi / 2, 0)
			end
			dot.CFrame = base * CFrame.new(0, 0, 2.8)
			return true
		end, T)
		S.anim(0.4, function(a)
			st.out = 1 - S.ease.back(a)
		end)
		S.warn(P, 3.6, 1.9, c)
		S.show("ring", P + UP * 0.3, { c = c, r = 4, dur = 1.8 })
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.45, function()
				if not u.alive then
					return
				end
				local from = st.ang
				S.anim(0.15, function(a)
					st.ang = from + (math.pi / 2) * a
				end)
				S.show("label", P + UP * (6 + i * 0.6), { tx = "CRIC...", c = c, size = 0.6 + i * 0.1 })
				S.hit(u, P, 3.6, 2 * k, { knock = 1, fx = item.fx, bag = bag })
			end, "orologiaio cric")
		end
		G.after(1.9, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 8, "TROPPO CARICO!", c, 0.7)
			S.show("label", P + UP * 5, { tx = "SBOING!", c = CREAM, size = 1.3 })
			S.show("props", P + UP * 2, { c = cB, n = 10, mode = "cyl" })
			S.fx("pop", { c = c, pos = P + UP * 2, r = 4 })
			local _, list = S.hit(u, P, 3.6, 8 * k, { knock = 18, up = 26, stun = 0.4, fx = item.fx, bag = bag })
			if list then
				for _, o in ipairs(list) do
					S.status(o.u, "confuse", 1.6)
				end
			end
			S.anim(0.6, function(a)
				st.ang = st.ang + a * 2
				st.out = a * 3
			end, function()
				S.fade(shaft, 0.3)
				S.fade(bows[1], 0.3)
				S.fade(bows[2], 0.3)
				S.fade(dot, 0.3)
			end)
		end, "orologiaio sboing")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wind(ps, item)
		end,
	}
end
