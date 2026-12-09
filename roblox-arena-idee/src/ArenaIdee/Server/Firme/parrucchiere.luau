-- PARRUCCHIERE (stella R, force): il phon a manetta che soffia via resta. Al primo colpo e poi ogni secondo,
-- sotto il nemico sale dal pavimento una POLTRONA DA PARRUCCHIERE (il cerchio e' l'avviso): "PRENDA POSTO!",
-- e lui si ritrova seduto. Gli cala sopra il CASCO che soffia aria fresca, "PIEGA IN CORSO...", mentre la
-- poltrona gira come una giostrina. Poi il parrucchiere pompa il pedale, "SU! SU! SU!", la poltrona sale a
-- scatti e "PIEGA PERFETTA!": lo sbalza via in una nuvola di nastrini colorati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHROME = Color3.fromRGB(200, 205, 215)
	local COOL = Color3.fromRGB(170, 225, 255)

	local function salon(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.poltronaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		-- niente bruciature: il casco soffia aria fresca (si usa item.fx solo se non e' il fuoco di base)
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local cS = item.colors[1] or Color3.fromRGB(255, 120, 170)
		local cB = item.colors[2] or Color3.fromRGB(40, 40, 45)
		local c = G.fxColor(fx, COOL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local base = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4), color = CHROME, mat = "Metal", life = L, cf = CFrame.new(P + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		local pillar = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.8, 0.8), color = CHROME, mat = "Metal", life = L })
		local seat = S.part({ size = Vector3.new(3.2, 0.8, 3), color = cS, mat = "Fabric", life = L })
		local back = S.part({ size = Vector3.new(3.2, 3.4, 0.6), color = cS, mat = "Fabric", life = L })
		local hood = S.part({ shape = "Ball", size = Vector3.new(3.4, 3, 3.4), color = cB, life = L })
		local arm = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.4, 0.4), color = CHROME, mat = "Metal", life = L })
		-- y = salita da terra, lift = altezza del pistone, spin = giro, hood = casco (0 su, 1 giu')
		local st = { y = -4, lift = 0, spin = 0, spd = 0, hood = 0 }
		S.loop(function(dt, t)
			if not seat.Parent then
				return false
			end
			st.spin = st.spin + st.spd * dt
			local h = 1.2 + st.lift
			pillar.Size = Vector3.new(h, 0.8, 0.8)
			pillar.CFrame = CFrame.new(P + UP * (st.y + h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local sp = P + UP * (st.y + h + 0.4)
			local cf = CFrame.lookAt(sp, sp - d) * CFrame.Angles(0, st.spin, 0)
			seat.CFrame = cf
			back.CFrame = cf * CFrame.new(0, 1.7, 1.3)
			local hp = P + UP * (st.y + h + 6 - 2.4 * st.hood)
			hood.CFrame = CFrame.new(hp + d * 0.3)
			arm.CFrame = CFrame.lookAt(hp + d * 2.2, hp + d * 5) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.5, function(a)
			st.y = -4 + 4 * S.ease.back(a)
		end)
		S.say(P + UP * 7, "PRENDA POSTO!", cS, 0.7)
		S.warn(P, 3, 0.7, c)
		S.seq({
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				S.hitOne(u, e, 3 * k, { knock = 0, stun = 1.3, fx = fx, bag = bag })
				S.anim(0.3, function(a)
					st.hood = a
				end)
				st.spd = 5
				S.show("smoke", P + UP * 5, { c = COOL, n = 6 })
				S.say(P + UP * 8, "PIEGA IN CORSO...", COOL, 0.7)
			end },
			{ 1.2, function()
				S.warn(P, 3.6, 0.85, c)
				for i = 1, 3 do
					G.after((i - 1) * 0.25, function()
						if not seat.Parent then
							return
						end
						S.show("label", P + d * -3 + UP * 2, { tx = "SU!", c = CHROME, size = 0.7 })
						local from = st.lift
						S.anim(0.12, function(a)
							st.lift = from + 0.8 * S.ease.out(a)
						end)
					end, "parrucchiere pompa")
				end
			end },
			{ 1.6, function()
				st.hood = 0
				st.spd = 12
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PIEGA PERFETTA!", c = cS, size = 1.3 })
				S.show("confetti", P + UP * 5, { c = cS, c2 = COOL, n = 12 })
				S.hit(u, P, 3.6, 8 * k, { knock = 12, up = 32, fx = fx, bag = bag })
				S.anim(0.4, function(a)
					st.y = -6 * a
					st.lift = 2.4 * (1 - a)
				end)
			end },
			{ 2.45, function()
				for _, p in ipairs({ base, pillar, seat, back, hood, arm }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.poltronaT or 0) then
				return
			end
			salon(ps, item, w)
		end,
	}
end
