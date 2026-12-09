-- ZATTERA (stella H, scudo): alzi la zattera come sempre, e in piu' davanti a te si pianta in piedi un
-- zatterone di cinque tronchi alto come un albero ("TRONCHI SU!"). Per un attimo ogni proiettile nemico
-- che ci arriva resta conficcato nel legno ("TOC!"). Poi le corde scricchiolano, a terra si accende il
-- cerchio e il zatterone si abbatte in avanti come una porta: "TONF!", con uno spruzzo d'acqua che sbalza
-- via chi c'e' sotto. Piu' proiettili ha preso, piu' forte colpisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local ROPE = Color3.fromRGB(215, 190, 130)
	local WATER = Color3.fromRGB(80, 160, 255)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local wood = item.colors[1] or WOOD
		local c = G.fxColor(item.fx, WATER)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local dir = S.dir(u, ps.aim)
		local B = S.ground(G.pos(u) + dir * 3)
		local H = 12 * sz
		local logs, ropes = {}, {}
		for i = 1, 5 do
			logs[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.4 * sz, 1.4 * sz), color = (i % 2 == 0) and (item.colors[2] or wood) or wood, mat = "Wood", life = 3.2 })
		end
		for i = 1, 2 do
			ropes[i] = S.part({ size = Vector3.new(7.4 * sz, 0.5, 1.6 * sz), color = ROPE, mat = "Fabric", life = 3.2 })
		end
		local phi, grow, wob = 0, 0, 0
		S.loop(function(dt, tt)
			if not logs[1].Parent then
				return false
			end
			local base = CFrame.lookAt(B, B + dir) * CFrame.Angles(-phi + math.sin(tt * 30) * wob, 0, 0)
			local h = H * grow
			for i = 1, 5 do
				logs[i].CFrame = base * CFrame.new((i - 3) * 1.4 * sz, h / 2 - H * (1 - grow) / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			ropes[1].CFrame = base * CFrame.new(0, h * 0.25, 0)
			ropes[2].CFrame = base * CFrame.new(0, h * 0.75, 0)
			return tt < 3.1
		end, 3.2)
		S.anim(0.3, function(a)
			grow = S.ease.back(a)
		end)
		S.say(B + UP * (H + 1), "TRONCHI SU!", wood, 0.8)
		-- per un attimo i proiettili nemici restano conficcati nel legno
		local stuck = 0
		S.loop(function(dt, tt)
			if not (u.alive and logs[1].Parent) then
				return false
			end
			local list = S.projectiles(u, B + UP * (H * 0.5), H * 0.6)
			for i = 1, #list do
				if stuck < 5 then
					stuck = stuck + 1
					S.absorb(list[i])
					S.show("label", B + UP * (2 + stuck * 1.6), { tx = "TOC!", c = wood, size = 0.6 })
				end
			end
			return tt < 1.4
		end, 1.5)
		local center = S.ground(B + dir * (H * 0.62))
		local R = H * 0.48
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.warn(center, R, 1.2, c)
				S.show("label", center + UP * 5, { tx = "ATTENTI SOTTO!", c = c, size = 0.7 })
			end },
			{ 1.0, function()
				wob = 0.05
				S.say(B + UP * (H * 0.7), "CRIIIC...", ROPE, 0.5)
			end },
			{ 1.3, function()
				wob = 0
				S.anim(0.3, function(a)
					phi = (math.pi / 2 - 0.08) * a * a
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.fx("geyser", { pos = center, r = R * 0.6, c = c })
				S.show("shake", center, { r = 20, size = 0.7 })
				S.show("label", center + UP * 6, { tx = "TONF!", c = wood, size = 1.2 })
				local _, list = S.hit(u, center, R, (8 + stuck * 2) * k, { knock = 26, up = 8, stun = 0.5, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.show("bubble", list[j].u, { tx = "SONO FRADICIO!", c = c })
				end
			end },
			{ 2.5, function()
				for i = 1, 5 do
					S.fade(logs[i], 0.5)
				end
				S.fade(ropes[1], 0.5)
				S.fade(ropes[2], 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
