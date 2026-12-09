-- FIGO (stella G, potere): la corazza e il salto normali restano. In piu' gli occhiali scuri ti scendono sul
-- naso al rallentatore e sopra la testa si riempie la barra della FIGAGGINE. Sotto il nemico si accende il
-- cerchio con la miccia che sfrigola... tu dici "NON MI GIRO." e mentre te ne stai tranquillo alle tue
-- spalle tutto ESPLODE in un fungo di fiamme e scintille. Chi c'era dentro vola via; tu: "IMPECCABILE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(15, 15, 18)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local FIRE = Color3.fromRGB(255, 110, 30)

	local function cool(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cl = item.colors[1] or BLACK
		local cg = item.colors[2] or GOLD
		local cf = G.fxColor(item.fx, FIRE)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		-- gli occhiali: due lenti e il ponte, scendono dall'alto fino al viso
		local lensL = S.part({ size = Vector3.new(0.75, 0.45, 0.1), color = cl, mat = "Glass", life = 3 })
		local lensR = S.part({ size = Vector3.new(0.75, 0.45, 0.1), color = cl, mat = "Glass", life = 3 })
		local bridge = S.part({ size = Vector3.new(1.9, 0.1, 0.1), color = cg, mat = "Metal", life = 3 })
		local drop = 3
		S.anim(0.8, function(a)
			drop = 3 * (1 - S.ease.inOut(a))
		end)
		S.loop(function(dt, t)
			if not (u.alive and u.root and lensL.Parent) then
				S.remove(lensL)
				S.remove(lensR)
				S.remove(bridge)
				return false
			end
			local face = u.root.CFrame * CFrame.new(0, 1.6 + drop, -0.65)
			lensL.CFrame = face * CFrame.new(-0.45, 0, 0)
			lensR.CFrame = face * CFrame.new(0.45, 0, 0)
			bridge.CFrame = face * CFrame.new(0, 0.18, 0)
			return t < 2.9
		end, 3.2)
		S.show("meter", u, { tx = "FIGAGGINE", c = cg, dur = 1.1 })
		local P, fuse
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 12)
				S.warn(P, R, 1.0, cf)
				fuse = S.part({ size = Vector3.new(0.6, 1.2, 0.6), cf = CFrame.new(P + UP * 0.6), color = Color3.fromRGB(200, 40, 40), life = 1.1 })
				S.fx("fuse", { pos = P + UP * 1.3, time = 1 })
				S.say(fuse, "SFRIIIII...", cf, 0.9)
			end },
			{ 0.8, function()
				if u.alive then
					S.say(u.model, "NON MI GIRO.", cg, 0.9)
					S.show("sparkle", lensR, { c = Color3.new(1, 1, 1), n = 3 })
				end
			end },
			{ 1.25, function()
				S.remove(fuse)
				if not (u.alive and P) then
					return
				end
				S.boom(u, P, R, 12 * k, { knock = 45, up = 25, fx = item.fx, bag = bag })
				S.fx("geyser", { c = cf, pos = P, r = R * 0.7 })
				S.show("firework", P + UP * 2, { c = cf, c2 = cg, n = 4 })
				S.show("label", P + UP * 7, { tx = "KABOOM!", c = cf, size = 1.3 })
				S.shake(P, 1.5)
			end },
			{ 1.8, function()
				if u.alive then
					S.say(u.model, "IMPECCABILE.", cg, 0.9)
					S.fx("buff", { c = cg, model = u.model, stat = "armor", time = 1 })
				end
			end },
			{ 2.6, function()
				S.fade(lensL, 0.3)
				S.fade(lensR, 0.3)
				S.fade(bridge, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cool(ps, item)
		end,
	}
end
