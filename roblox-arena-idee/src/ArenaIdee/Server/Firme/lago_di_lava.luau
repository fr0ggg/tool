-- LAGO DI LAVA (stella M, trappola): sotto i piedi del nemico si apre un laghetto di lava che sfrigola
-- (cerchio d'avviso). Poi dal cielo arriva un CUBETTO DI GHIACCIO gigante con due occhietti, "CHE CALDO
-- QUAGGIU'?", che gli piomba addosso: "PLUF!". Il cubetto affonda nella lava, si scioglie tra nuvole di vapore
-- ("MI SCIOLGOOO!") e il vapore intrappolato scoppia tutto insieme: "FSSSBOOM!", il nemico vola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 100, 20)
	local CRUST = Color3.fromRGB(50, 35, 35)
	local ICE = Color3.fromRGB(190, 235, 255)
	local STEAM = Color3.fromRGB(240, 245, 250)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cL = G.fxColor(item.fx, item.colors[1] or LAVA)
			local cI = item.colors[3] or ICE
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.8
				local crust = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = CRUST, mat = "Basalt", life = L, cf = CFrame.new(E + UP * 0.1) * VERT })
				local lake = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1, 1), color = cL, neon = true, life = L, cf = CFrame.new(E + UP * 0.15) * VERT })
				S.anim(0.5, function(a)
					crust.Size = Vector3.new(0.3, 12 * a, 12 * a)
					lake.Size = Vector3.new(0.35, 10 * a, 10 * a)
				end)
				S.warn(E, 5, 0.8, cL)
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", E + UP * 6, { tx = "SFRIGOLA!", c = cL, size = 1 })
					S.show("smoke", E + UP, { c = cL, n = 4, r = 4 })
					S.hit(u, E, 5, 5 * k, { knock = 2, burn = 1.5, fx = item.fx, bag = rec })
				end, "lago sfrigola")
				-- il cubetto di ghiaccio
				local cube, eyes = nil, {}
				local st = { P = E + UP * 16, s = 5, melt = 0 }
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					cube = S.part({ size = Vector3.new(5, 5, 5), color = cI, mat = "Ice", transp = 0.25, life = L - 0.9 })
					for i = 1, 2 do
						eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(30, 40, 60), life = L - 0.9 })
					end
					local look = G.flatDir(E, G.pos(u))
					if look.Magnitude < 0.1 then
						look = -dir
					end
					local rt = Vector3.new(-look.Z, 0, look.X)
					S.loop(function(dt, t)
						if not cube.Parent then
							return false
						end
						local s = st.s
						local wob = st.melt * 0.15 * math.sin(t * 25)
						cube.Size = Vector3.new(s, s, s)
						cube.CFrame = CFrame.lookAt(st.P, st.P + look) * CFrame.Angles(0, wob, wob)
						for i = 1, 2 do
							eyes[i].CFrame = CFrame.new(st.P + look * (s / 2) + UP * (s * 0.15) + rt * (s * 0.2) * ((i == 1) and 1 or -1))
						end
						return true
					end, L - 0.9)
					S.say(cube, "CHE CALDO QUAGGIU'?", cI, 0.7)
					local T = S.ground(e and e.alive and G.pos(e) or E)
					S.warn(T, 3.5, 0.6, cI)
					local p0 = st.P
					S.anim(0.6, function(a)
						st.P = p0:Lerp(T + UP * 2.5, a * a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 7, { tx = "PLUF!", c = cI, size = 1.1 })
						S.fx("pop", { c = cL, pos = T + UP, r = 4 })
						S.hit(u, T, 3.5, 6 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = rec })
						st.P = Vector3.new(E.X, st.P.Y, E.Z)
					end)
				end, "lago cubetto")
				G.after(1.6, function()
					if not (S.alive(rec) and u.alive and cube) then
						return
					end
					S.say(E + UP * 7, "MI SCIOLGOOO!", cI, 0.9)
					S.warn(E, 5, 0.85, STEAM)
					local p0 = st.P
					S.anim(0.8, function(a)
						st.melt = a
						st.s = 5 * (1 - 0.7 * a)
						st.P = p0 - UP * (2 * a)
						if lake.Parent then
							lake.Color = cL:Lerp(CRUST, a * 0.6)
						end
					end)
					S.show("smoke", E + UP * 2, { c = STEAM, n = 8, r = 3 })
				end, "lago scioglie")
				G.after(2.45, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					if cube then
						S.fade(cube, 0.1)
						S.fade(eyes[1], 0.1)
						S.fade(eyes[2], 0.1)
					end
					S.show("label", E + UP * 8, { tx = "FSSSBOOM!", c = STEAM, size = 1.4 })
					S.fx("nova", { c = STEAM, pos = E, r = 5 })
					S.fx("geyser", { c = STEAM, pos = E, r = 5 })
					S.shake(E, 0.6)
					S.hit(u, E, 5, 7 * k, { knock = 18, up = 18, burn = 1, fx = item.fx, bag = rec })
				end, "lago vapore")
				G.after(3.3, function()
					S.fade(lake, 0.4)
					S.fade(crust, 0.4)
				end, "lago via")
			end, "lago_di_lava")
		end,
	}
end
