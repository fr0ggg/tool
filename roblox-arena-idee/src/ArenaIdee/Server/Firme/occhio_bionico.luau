-- OCCHIO BIONICO (stella L, shoot): il laser che trapassa tutti resta. Al primo colpo e poi ogni quattro
-- davanti al nemico si piazza un OCCHIONE a bulloni con le palpebre a saracinesca, e sopra la testa del nemico
-- spunta un occhio fantasma che lo fissa: GARA DI SGUARDI! "CHI SBATTE PERDE!". L'occhio fantasma trema e
-- lacrima, la striscia per terra si accende... e sbatte: "HAI SBATTUTO!". L'occhione spara tre raggi che
-- passano dritti attraverso il nemico, poi fa l'occhiolino: "VINTO IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local STEEL = Color3.fromRGB(150, 160, 175)
	local IRIS = Color3.fromRGB(255, 70, 90)
	local TEAR = Color3.fromRGB(120, 200, 255)

	local function stare(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		w.sguardoT = G.now() + 3.6
		local k = S.mul(item)
		local cI = item.colors[1] or IRIS
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cI)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local E = P - d * 7 + UP * 3.5
		local ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = WHITE, life = L })
		local iris = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = cI, neon = true, life = L })
		local pupil = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 0.9, 0.9), color = Color3.fromRGB(20, 20, 25), life = L })
		local lidT = S.part({ size = Vector3.new(4.4, 2.2, 4.4), color = cS, mat = "Metal", life = L })
		local lidB = S.part({ size = Vector3.new(4.4, 2.2, 4.4), color = cS, mat = "Metal", life = L })
		local ghost = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = WHITE, transp = 0.35, life = L })
		local gPup = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(40, 40, 60), transp = 0.2, life = L })
		local gLid = S.part({ size = Vector3.new(2.6, 1.3, 2.6), color = Color3.fromRGB(200, 170, 230), transp = 0.3, life = L })
		-- open = palpebre aperte (0..1), gBlink = palpebra del fantasma (0 aperta, 1 chiusa)
		local st = { pos = G.pos(u) + UP * 3, open = 0, wink = 0, jit = 0, gBlink = 0 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d)
			ball.CFrame = cf
			iris.CFrame = cf * CFrame.new(0, 0, -1.85) * CFrame.Angles(0, math.pi / 2, 0)
			pupil.CFrame = cf * CFrame.new(0, 0, -1.95) * CFrame.Angles(0, math.pi / 2, 0)
			local gap = 1.1 + 1.0 * st.open
			lidT.CFrame = cf * CFrame.new(0, gap + 0.2 - st.wink * 2.2, 0)
			lidB.CFrame = cf * CFrame.new(0, -gap - 0.2, 0)
			local g = P + UP * 6.5 + Vector3.new(math.sin(t * 40) * st.jit, 0, math.cos(t * 33) * st.jit)
			local gcf = CFrame.lookAt(g, g - d)
			ghost.CFrame = gcf
			gPup.CFrame = gcf * CFrame.new(0, 0, -0.9)
			gLid.CFrame = gcf * CFrame.new(0, 1.9 - st.gBlink * 1.4, 0)
			return true
		end, L)
		local from = st.pos
		S.anim(0.3, function(a)
			st.pos = from:Lerp(E, S.ease.out(a))
			st.open = a
		end)
		S.show("label", P + UP * 10, { tx = "GARA DI SGUARDI!", c = c, size = 1 })
		local strip
		S.seq({
			{ 0.35, function()
				S.say(ball, "CHI SBATTE PERDE!", c, 1)
				S.anim(1.0, function(a)
					st.jit = 0.35 * a
				end)
			end },
			{ 0.7, function()
				S.show("props", P + UP * 6, { c = TEAR, n = 3, mode = "ball", dur = 0.6 })
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				P = S.ground(e.alive and G.pos(e) or P)
				local a = S.ground(E)
				local b = P + d * 10
				strip = S.part({ size = Vector3.new(2.5, 0.1, (b - a).Magnitude), color = c, neon = true, transp = 0.6, cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1), life = 1.6 })
				S.warn(P, 3, 0.85, c)
				S.show("props", P + UP * 6, { c = TEAR, n = 4, mode = "ball", dur = 0.6 })
			end },
			{ 1.35, function()
				st.jit = 0
				S.anim(0.15, function(a)
					st.gBlink = math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 9, { tx = "HAI SBATTUTO!", c = Color3.fromRGB(255, 220, 80), size = 1.1 })
			end },
		})
		for i = 1, 3 do
			S.seq({ { 1.6 + (i - 1) * 0.2, function()
				if not (u.alive and ball.Parent) then
					return
				end
				local a = E + d * 2
				local b = P + d * 10 + UP * 2.5
				S.fx("line", { big = i == 3, c = c, from = a, to = b, w = (i == 3) and 1.2 or 0.6 })
				S.fx("beamhit", { c = c, pos = P + UP * 2.5 })
				S.line(u, a, b, 1.6, ((i == 3) and 6 or 4) * k, { knock = (i == 3) and 25 or 4, stun = (i == 3) and 0.4 or nil, fx = item.fx, bag = w })
			end } })
		end
		S.seq({
			{ 2.3, function()
				if strip then
					S.fade(strip, 0.2)
				end
				S.anim(0.2, function(a)
					st.wink = math.sin(a * math.pi)
				end)
				S.say(ball, "VINTO IO!", c, 0.8)
				S.fade(ghost, 0.3)
				S.fade(gPup, 0.3)
				S.fade(gLid, 0.3)
			end },
			{ 2.8, function()
				S.anim(0.25, function(a)
					st.open = 1 - a
				end)
				for _, p in ipairs({ ball, iris, pupil, lidT, lidB }) do
					S.fade(p, 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.sguardoT or 0) then
				return
			end
			stare(ps, item, w)
		end,
	}
end
