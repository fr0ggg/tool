-- VENTO SOLARE (stella L, force): la folata di plasma che brucia e spinge via resta. Al primo colpo e poi
-- ogni quattro, alle tue spalle spunta un soletto che gonfia le guance, e davanti a te si apre una VELA
-- SOLARE: un aquilone d'argento lucido con una sonda dorata al centro. Il sole soffia "FFFUUU!", la vela si
-- tende e a terra si accende la sua corsia fino al nemico (l'avviso). Poi la vela parte spinta dalla luce,
-- travolge chi trova e arriva sul nemico: "CONSEGNA SOLARE!", e lo spedisce via scottato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 170, 40)
	local CHEEK = Color3.fromRGB(255, 110, 90)
	local FOIL = Color3.fromRGB(215, 220, 235)
	local GOLD = Color3.fromRGB(240, 190, 60)

	local function sail(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or SUN
		local c = G.fxColor(item.fx, item.colors[2] or SUN)
		local P = S.ground(G.pos(e))
		local me = S.ground(G.pos(u))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = me + d * 3 + UP * 3
		local B = P + UP * 3
		local L = 2.4
		local C = me - d * 3 + UP * 6
		local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, neon = true, life = L, cf = CFrame.new(C) })
		local side = Vector3.new(-d.Z, 0, d.X)
		local cheeks = {
			S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = CHEEK, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = CHEEK, life = L }),
		}
		local foil = S.part({ size = Vector3.new(4.4, 4.4, 0.12), color = FOIL, mat = "Foil", life = L })
		local probe = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GOLD, mat = "Metal", life = L })
		local st = { pos = A, puff = 0, bulge = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not foil.Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local g = 0.8 + 0.9 * st.puff
				cheeks[i].Size = Vector3.new(g, g, g)
				cheeks[i].CFrame = CFrame.new(C + d * 1.2 + side * (s * 0.9) - UP * 0.4)
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, math.pi / 4 + st.tilt)
			foil.CFrame = cf * CFrame.new(0, 0, -st.bulge)
			probe.CFrame = cf
			return true
		end, L)
		S.say(sun, "FFFUUU!", c, 0.8)
		S.anim(0.4, function(a)
			st.puff = S.ease.out(a)
			st.bulge = 0.6 * a
		end)
		local lane = (B - A)
		S.part({ size = Vector3.new(3, 0.06, lane.Magnitude), color = c, neon = true, transp = 0.55, life = 1.1, cf = CFrame.lookAt(S.ground((A + B) / 2) + UP * 0.06, S.ground(B) + UP * 0.06) })
		S.warn(P, 3.5, 1, c)
		local seen = {}
		G.after(0.6, function()
			if not u.alive then
				return
			end
			st.puff = 0.2
			local last = A
			S.anim(0.45, function(a)
				st.pos = A:Lerp(B, a * a)
				st.tilt = a * 6
				if u.alive then
					S.sweep(u, last, st.pos, 2.4, 3 * k, { knock = 10, fx = item.fx, bag = w }, seen)
				end
				last = st.pos
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CONSEGNA SOLARE!", c = c, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = c, c2 = FOIL, n = 10 })
				S.hit(u, P, 3.5, 8 * k, { knock = 40, up = 10, burn = 1.5, fx = item.fx, bag = w })
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from + d * 8 * a + UP * 3 * a
				end, function()
					S.fade(foil, 0.2)
					S.fade(probe, 0.2)
				end)
				S.say(sun, "AH, CHE SOLLIEVO", c, 0.6)
				S.fade(sun, 0.6)
				S.fade(cheeks[1], 0.6)
				S.fade(cheeks[2], 0.6)
			end)
		end, "vento_solare")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sail(ps, item, w)
		end,
	}
end
