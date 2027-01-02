-- ERBA CIPOLLINA (stella S, shoot): gli stecchini verdi a raffica restano. Al primo tiro e poi ogni quattro
-- accanto al nemico spunta un gambo di erba cipollina GIGANTE, vuoto dentro come una cannuccia, con il suo
-- pompon lilla in cima. Prima aspira: "SLUUURP!", e tira il nemico verso la bocca del tubo (il cerchio e'
-- l'avviso), con i cerchietti d'aria che gli volano dentro. Poi si gonfia tutto e soffia al contrario:
-- "PFFFT!", una ventata che lo spara via confuso, e il tubo fischia contento: "FIUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 160, 70)
	local LILAC = Color3.fromRGB(185, 140, 220)
	local HOLE = Color3.fromRGB(30, 55, 30)
	local NR = 5
	local TL = 7

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.cipollinaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = P + side * 3 + UP * 2.5
		local MG = S.ground(P + side * 2)
		local HC = S.ground(P + side * 3.5)
		local ax = (side + UP * 0.7).Unit
		local L = 3.2
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(TL, 1.6, 1.6), color = cG, life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2, 1.2), color = HOLE, life = L })
		local pom = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cL, mat = "Fabric", life = L })
		local rings = {}
		for i = 1, NR do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = Color3.fromRGB(220, 245, 220), transp = 1, life = L })
		end
		-- y = quanto e' spuntato, suck = aspira (cerchi verso la bocca), puff = gonfiore
		local st = { y = 0, suck = 0, puff = 0 }
		S.loop(function(dt, t)
			if not tube.Parent then
				return false
			end
			local off = -UP * 9 * (1 - st.y)
			local m = M + off
			local wob = 1.6 + st.puff * 0.9 + math.sin(t * 30) * 0.12 * st.suck
			local cf = CFrame.lookAt(m + ax * TL / 2, m + ax * TL) * CFrame.Angles(0, math.pi / 2, 0)
			tube.CFrame = cf
			tube.Size = Vector3.new(TL, wob, wob)
			hole.CFrame = CFrame.lookAt(m, m + ax) * CFrame.Angles(0, math.pi / 2, 0)
			pom.CFrame = CFrame.new(m + ax * (TL + 0.8)) * CFrame.Angles(0, t * 2, 0)
			for i = 1, NR do
				local f = (t * 1.6 + i / NR) % 1
				local p = (P + UP * 3 - side * 2):Lerp(m, f)
				rings[i].CFrame = CFrame.lookAt(p, m) * CFrame.Angles(0, math.pi / 2, 0)
				local s = 2.4 - f * 1.6
				rings[i].Size = Vector3.new(0.15, s, s)
				rings[i].Transparency = 1 - 0.6 * st.suck
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = S.ease.back(a)
		end)
		S.warn(HC, 4.5, 1.6, c)
		S.seq({
			{ 0.35, function()
				S.say(pom, "SLUUURP!", cG, 0.9)
				st.suck = 1
			end },
		})
		-- tre risucchi: tirano verso la bocca del tubo (nessun danno)
		for j = 1, 3 do
			S.seq({
				{ 0.4 + j * 0.25, function()
					if not u.alive then
						return
					end
					local list = S.targets(u.team, MG, 10)
					for i = 1, #list do
						local t = list[i].u
						G.knock(t, G.flatDir(G.pos(t), MG) * 14 + UP * 3)
					end
				end },
			})
		end
		S.seq({
			{ 1.2, function()
				st.suck = 0
				S.say(tube, "...", cG, 0.4)
				S.anim(0.4, function(a)
					st.puff = S.ease.out(a)
				end)
			end },
			{ 1.6, function()
				st.puff = 0
				if not u.alive then
					return
				end
				S.show("label", M + UP * 3, { tx = "PFFFT!", c = cL, size = 1.2 })
				S.fx("cone", { c = cG, dir = -side, from = M, range = 9 })
				S.show("ring", MG + UP, { c = cG, r = 6 })
				S.hit(u, HC, 4.5, 8 * k, { knock = 34, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				S.say(pom, "FIUUU!", cL, 0.7)
				S.show("glyphs", M + UP * 2, { tx = "~", c = cL, n = 4, mode = "rise" })
				S.anim(0.6, function(a)
					st.y = 1 - a * a
				end)
			end },
			{ 2.7, function()
				S.fade(tube, 0.25)
				S.fade(hole, 0.25)
				S.fade(pom, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cipollinaT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
