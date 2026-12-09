-- STATUA VIVENTE (stella P, transform): diventi duro come pietra, come sempre. In piu' davanti al nemico sale
-- su una cassetta l'artista di strada tutto d'argento, immobile. Resta fermo... finche' il pubblico non gli
-- lancia un fiore ai piedi: "BRAVO!", applausi, e lui scatta di colpo come un robot, col braccio teso che
-- colpisce il nemico (il cerchio avvisa ogni volta). Secondo fiore: giravolta col braccio. Poi gli attaccano
-- sul petto una STELLINA D'ORO: salta giu' dalla cassetta e gli atterra addosso, "TONF!". Poi: "...GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(195, 200, 210)
	local GREY = Color3.fromRGB(120, 125, 135)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local PETAL = Color3.fromRGB(255, 120, 170)
	local STEM = Color3.fromRGB(70, 160, 70)

	local function act(ps, item)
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
		local cS = item.colors[1] or SILVER
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = P - d * 3.2
		local L = 3.8
		local box = S.part({ size = Vector3.new(2.2, 1.4, 2.2), color = Color3.fromRGB(140, 100, 60), mat = "Wood", life = L })
		local legs = S.part({ size = Vector3.new(1.2, 2, 0.8), color = cS, mat = "Metal", life = L })
		local torso = S.part({ size = Vector3.new(1.6, 1.8, 0.9), color = cS, mat = "Metal", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cS, mat = "Metal", life = L })
		local armL = S.part({ size = Vector3.new(0.45, 1.7, 0.45), color = cS, mat = "Metal", life = L })
		local armR = S.part({ size = Vector3.new(0.45, 1.9, 0.45), color = cS, mat = "Metal", life = L })
		local star = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.8, 0.8), color = GOLD, neon = true, transp = 1, life = L })
		local feet = B + d * 1.6 + UP * 0.15
		local st = { rise = -6, yaw = 0, arm = 0, pos = B + UP * 1.4, bow = 0 }
		S.loop(function()
			if not torso.Parent then
				return false
			end
			local y = UP * st.rise
			box.CFrame = S.face(B + UP * 0.7 + y, d)
			local F = S.face(st.pos + y, d) * CFrame.Angles(0, st.yaw, 0)
			legs.CFrame = F * CFrame.new(0, 1, 0)
			local T = F * CFrame.new(0, 2, 0) * CFrame.Angles(-st.bow, 0, 0)
			torso.CFrame = T * CFrame.new(0, 0.9, 0)
			head.CFrame = T * CFrame.new(0, 2.4, 0)
			armL.CFrame = T * CFrame.new(-1.05, 0.9, 0)
			-- braccio destro: perno sulla spalla, ruota in avanti
			armR.CFrame = T * CFrame.new(1.05, 1.7, 0) * CFrame.Angles(st.arm, 0, 0) * CFrame.new(0, -0.9, 0)
			-- la stellina d'oro attaccata sul petto
			star.CFrame = T * CFrame.new(0, 1.2, -0.5) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.rise = -6 * (1 - S.ease.out(a))
		end)
		S.say(head, "...", cS, 0.6)
		S.show("label", B + UP * 8, { tx = "STATUA VIVENTE", c = cS, size = 0.8 })
		-- il pubblico lancia un fiore ai piedi della statua (applausi)
		local function flower(at, n)
			G.after(at, function()
				if not u.alive then
					return
				end
				local spot = feet + (S.face(feet, d) * CFrame.new((n - 1.5) * 0.9, 0, 0)).Position - feet
				local stem = S.part({ size = Vector3.new(0.15, 0.15, 1.4), color = STEM, life = L - at })
				local bloom = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = PETAL, life = L - at })
				S.loop(function()
					if not (stem.Parent and bloom.Parent) then
						return false
					end
					bloom.CFrame = stem.CFrame * CFrame.new(0, 0, -0.75)
					return true
				end, L - at)
				S.fly(stem, spot + UP * 7 - d * 3, spot, 0.3, 1, function()
					S.show("label", spot + UP * 3, { tx = "BRAVO!", c = PETAL, size = 0.8 })
					S.show("glyphs", feet + UP * 2, { tx = "CLAP", c = Color3.fromRGB(255, 255, 255), n = 4, mode = "up" })
				end, 1)
			end, "statua fiore")
		end
		-- la stellina d'oro: si attacca sul petto
		local function sticker(at)
			G.after(at, function()
				if not (u.alive and star.Parent) then
					return
				end
				star.Transparency = 0
				S.show("label", st.pos + UP * 6, { tx = "STELLINA D'ORO!", c = GOLD, size = 1 })
				S.show("sparkle", st.pos + UP * 3, { c = GOLD, n = 8 })
			end, "statua stellina")
		end
		-- 1: fiore, braccio teso
		flower(0.3, 1)
		G.after(0.6, function()
			if not u.alive then
				return
			end
			S.warn(P, 3.2, 0.6, c)
			S.anim(0.1, function(a)
				st.arm = (math.pi / 2 + 0.6) * a
			end)
		end, "statua punta")
		G.after(1.2, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.arm = math.pi / 2 + 0.6 - 1.2 * a
			end)
			S.show("label", P + UP * 6, { tx = "ZAC!", c = cS, size = 1 })
			S.hit(u, P, 3.2, 4 * k, { knock = 10, fx = item.fx, bag = bag })
		end, "statua zac")
		-- 2: fiore, giravolta
		flower(1.35, 2)
		G.after(1.65, function()
			if not u.alive then
				return
			end
			st.arm = math.pi / 2
			S.warn(P, 3.8, 0.6, c)
		end, "statua avviso")
		G.after(2.25, function()
			if not u.alive then
				return
			end
			S.anim(0.3, function(a)
				st.yaw = a * math.pi * 2
			end)
			S.show("label", P + UP * 6.5, { tx = "GIRAVOLTA!", c = cS, size = 1.1 })
			S.hit(u, P, 3.8, 4 * k, { knock = 16, fx = item.fx, bag = bag })
		end, "statua giro")
		-- 3: stellina d'oro, salto giu' dalla cassetta
		sticker(2.45)
		local Q
		G.after(2.75, function()
			if not u.alive then
				return
			end
			Q = S.ground(e.alive and G.pos(e) or P)
			S.warn(Q, 3.6, 0.65, c)
			st.arm = 0
			local from = st.pos
			S.anim(0.6, function(a)
				st.pos = from:Lerp(Q, a) + UP * (5 * 4 * a * (1 - a))
			end, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = Q, r = 3.5 })
				S.shake(Q, 0.5)
				S.show("label", Q + UP * 7, { tx = "TONF!", c = cG, size = 1.3 })
				S.hit(u, Q, 3.6, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.bow = 0.7 * a
				end)
				S.say(head, "...GRAZIE!", cS, 0.6)
			end)
		end, "statua salto")
		G.after(3.5, function()
			S.fade(box, 0.3)
			S.fade(legs, 0.3)
			S.fade(torso, 0.3)
			S.fade(head, 0.3)
			S.fade(armL, 0.3)
			S.fade(armR, 0.3)
			S.fade(star, 0.3)
		end, "statua fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				act(ps, item)
			end, "statua_vivente")
		end,
	}
end
