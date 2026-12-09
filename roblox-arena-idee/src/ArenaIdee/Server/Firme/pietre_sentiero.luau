-- PIETRE DEL SENTIERO (stella Q, move): salti di pietra in pietra e sei gia' la', come sempre. In piu' il
-- sentiero continua da solo: le pietre spuntano una dopo l'altra fino al nemico, "TOC... TOC... TOC...".
-- L'ultima, proprio sotto di lui, e' la classica PIETRA BALLERINA: traballa, "CLONK! CLONK!", e a ogni
-- dondolata gli pizzica le caviglie (il cerchio e' l'avviso). "OCCHIO ALLA POZZA...": si inclina tutta e da
-- sotto schizza su la pozzanghera nascosta, "SCIAFF!", che lo spara in aria tutto bagnato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 150, 140)
	local MOSS = Color3.fromRGB(110, 160, 80)
	local WATER = Color3.fromRGB(90, 160, 210)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function path(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STONE
		local c = G.fxColor(item.fx, WATER)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local stones = {}
		local spots = {}
		for i = 1, 3 do
			spots[i] = S.ground(A:Lerp(P, i / 4) + side * ((i % 2 == 0) and 0.8 or -0.8))
			stones[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.2, 2.2), cf = CFrame.new(spots[i] - UP) * FLAT, color = cS, mat = "Slate", life = L })
		end
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), cf = CFrame.new(P + UP * 0.05) * FLAT, color = WATER, mat = "Glass", transp = 1, life = L })
		local big = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.2, 3.2), cf = CFrame.new(P - UP) * FLAT, color = cS, mat = "Slate", life = L })
		local moss = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.4, 1.4), color = item.colors[2] or MOSS, life = L })
		local st = { y = -1, tilt = 0 }
		S.loop(function(dt, t)
			if not big.Parent then
				return false
			end
			local lift = math.abs(math.sin(st.tilt)) * 1.4
			local cf = CFrame.new(P + UP * (st.y + 0.3 + lift)) * CFrame.fromAxisAngle(d, st.tilt)
			big.CFrame = cf * FLAT
			moss.CFrame = cf * CFrame.new(0.5, 0.33, 0.3) * FLAT
			return true
		end, L)
		-- le pietre del sentiero spuntano una dopo l'altra
		for i = 1, 3 do
			G.after((i - 1) * 0.15, function()
				local s = stones[i]
				if not s.Parent then
					return
				end
				S.anim(0.15, function(a)
					s.CFrame = CFrame.new(spots[i] + UP * (-1 + 1.25 * S.ease.back(a))) * FLAT
				end)
				S.show("label", spots[i] + UP * 3, { tx = "TOC", c = cS, size = 0.6 })
			end, "pietre spunta")
		end
		local function clonk(to, txt)
			if not u.alive then
				return
			end
			S.anim(0.18, function(a)
				st.tilt = st.tilt + (to - st.tilt) * a
			end)
			S.show("label", P + UP * 5, { tx = txt, c = cS, size = 0.9 })
			S.fx("thud", { pos = P, r = 2 })
			S.hit(u, P, 3, 3 * k, { knock = 2, slow = 0.8, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.35, function()
				S.anim(0.2, function(a)
					st.y = -1 + S.ease.back(a)
				end)
				S.say(P + UP * 6, "CLONK?", cS, 0.5)
				S.warn(P, 3, 0.55, c)
			end },
			{ 0.9, function()
				clonk(0.35, "CLONK!")
				S.warn(P, 3, 0.5, c)
			end },
			{ 1.4, function()
				clonk(-0.35, "CLONK!")
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "OCCHIO ALLA POZZA...", WATER, 0.7)
				S.warn(P, 3.6, 0.65, c)
				puddle.Transparency = 0.3
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.tilt = -0.35 + 1.65 * a
				end, function()
					S.anim(0.35, function(a)
						st.tilt = 1.3 * (1 - S.ease.bounce(a))
					end)
				end)
				S.show("label", P + UP * 7, { tx = "SCIAFF!", c = WATER, size = 1.4 })
				S.fx("geyser", { c = WATER, pos = P, r = 3 })
				S.show("props", P + UP * 2, { mode = "ball", c = WATER, n = 8, size = 0.4 })
				S.hit(u, P, 3.6, 8 * k, { knock = 6, up = 30, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				for i = 1, 3 do
					S.fade(stones[i], 0.35)
				end
				S.fade(big, 0.35)
				S.fade(moss, 0.35)
				S.fade(puddle, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				path(ps, item)
			end, "pietre_sentiero")
		end,
	}
end
