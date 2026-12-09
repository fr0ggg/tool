-- STATUETTA DEL PREMIO (stella M, buff): ti senti una star e picchi da star, come sempre. In piu' parte
-- la serata di premiazione: un occhio di bue cerca per l'arena ("E IL PREMIO VA A...", rullo di tamburi)
-- e si ferma sul nemico (il cerchio e' l'avviso). Dal cielo scende una STATUETTA D'ORO gigante, un
-- omino con una stella alzata sopra la testa, e gli atterra addosso: "TONK! MIGLIOR CADUTA!". Poi la
-- statuetta fa il discorso al microfono, "GRAZIE A TUTTI...", troppo lungo: "FIIIIIII!", il fischio
-- del microfono rimbomba tutto intorno e spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BASE = Color3.fromRGB(30, 30, 35)
	local LIGHT = Color3.fromRGB(255, 245, 200)
	local MIC = Color3.fromRGB(60, 60, 65)

	local function gala(ps, item)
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
		local cG = item.colors[1] or Color3.fromRGB(245, 195, 50)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		-- occhio di bue che cerca
		local spot = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 6, 6), color = LIGHT, neon = true, transp = 0.5, life = 1.4 })
		S.say(P + UP * 9, "E IL PREMIO VA A...", cG, 1)
		S.show("glyphs", P + UP * 7, { tx = "TRRR", c = LIGHT, n = 3 })
		S.anim(0.8, function(a)
			local off = side * math.sin(a * math.pi * 2.5) * 7 * (1 - a) + d * math.cos(a * 7) * 3 * (1 - a)
			if spot.Parent then
				spot.CFrame = CFrame.new(P + off + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end, function()
			S.fade(spot, 0.5)
		end)
		S.warn(P, 3.5, 1.2, c)
		-- la statuetta: piedistallo, corpo, testa, braccia e stella (figura generica)
		local base = S.part({ size = Vector3.new(3, 1.2, 3), color = BASE, mat = "Marble", life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.6, 1.6), color = cG, mat = "Metal", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cG, mat = "Metal", life = L })
		local armL = S.part({ size = Vector3.new(0.4, 2, 0.4), color = cG, mat = "Metal", life = L })
		local armR = S.part({ size = Vector3.new(0.4, 2, 0.4), color = cG, mat = "Metal", life = L })
		local star = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = LIGHT, neon = true, life = L })
		local st = { y = 30, wob = 0 }
		local face = S.face(P, -d)
		S.loop(function(dt, t)
			if not base.Parent then
				return false
			end
			local b = face * CFrame.new(0, st.y, 0) * CFrame.Angles(0, 0, math.sin(t * 40) * st.wob)
			base.CFrame = b * CFrame.new(0, 0.6, 0)
			body.CFrame = b * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			head.CFrame = b * CFrame.new(0, 5.9, 0)
			armL.CFrame = b * CFrame.new(-0.7, 6.4, 0) * CFrame.Angles(0, 0, 0.3)
			armR.CFrame = b * CFrame.new(0.7, 6.4, 0) * CFrame.Angles(0, 0, -0.3)
			star.CFrame = b * CFrame.new(0, 7.8, 0) * CFrame.Angles(0, t * 3, 0)
			return true
		end, L)
		G.after(1.0, function()
			S.anim(0.25, function(a)
				st.y = 30 * (1 - a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "TONK! MIGLIOR CADUTA!", c = cG, size = 1.2 })
				S.show("confetti", P + UP * 5, { c = cG, c2 = LIGHT, n = 16 })
				S.shake(P, 0.7)
				S.hit(u, P, 3.5, 10 * k, { knock = 18, stun = 0.6, fx = item.fx, bag = bag })
			end)
		end, "statuetta cade")
		-- il discorso troppo lungo e il fischio del microfono
		G.after(1.6, function()
			if not (u.alive and base.Parent) then
				return
			end
			local m = P - d * 1.8 + UP * 4
			local mic = S.part({ size = Vector3.new(0.3, 3.5, 0.3), color = MIC, mat = "Metal", life = 2, cf = CFrame.new(m + UP * -2.2) })
			local ball = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = MIC, mat = "Metal", life = 2, cf = CFrame.new(m) })
			S.say(head, "GRAZIE A TUTTI... ALLA MIA MAMMA... AL MIO PIEDISTALLO...", cG, 1)
			S.warn(P, 6, 0.9, c)
			G.after(0.9, function()
				if not u.alive then
					return
				end
				st.wob = 0.06
				S.show("label", P + UP * 10, { tx = "FIIIIIII!", c = LIGHT, size = 1.3 })
				S.show("ring", P + UP * 2, { c = LIGHT, r = 6, n = 3 })
				S.fx("pulse", { c = cG, pos = P, r = 6 })
				S.hit(u, P, 6, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
				S.fade(mic, 0.5)
				S.fade(ball, 0.5)
			end, "statuetta fischio")
		end, "statuetta discorso")
		G.after(3.3, function()
			for _, p in ipairs({ base, body, head, armL, armR, star }) do
				if p.Parent then
					S.fade(p, 0.5)
				end
			end
		end, "statuetta via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				gala(ps, item)
			end, "statuetta premio")
		end,
	}
end
