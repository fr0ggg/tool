-- CLARINETTO (stella L, shoot): le bolle sonore che stordiscono restano. Al primo colpo e poi ogni cinque
-- cinque bollicine volano sul nemico e si fondono in una BOLLONA che lo chiude dentro e lo fa galleggiare.
-- Accanto a te un clarinetto gigante attacca la scala, "DO... RE...", ma sul "MI?" gli scappa la STECCA:
-- "QUIIIIK!", una nota cosi' stridula che la bollona va in mille pezzi e chi c'era dentro resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EBONY = Color3.fromRGB(35, 35, 40)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local SOAP = Color3.fromRGB(190, 230, 255)

	local function squeak(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.clarBusy = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cE = item.colors[1] or EBONY
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, SOAP)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		-- il clarinetto: canna nera, campana, anelli d'argento
		local W = S.ground(G.pos(u) - side * 3.5) + UP * 5
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.8, 0.8), color = cE, life = L })
		local bellC = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.8, 1.8), color = cE, life = L })
		local keys = {}
		for i = 1, 3 do
			keys[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1, 1), color = cS, mat = "Metal", life = L })
		end
		local P = S.ground(G.pos(e))
		local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, transp = 0.65, mat = "Glass", life = L })
		local st = { r = 0.5, tilt = 0.5, follow = false }
		S.loop(function(dt, t)
			if not tube.Parent then
				return false
			end
			local cf = CFrame.lookAt(W, W + d) * CFrame.Angles(-0.5 - st.tilt * math.sin(t * 7) * 0.1, 0, 0)
			tube.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			bellC.CFrame = cf * CFrame.new(0, -3.8, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				keys[i].CFrame = cf * CFrame.new(0, -2 + i * 1.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			if bub.Parent then
				if st.follow and e.alive then
					P = S.ground(G.pos(e))
				end
				bub.Size = Vector3.new(st.r, st.r, st.r)
				bub.CFrame = CFrame.new(P + UP * (2.5 + math.sin(t * 3) * 0.3))
			end
			return t < L
		end, L)
		S.warn(P, 3.5, 0.65, c)
		S.say(tube, "UNA BELLA SCALA!", cS, 0.6)
		for i = 1, 5 do
			local b = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, transp = 0.4, life = 0.8 })
			local a = (i / 5) * math.pi * 2
			local from = P + UP * 2.5 + (side * math.cos(a) + d * math.sin(a)) * 6
			S.fly(b, W, from, 0.3, 2, function()
				S.fly(b, from, P + UP * 2.5, 0.3, 0)
			end)
		end
		S.seq({
			{ 0.65, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.r = 0.5 + 6.5 * S.ease.back(a)
				end)
				S.show("label", P + UP * 7, { tx = "BLOB!", c = c, size = 1 })
				local n = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				if n > 0 and e.alive then
					S.status(e, "lift", 1.6)
					st.follow = true
				end
			end },
			{ 1.0, function()
				S.say(tube, "DO...", cS, 0.35)
				S.show("glyphs", W + UP * 2, { tx = "♪", c = cS, n = 2, mode = "rise" })
			end },
			{ 1.4, function()
				S.say(tube, "RE...", cS, 0.35)
				S.show("glyphs", W + UP * 2, { tx = "♪", c = cS, n = 2, mode = "rise" })
			end },
			{ 1.75, function()
				st.follow = false
				st.tilt = 3
				S.say(tube, "MI?", cS, 0.4)
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				st.tilt = 0.5
				S.show("label", P + UP * 8, { tx = "QUIIIIK!", c = Color3.fromRGB(255, 90, 160), size = 1.5 })
				S.show("props", P + UP * 2.5, { c = c, n = 12, mode = "wedge" })
				S.show("flash", P, { c = Color3.new(1, 1, 1), r = 12 })
				S.remove(bub)
				S.hit(u, P, 4.5, 10 * k, { knock = 12, stun = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.fade(tube, 0.3)
				S.fade(bellC, 0.3)
				for i = 1, 3 do
					S.fade(keys[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.clarBusy or 0) then
				return
			end
			G.after(0.15, function()
				squeak(ps, item, w)
			end, "clarinetto")
		end,
	}
end
