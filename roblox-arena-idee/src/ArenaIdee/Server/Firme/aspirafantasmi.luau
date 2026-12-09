-- ASPIRAFANTASMI (stella I, force): il risucchio a cono resta. Al primo colpo e poi ogni tre, dal nemico
-- salta fuori il suo fantasmino della paura ("UUUH!") e l'aspiratore lo tira dentro la boccia di vetro
-- che hai sulla schiena. La boccia si accende come una LANTERNA MAGICA, "CLIC!": un fascio di luce verde
-- disegna per terra davanti a te l'ombra di un fantasmone (il cerchio e' l'avviso), e il risucchio ci
-- trascina sopra il nemico. L'ombra si alza in piedi tutta d'un colpo e balza in avanti: "BU!", e lui
-- vola via spaventato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 255, 140)
	local GHOST = Color3.fromRGB(245, 250, 255)
	local EYE = Color3.fromRGB(20, 20, 30)
	local SHADOW = Color3.fromRGB(25, 45, 35)

	local function catch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GREEN)
		local P = S.ground(G.pos(e))
		local L = 2.8
		local st = { tank = 1.3 }
		local tank = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, mat = "Glass", transp = 0.4, life = L })
		local ghost = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.8, 1.6), color = GHOST, neon = true, transp = 0.2, life = L })
		local beam = S.part({ size = Vector3.new(0.6, 0.6, 1), color = c, neon = true, transp = 1, life = L })
		local shade = S.part({ shape = "Ball", size = Vector3.new(5, 0.2, 6), color = SHADOW, transp = 1, life = L })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.9, 0.3, 1.2), color = c, neon = true, transp = 1, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.9, 0.3, 1.2), color = c, neon = true, transp = 1, life = L }),
		}
		local function back()
			return u.root.Position - u.root.CFrame.LookVector * (0.8 + st.tank / 2) + UP * 1
		end
		local function nozzle()
			return u.root.Position + u.root.CFrame.LookVector * 2.2 + UP * 0.6
		end
		ghost.CFrame = CFrame.new(P + UP * 3)
		-- lamp: la lanterna magica accesa, l'ombra segue te (e il risucchio ci porta sopra il nemico)
		local function shadowAt()
			return S.ground(G.pos(u)) + st.d * 4
		end
		S.loop(function()
			if not (tank.Parent and u.alive and u.root) then
				return false
			end
			tank.Size = Vector3.new(st.tank, st.tank, st.tank)
			tank.CFrame = CFrame.new(back())
			if st.lamp then
				local Q = shadowAt()
				local s = st.lamp
				local cf = S.face(Q + UP * 0.12, st.d)
				shade.Size = Vector3.new(5, 0.2, 6) * s
				shade.CFrame = cf
				eyes[1].CFrame = cf * CFrame.new(-0.9 * s, 0.1, -1.2 * s)
				eyes[2].CFrame = cf * CFrame.new(0.9 * s, 0.1, -1.2 * s)
				local from = back()
				local to = Q + UP * 0.1
				beam.Size = Vector3.new(0.6, 0.6, math.max(0.2, (to - from).Magnitude))
				beam.CFrame = CFrame.lookAt((from + to) / 2, to)
			end
			return true
		end, L)
		S.say(P + UP * 6, "UUUH!", GHOST, 0.6)
		S.warn(P, 3, 0.6, c)
		S.seq({
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = w })
				local from = P + UP * 3
				S.anim(0.4, function(a)
					if u.alive and u.root and ghost.Parent then
						local p = from:Lerp(nozzle(), a * a) + UP * math.sin(a * 12) * 0.6
						ghost.Size = Vector3.new(1.6, 1.8, 1.6) * (1 - a * 0.7)
						ghost.CFrame = CFrame.new(p)
					end
				end, function()
					ghost.Transparency = 1
					S.anim(0.25, function(a)
						st.tank = 1.3 + 0.8 * S.ease.back(a)
					end)
				end)
			end },
			{ 1.05, function()
				if not (u.alive and u.root) then
					return
				end
				-- la lanterna magica: il fascio e l'ombra del fantasmone per terra
				local en = S.enemy(u, 40)
				local d = G.flatDir(G.pos(u), en and G.pos(en) or P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				st.d = d
				tank.Material = Enum.Material.Neon
				S.show("label", back() + UP * 2, { tx = "CLIC!", c = c, size = 0.8 })
				beam.Transparency = 0.6
				shade.Transparency = 0.25
				eyes[1].Transparency = 0
				eyes[2].Transparency = 0
				S.anim(0.35, function(a)
					st.lamp = 0.3 + 0.7 * S.ease.back(a)
				end)
				S.warn(shadowAt(), 5, 0.75, c)
			end },
			{ 1.8, function()
				if not (st.lamp and u.alive) then
					return
				end
				st.lamp = nil
				S.fade(beam, 0.2)
				local d = st.d
				local Q = shadowAt()
				-- l'ombra si alza in piedi e balza in avanti
				local seen = {}
				local prev = Q - d * 5 + UP * 2
				S.anim(0.25, function(a)
					local cf = S.face(Q + UP * 3 * a + d * (5 * a - 2), d) * CFrame.Angles(math.pi / 2 * a, 0, 0)
					shade.CFrame = cf
					eyes[1].CFrame = cf * CFrame.new(-0.9, 0.3, -1.2)
					eyes[2].CFrame = cf * CFrame.new(0.9, 0.3, -1.2)
					local p = Q + d * (10 * a - 5) + UP * 2
					if u.alive then
						local hit = S.sweep(u, prev, p, 3, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = w }, seen)
						for j = 1, #hit do
							S.status(hit[j], "confuse", 1, 1, u)
						end
					end
					prev = p
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 7, { tx = "BU!", c = GHOST, size = 1.5 })
					st.tank = 1.3
					tank.Material = Enum.Material.Glass
					S.fade(shade, 0.4)
					S.fade(eyes[1], 0.4)
					S.fade(eyes[2], 0.4)
				end)
			end },
			{ 2.5, function()
				S.fade(tank, 0.3)
				S.remove(ghost)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.ghostBusy or 0) then
				return
			end
			w.ghostBusy = G.now() + 2.6
			catch(ps, item, w)
		end,
	}
end
