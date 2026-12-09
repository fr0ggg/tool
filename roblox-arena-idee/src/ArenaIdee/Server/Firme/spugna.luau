-- SPUGNA (stella F, scudo): la bolla che assorbe resta. In piu' sopra la testa ti spunta una spugnetta
-- gialla e verde che beve tutto: ogni colpo che prendi e ogni proiettile che ti arriva vicino la fa
-- gonfiare ("GLUP!"). Poi vola sopra il nemico piu' vicino (cerchio azzurro a terra) e si strizza:
-- "STRIZZ!", cade un acquazzone di acqua saponata che spinge e rallenta. Piu' e' gonfia, piu' fa male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 220, 60)
	local GRN = Color3.fromRGB(60, 170, 80)
	local WATER = Color3.fromRGB(120, 200, 255)

	local function soak(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cy = item.colors[1] or YEL
		local cg = item.colors[2] or GRN
		local cw = G.fxColor(item.fx, WATER)
		local sponge = S.part({ size = Vector3.new(2.2, 1.1, 1.5), color = cy, mat = "Fabric", life = 3.6 })
		local scrub = S.part({ size = Vector3.new(2.2, 0.35, 1.5), color = cg, mat = "Fabric", life = 3.6 })
		local drunk, lastHit = 0, u.lastHit or 0
		local squeeze, flyAt = 0, nil
		local function grow()
			drunk = math.min(6, drunk + 1)
			S.say(sponge, "GLUP!", cw, 0.5)
		end
		S.loop(function(dt, t)
			if not (u.alive and sponge.Parent) then
				return false
			end
			if not flyAt then
				-- beve: colpi presi e proiettili vicini
				if (u.lastHit or 0) > lastHit then
					lastHit = u.lastHit
					grow()
				end
				local near = S.projectiles(u, G.pos(u), 9)
				for i = 1, #near do
					S.absorb(near[i])
					grow()
				end
			end
			local s = 1 + drunk * 0.15
			local pos = flyAt or (G.pos(u) + UP * (5 + math.sin(t * 4) * 0.3))
			local cf = CFrame.new(pos) * CFrame.Angles(0, t * 1.5 + squeeze * 3, 0)
			sponge.Size = Vector3.new(2.2 * s, 1.1 * s * (1 - squeeze * 0.6), 1.5 * s)
			sponge.CFrame = cf
			scrub.Size = Vector3.new(2.2 * s, 0.35 * s, 1.5 * s)
			scrub.CFrame = cf * CFrame.new(0, sponge.Size.Y / 2 + scrub.Size.Y / 2, 0)
			return true
		end, 3.7)
		local P
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 35)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 5, 0.8, cw)
				S.say(u.model, "STRIZZ!", cy, 0.7)
				local from = sponge.Position
				S.anim(0.5, function(a)
					flyAt = from:Lerp(P + UP * 7, S.ease.inOut(a)) + UP * (4 * a * (1 - a) * 3)
				end)
			end },
			{ 2.4, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.3, function(a)
					squeeze = a
				end)
				for i = 1, 8 do
					local d = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cw, mat = "Glass", transp = 0.2, life = 0.5 })
					local s = P + Vector3.new(math.random() * 6 - 3, 6.5, math.random() * 6 - 3)
					S.fly(d, s, Vector3.new(s.X, P.Y + 0.3, s.Z), 0.4, 0)
				end
				S.fx("geyser", { c = cw, pos = P, r = 5 })
				S.show("label", P + UP * 4, { tx = "SPLASH!", c = cw })
				S.hit(u, P, 5, (5 + 1.5 * drunk) * k, { knock = 30, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.fade(sponge, 0.4)
				S.fade(scrub, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			soak(ps, item)
		end,
	}
end
