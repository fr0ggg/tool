-- CAPELLI COTONATI (stella S, summon): gli uccellini che abitano nella cotonatura escono e sputano semi, come
-- sempre. In piu' sopra il nemico compare una COTONATURA gigante tutta vaporosa, che galleggia come una
-- nuvola con un pettine infilato in cima. Un uccellino si appoggia al pettine: "CIP! TROPPO STRETTO QUI!",
-- e tira... tira... "POP!": il pettine salta via e i capelli si gonfiano di colpo, "VOLUMEEE!", spingendo
-- via tutto attorno (il cerchio avvisa). Poi la nuvola soffice scende sotto di lui come un tappeto elastico,
-- "BOING!", e lo fa rimbalzare in alto. Alla fine si sgonfia in un nido: "CASA DOLCE CASA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAIR = Color3.fromRGB(250, 205, 130)
	local HAIR2 = Color3.fromRGB(240, 170, 110)
	local COMB = Color3.fromRGB(240, 110, 160)
	local BIRD = Color3.fromRGB(110, 190, 245)
	local BEAK = Color3.fromRGB(255, 200, 60)
	local OFF = {
		Vector3.new(0, 0, 0), Vector3.new(1.6, -0.3, 0), Vector3.new(-1.6, -0.3, 0),
		Vector3.new(0, -0.3, 1.6), Vector3.new(0, -0.3, -1.6), Vector3.new(0, 1.3, 0),
	}

	local function show(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[2] or HAIR
		local cBird = item.colors[1] or BIRD
		local c = G.fxColor(item.fx, COMB)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local puffs = {}
		for i = 1, #OFF do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = (i % 2 == 0) and HAIR2 or cA, mat = "Fabric", life = L })
		end
		local comb = S.part({ size = Vector3.new(2.4, 0.8, 0.25), color = COMB, life = L })
		local teeth = S.part({ size = Vector3.new(2.2, 1.2, 0.12), color = COMB, transp = 0.3, life = L })
		local bird = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cBird, life = L })
		local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.5), color = BEAK, life = L })
		-- y = altezza della nuvola, s = gonfiore, flat = schiacciata a tappeto, pull = pettine tirato, combAt = in volo
		local st = { y = 7, s = 0, flat = 0, pull = 0, bob = 1 }
		S.loop(function(dt, t)
			if not comb.Parent then
				return false
			end
			local Hc = P + UP * (st.y + math.sin(t * 2) * 0.3 * st.bob)
			local s = st.s
			for i = 1, #OFF do
				local o = OFF[i]
				local r = 2.6 * s * (1 + 0.06 * math.sin(t * 5 + i))
				puffs[i].Size = Vector3.new(r, r, r)
				puffs[i].Position = Hc + Vector3.new(o.X * s, o.Y * s * (1 - st.flat), o.Z * s)
			end
			local top = Hc + UP * (2.2 * s * (1 - st.flat))
			local wig = math.sin(t * 35) * 0.25 * st.pull
			if not st.combAt then
				comb.CFrame = CFrame.new(top + UP * (0.6 + st.pull * 0.8)) * CFrame.Angles(0, 0, wig)
			else
				comb.CFrame = CFrame.new(st.combAt) * CFrame.Angles(t * 12, 0, t * 7)
			end
			teeth.CFrame = comb.CFrame * CFrame.new(0, -0.9, 0)
			local bp = st.birdAt or (top + Vector3.new(1.6, 1.3 + st.pull * 0.8, 0))
			bird.Position = bp + UP * math.abs(math.sin(t * 10)) * 0.2
			beak.CFrame = CFrame.lookAt(bp, bp - Vector3.new(1, 0, 0)) * CFrame.new(0, 0, -0.6)
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.s = S.ease.back(a)
		end, function()
			S.say(bird, "CIP! TROPPO STRETTO QUI!", cBird, 0.8)
		end)
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.warn(P, 5.5, 0.9, c)
				S.say(comb, "TIRA... TIRA...", COMB, 0.6)
				S.anim(0.8, function(a)
					st.pull = a
				end)
			end },
			{ 1.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local from = comb.Position
				st.pull = 0
				S.anim(0.6, function(a)
					st.combAt = from + Vector3.new(4 * a, 6 * math.sin(a * math.pi) + a, 2 * a)
				end)
				st.birdAt = from + Vector3.new(-2, 2, 0)
				S.show("label", from + UP * 2, { tx = "POP!", c = COMB, size = 0.9 })
				S.show("label", P + UP * 8, { tx = "VOLUMEEE!", c = cA, size = 1.4 })
				S.anim(0.25, function(a)
					st.s = 1 + 1.3 * S.ease.out(a)
					st.y = 7 - 3 * a
				end)
				S.show("ring", P + UP * 2, { c = cA, r = 7 })
				S.hit(u, P, 5.5, 7 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.05, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.bob = 0
				S.warn(P, 4, 0.7, cA)
				S.anim(0.4, function(a)
					st.y = 4 - 3.6 * a
					st.flat = 0.6 * a
					st.s = 2.3 - 0.5 * a
				end)
			end },
			{ 2.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.3, function(a)
					st.flat = 0.6 - 0.6 * math.sin(a * math.pi)
				end)
				S.show("label", P + UP * 6, { tx = "BOING!", c = cA, size = 1.2 })
				S.hit(u, P, 4, 4 * k, { knock = 4, up = 24, fx = item.fx, bag = rec })
			end },
			{ 3.1, function()
				st.birdAt = P + UP * 1.4
				S.anim(0.3, function(a)
					st.s = 1.8 - 1.3 * a
				end)
				S.say(P + UP * 3, "CASA DOLCE CASA!", cBird, 0.6)
			end },
			{ 3.4, function()
				for i = 1, #OFF do
					S.fade(puffs[i], 0.2)
				end
				S.fade(comb, 0.2)
				S.fade(teeth, 0.2)
				S.fade(bird, 0.2)
				S.fade(beak, 0.2)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				show(rec)
			end, "capelli cotonati")
		end,
	}
end
