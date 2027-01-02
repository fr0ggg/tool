-- GIACCA DI PELLE (stella S, aura): l'aria da duro che fa rallentare chi ti si avvicina resta. In piu' una
-- GIACCA DI PELLE gigante, collo alzato e zip d'argento, vola dietro al nemico e atterra con un tonfo:
-- "CHE GUARDI?", e alza le spalle facendo tremare la terra (il cerchio e' l'avviso). Poi la zip si apre...
-- e dentro e' tutta rosa e soffice, con un cuore: "...MI VUOI BENE?". Un'ondata di pon-pon morbidi lo
-- travolge e la giacca si richiude di colpo, tutta imbarazzata: "NON HAI VISTO NIENTE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 34)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local PINK = Color3.fromRGB(255, 160, 200)
	local HEART = Color3.fromRGB(240, 60, 110)
	local NB = 8

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, HEART)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local J = P + d * 5
		local L = 3.6
		local back = S.part({ size = Vector3.new(4.2, 4.6, 0.4), color = cB, mat = "Fabric", life = L })
		local lining = S.part({ size = Vector3.new(3.8, 4.2, 0.2), color = PINK, mat = "Fabric", life = L })
		local heart = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = HEART, neon = true, life = L })
		local doors, sleeves, collar = {}, {}, {}
		for i = 1, 2 do
			doors[i] = S.part({ size = Vector3.new(2.1, 4.6, 0.35), color = cB, mat = "Fabric", life = L })
			sleeves[i] = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.3, 1.3), color = cB, mat = "Fabric", life = L })
			collar[i] = S.part({ size = Vector3.new(1.6, 1.2, 0.3), color = cB, mat = "Fabric", life = L })
		end
		local zip = S.part({ size = Vector3.new(0.25, 4.4, 0.2), color = cS, mat = "Metal", life = L })
		-- pos = centro della giacca, open = ante, shrug = spalle, pop = colletto
		local st = { pos = G.pos(u) + UP * 5, open = 0, shrug = 0, pop = 0 }
		S.loop(function(dt, t)
			if not back.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos - d)
			local y = st.shrug * 0.8
			back.CFrame = cf * CFrame.new(0, 0, 0.3)
			lining.CFrame = cf * CFrame.new(0, 0, 0.05)
			heart.CFrame = cf * CFrame.new(0, 0.4, -0.3) * CFrame.Angles(0, t * 3, 0)
			doors[1].CFrame = cf * CFrame.new(-2.1, 0, -0.25) * CFrame.Angles(0, st.open, 0) * CFrame.new(1.05, 0, 0)
			doors[2].CFrame = cf * CFrame.new(2.1, 0, -0.25) * CFrame.Angles(0, -st.open, 0) * CFrame.new(-1.05, 0, 0)
			zip.Transparency = st.open > 0.1 and 1 or 0
			zip.CFrame = cf * CFrame.new(0, 0, -0.45)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				sleeves[i].CFrame = cf * CFrame.new(s * 2.7, 0.2 + y, 0) * CFrame.Angles(0, 0, math.pi / 2 + s * 0.15)
				collar[i].CFrame = cf * CFrame.new(s * 1.1, 2.6 + y, -0.1) * CFrame.Angles(-0.3 - st.pop * 0.5, 0, s * 0.4)
			end
			return u.alive
		end, L)
		local from = st.pos
		S.warn(P, 4, 0.9, c)
		S.anim(0.5, function(a)
			st.pos = from:Lerp(J + UP * 2.6, a) + UP * (6 * math.sin(a * math.pi))
		end, function()
			S.fx("thud", { pos = J, r = 3 })
		end)
		S.seq({
			{ 0.5, function()
				S.say(J + UP * 6, "CHE GUARDI?", cS, 0.8)
				S.anim(0.25, function(a)
					st.pop = a
				end)
			end },
			{ 0.75, function()
				S.anim(0.3, function(a)
					st.shrug = math.sin(a * math.pi)
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "HMPF!", c = cS, size = 0.9 })
				S.shake(P, 0.5)
				S.hit(u, P, 4, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				S.show("label", J + UP * 4, { tx = "ZIIIP...", c = cS, size = 0.7 })
				S.anim(0.4, function(a)
					st.open = S.ease.back(a) * math.rad(120)
				end)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 1.6, function()
				S.say(J + UP * 6, "...MI VUOI BENE?", PINK, 0.8)
			end },
			{ 2.05, function()
				local pos = J + UP * 2.6
				for i = 1, NB do
					local b = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = (i % 2 == 0) and PINK or Color3.new(1, 1, 1), mat = "Fabric", life = 1.2 })
					local a = (i - 0.5) / NB * math.pi - math.pi / 2
					local side = Vector3.new(-d.Z, 0, d.X)
					S.fly(b, pos, S.ground(P - d * 4 + side * math.sin(a) * 4) + UP * 0.6, 0.35, 1.5)
					S.fade(b, 0.4)
				end
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 3, { tx = "♥", c = PINK, c2 = HEART, mode = "burst", n = 10, dur = 0.7 })
				S.hit(u, P, 4.5, 9 * k, { knock = 22, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.anim(0.12, function(a)
					st.open = math.rad(120) * (1 - a)
				end)
				S.say(J + UP * 6, "NON HAI VISTO NIENTE.", cS, 0.8)
			end },
			{ 3.0, function()
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0 + UP * 10 * a * a
				end)
				for _, p in ipairs({ back, lining, heart, zip, doors[1], doors[2], sleeves[1], sleeves[2], collar[1], collar[2] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "giacca_di_pelle")
		end,
	}
end
