-- BOZZOLO (stella N, shield): ti avvolgi nella seta e niente ti tocca, come sempre. In piu' accanto a te
-- spunta un bozzolo che dorme appeso al suo ramo, con una SVEGLIA sul ramo: "ZZZ...". La sveglia suona,
-- "DRIIIN!", e il bozzolo brontola "ANCORA CINQUE MINUTI...", poi dondola e le tira un calcio di seta: la
-- sveglia vola sul nemico (il cerchio e' l'avviso), "BONK!". Ma per terra continua a suonare a tutto volume
-- e il secondo "DRIIIN!" stordisce chi le sta intorno. Il bozzolo, tutto contento, si rimette a dormire.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILK = Color3.fromRGB(250, 248, 235)
	local BARK = Color3.fromRGB(110, 75, 45)
	local RED = Color3.fromRGB(220, 60, 60)
	local GOLD = Color3.fromRGB(240, 200, 70)

	local function nap(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILK
		local cS2 = item.colors[2] or SILK
		local c = G.fxColor(item.fx, RED)
		local L = 3.9
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local top = O + side * 4 + UP * 9
		local branch = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.6, 0.6), color = BARK, mat = "Wood", life = L, cf = CFrame.lookAt(top, top + side) * CFrame.Angles(0, math.pi / 2, 0) })
		local thread = S.part({ size = Vector3.new(0.1, 2.5, 0.1), color = cS, mat = "Fabric", life = L })
		local coc = S.part({ shape = "Ball", size = Vector3.new(2.2, 3.4, 2.2), color = cS, mat = "Fabric", life = L })
		local rings = {}
		for i = 1, 2 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.3, 2.3), color = cS2, mat = "Fabric", life = L })
		end
		local clock = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = c, mat = "Metal", life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.1, 1.1), color = Color3.new(1, 1, 1), life = L })
		local bells = {}
		for i = 1, 2 do
			bells[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = GOLD, mat = "Metal", life = L })
		end
		-- sw = dondolio del bozzolo, ring = la sveglia trema, cp = posizione della sveglia
		local st = { sw = 0, ring = 0, cp = top + side * 1.5 + UP * 1 }
		S.loop(function(dt, t)
			if not coc.Parent then
				return false
			end
			local hang = CFrame.new(top) * CFrame.fromAxisAngle(side, st.sw) * CFrame.new(0, -1.25, 0)
			thread.CFrame = hang
			local cc = hang * CFrame.new(0, -2.9, 0) * CFrame.Angles(0, 0, math.sin(t * 2) * 0.05)
			coc.CFrame = cc
			rings[1].CFrame = cc * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			rings[2].CFrame = cc * CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local wob = st.ring * math.sin(t * 60) * 0.25
			local ccf = CFrame.lookAt(st.cp, st.cp - d) * CFrame.Angles(0, 0, wob)
			clock.CFrame = ccf * CFrame.Angles(0, math.pi / 2, 0)
			face.CFrame = ccf * CFrame.new(0, 0, -0.32) * CFrame.Angles(0, math.pi / 2, 0)
			bells[1].CFrame = ccf * CFrame.new(-0.5, 0.75, 0)
			bells[2].CFrame = ccf * CFrame.new(0.5, 0.75, 0)
			return u.alive
		end, L)
		S.say(coc, "ZZZ...", cS, 0.6)
		-- la sveglia suona
		G.after(0.45, function()
			st.ring = 1
			S.show("label", st.cp + UP * 2, { tx = "DRIIIN!", c = c, size = 0.9 })
			S.show("ring", st.cp, { c = GOLD, r = 3 })
		end, "bozzolo sveglia")
		G.after(0.85, function()
			S.say(coc, "ANCORA CINQUE MINUTI...", cS, 0.8)
			S.anim(0.5, function(a)
				st.sw = -0.5 * S.ease.out(a)
			end)
		end, "bozzolo brontola")
		-- calcio e volo della sveglia
		G.after(1.1, function()
			if u.alive then
				S.warn(P, 3.6, 0.95, c)
			end
		end, "bozzolo avviso")
		G.after(1.4, function()
			if not u.alive then
				return
			end
			S.anim(0.15, function(a)
				st.sw = -0.5 + 1.2 * a
			end, function()
				S.anim(0.6, function(a)
					st.sw = 0.7 * (1 - a)
				end)
			end)
			local from = st.cp
			S.anim(0.6, function(a)
				st.cp = from:Lerp(P + UP * 0.8, a) + UP * math.sin(a * math.pi) * 5
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "BONK!", c = c, size = 1.2 })
				S.fx("thud", { pos = P, r = 2 })
				S.hit(u, P, 3.6, 10 * k, { knock = 25, stun = 0.7, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.75, GOLD)
			end)
		end, "bozzolo calcio")
		-- per terra suona ancora piu' forte
		G.after(2.85, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "DRIIIIIN!!", c = GOLD, size = 1.1 })
			S.show("ring", P + UP * 1, { c = GOLD, r = 5 })
			S.shake(P, 0.3)
			S.hit(u, P, 4.5, 5 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = bag })
		end, "bozzolo driiin")
		G.after(3.1, function()
			st.ring = 0
			S.say(coc, "AAAH... ZZZ.", cS, 0.7)
			for _, p in ipairs({ branch, thread, coc, rings[1], rings[2], clock, face, bells[1], bells[2] }) do
				S.fade(p, 0.6)
			end
		end, "bozzolo via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				nap(ps, item)
			end, "bozzolo")
		end,
	}
end
