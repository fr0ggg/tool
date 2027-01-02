-- FERROFLUIDO (stella I, aura): l'aura di punte nere che tira dentro resta. In piu' una pozza di liquido
-- nero scivola per terra fino al nemico, e sopra di lui scende una grossa CALAMITA a ferro di cavallo:
-- "ZZZMMM...". Il liquido si drizza in un anello di punte che crescono (cerchio = avviso), poi la calamita
-- scatta, "ZAC!": le punte si chiudono come una corona e il nemico viene tirato su verso la calamita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(18, 18, 24)
	local RED = Color3.fromRGB(220, 40, 40)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local N = 8

	local function spikes(ps, item)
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
		local c = G.fxColor(item.fx, Color3.fromRGB(160, 120, 255))
		local ink = item.colors[1] or INK
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		local R = 3
		-- la pozza nera striscia fino al nemico
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), color = ink, mat = "Glass", life = 3,
			cf = CFrame.new(A + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		S.anim(0.6, function(a)
			if puddle.Parent then
				local p = A:Lerp(P, S.ease.inOut(a))
				local st = 2.4 + math.sin(a * math.pi) * 2.5
				puddle.Size = Vector3.new(0.2, 2.4, st)
				puddle.CFrame = CFrame.lookAt(p + UP * 0.1, p + UP * 0.1 + d) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		-- la calamita scende
		local top = P + UP * 12
		local magnet = {
			S.part({ size = Vector3.new(4.2, 1, 1), color = RED, mat = "SmoothPlastic", life = 3 }),
			S.part({ size = Vector3.new(1, 2.4, 1), color = RED, mat = "SmoothPlastic", life = 3 }),
			S.part({ size = Vector3.new(1, 2.4, 1), color = RED, mat = "SmoothPlastic", life = 3 }),
			S.part({ size = Vector3.new(1.02, 0.8, 1.02), color = SILVER, mat = "Metal", life = 3 }),
			S.part({ size = Vector3.new(1.02, 0.8, 1.02), color = SILVER, mat = "Metal", life = 3 }),
		}
		local offs = { Vector3.new(0, 0, 0), Vector3.new(-1.6, -1.7, 0), Vector3.new(1.6, -1.7, 0), Vector3.new(-1.6, -3.3, 0), Vector3.new(1.6, -3.3, 0) }
		local function putMagnet(pos, rot)
			local cf = S.face(pos, d) * CFrame.Angles(0, 0, rot)
			for i = 1, 5 do
				if magnet[i].Parent then
					magnet[i].CFrame = cf * CFrame.new(offs[i])
				end
			end
		end
		putMagnet(top, 0)
		S.anim(0.7, function(a)
			putMagnet(top - UP * (4 * S.ease.out(a)), math.sin(a * 12) * 0.08)
		end)
		S.say(magnet[1], "ZZZMMM...", c, 1.2)
		-- l'anello di punte
		local spk = {}
		for i = 1, N do
			local v = CFrame.Angles(0, (i - 1) / N * math.pi * 2, 0):VectorToWorldSpace(d)
			spk[i] = { p = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.1, 0.9), color = ink, mat = "Glass", life = 3 }), v = v }
		end
		local function putSpikes(hgt, lean)
			for i = 1, N do
				local s = spk[i]
				if s.p.Parent then
					local axis = UP:Cross(s.v)
					s.p.Size = Vector3.new(0.5, math.max(0.1, hgt), 0.9)
					s.p.CFrame = CFrame.new(P + s.v * R) * CFrame.fromAxisAngle(axis, lean) * CFrame.new(0, hgt / 2, 0)
						* CFrame.lookAt(Vector3.new(), -s.v)
				end
			end
		end
		G.after(0.6, function()
			if not u.alive then
				return
			end
			S.warn(P, R + 0.6, 1, c)
			S.show("ring", P + UP * 0.3, { c = c, r = R, dur = 0.9 })
			if puddle.Parent then
				S.fade(puddle, 0.8)
			end
			S.anim(0.9, function(a)
				putSpikes(0.2 + 2.8 * S.ease.out(a), 0.35 + math.sin(a * 20) * 0.05)
			end)
		end, "ferrofluido punte")
		-- ZAC: la corona si chiude e la calamita tira su
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				putSpikes(3, 0.35 - 0.85 * a)
			end)
			S.show("label", P + UP * 6, { tx = "ZAC!", c = SILVER, size = 1.2 })
			S.fx("beamhit", { c = c, pos = P + UP * 2 })
			S.show("sparkle", P + UP * 3, { c = SILVER, n = 6 })
			S.hit(u, P, R + 0.6, 9 * k, { knock = 0, up = 20, stun = 0.5, fx = item.fx, bag = bag })
			S.anim(0.4, function(a)
				putMagnet(top - UP * 4 + UP * (3 * a), 0)
			end)
		end, "ferrofluido zac")
		G.after(2.2, function()
			S.anim(0.5, function(a)
				putSpikes(3 * (1 - a), -0.5)
			end)
			for i = 1, 5 do
				if magnet[i].Parent then
					S.fade(magnet[i], 0.5)
				end
			end
		end, "ferrofluido fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spikes(ps, item)
		end,
	}
end
