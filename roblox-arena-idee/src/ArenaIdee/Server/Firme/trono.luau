-- TRONO (stella F, cavalcatura): il trono saltella sui sudditi come sempre, ma ogni tanto si ferma e
-- ordina il CAMBIO DELLA GUARDIA: dallo schienale si srotola la pergamena fino al nemico, "PER DECRETO
-- REALE...!", e due guardie di legno col colbacco ci marciano sopra, "SINISTR'! DESTR'!". Si piazzano ai
-- suoi lati e battono i tacchi, "ALT!" (il cerchio e' l'avviso). Poi "DIETRO... FRONT!": si girano di scatto
-- e le aste degli stendardi che tengono in spalla gli passano addosso come due sbarre.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 215, 165)
	local GOLD = Color3.fromRGB(240, 190, 50)
	local COAT = Color3.fromRGB(190, 30, 40)
	local HAT = Color3.fromRGB(25, 20, 25)
	local SKIN = Color3.fromRGB(235, 190, 150)
	local WOOD = Color3.fromRGB(120, 80, 45)

	local function guard(me, t, rec)
		if me.busy or not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		me.busy = true
		me.dash = nil
		S.hold(me, 3.2)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local dir = G.flatDir(A, P)
		if dir.Magnitude < 0.1 then
			dir = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local Lt = math.max(2, (P - A).Magnitude)
		me.facing = dir
		S.say(me.model, "PER DECRETO REALE...!", c, 1)
		local life = 3
		-- la pergamena srotolata fino al nemico
		local sheet = S.part({ size = Vector3.new(3.4, 0.08, 0.2), color = PAPER, mat = "Fabric", life = life })
		S.anim(0.5, function(a)
			local len = math.max(0.2, Lt * S.ease.out(a))
			if sheet.Parent then
				sheet.Size = Vector3.new(3.4, 0.08, len)
				sheet.CFrame = S.face(S.ground(A) + dir * (len / 2) + UP * 0.1, dir)
			end
		end)
		-- due guardie di legno: giacca, testa, colbacco, asta con lo stendardo
		local gs = {}
		for i = 1, 2 do
			local sgn = (i == 1) and 1 or -1
			gs[i] = {
				sgn = sgn,
				pos = S.ground(A) + side * 1.6 * sgn,
				face = dir,
				turn = 0,
				bob = -4,
				shoulder = 0,
				parts = {
					S.part({ size = Vector3.new(1.1, 1.8, 0.7), color = COAT, life = life }),
					S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SKIN, life = life }),
					S.part({ shape = "Cylinder", size = Vector3.new(1.3, 0.9, 0.9), color = HAT, mat = "Fabric", life = life }),
					S.part({ shape = "Cylinder", size = Vector3.new(5, 0.22, 0.22), color = WOOD, life = life }),
					S.part({ size = Vector3.new(0.08, 0.9, 1.2), color = item.colors[2] or c, mat = "Fabric", life = life }),
				},
			}
		end
		S.loop(function(dt, tt)
			if not gs[1].parts[1].Parent then
				return false
			end
			for i = 1, 2 do
				local g = gs[i]
				local base = g.pos + UP * g.bob
				local cf = CFrame.lookAt(base, base + g.face) * CFrame.Angles(0, g.turn, 0)
				local p = g.parts
				p[1].CFrame = cf * CFrame.new(0, 1.1, 0)
				p[2].CFrame = cf * CFrame.new(0, 2.4, 0)
				p[3].CFrame = cf * CFrame.new(0, 3.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
				-- asta: dritta in mano (0) o di traverso sulla spalla (1)
				local upright = cf * CFrame.new(0.9 * g.sgn, 2, -0.3) * CFrame.Angles(0, 0, math.pi / 2)
				local onShoulder = cf * CFrame.new(0, 2.1, 0)
				p[4].CFrame = upright:Lerp(onShoulder, g.shoulder)
				p[5].CFrame = p[4].CFrame * CFrame.new(2.2, 0.5, 0) * CFrame.Angles(0, 0, -math.pi / 2 * (1 - g.shoulder))
			end
			return tt < life
		end, life)
		S.anim(0.3, function(a)
			for i = 1, 2 do
				gs[i].bob = -4 * (1 - S.ease.back(a))
			end
		end)
		-- la marcia sulla pergamena
		S.seq({
			{ 0.35, function()
				local starts = { gs[1].pos, gs[2].pos }
				S.anim(1.1, function(a)
					for i = 1, 2 do
						local g = gs[i]
						local goal = P + side * 2.4 * g.sgn
						g.pos = starts[i]:Lerp(goal, a)
						g.bob = math.abs(math.sin(a * math.pi * 6)) * 0.4
					end
				end)
			end },
			{ 0.55, function()
				S.show("label", A:Lerp(P, 0.3) + UP * 5, { tx = "SINISTR'!", c = COAT, size = 0.8 })
			end },
			{ 0.95, function()
				S.show("label", A:Lerp(P, 0.6) + UP * 5, { tx = "DESTR'!", c = COAT, size = 0.8 })
				S.warn(P, 3.2, 0.7, c)
			end },
			{ 1.5, function()
				for i = 1, 2 do
					gs[i].face = G.flatDir(gs[i].pos, P)
					if gs[i].face.Magnitude < 0.1 then
						gs[i].face = -side * gs[i].sgn
					end
				end
			end },
			{ 1.65, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ALT!", c = c, size = 1.2 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, 3.2, 4 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = rec })
				-- le aste vanno di traverso sulla spalla
				S.anim(0.3, function(a)
					for i = 1, 2 do
						gs[i].shoulder = a
					end
				end)
			end },
			{ 1.85, function()
				S.say(me.model, "DIETRO... FRONT!", c, 0.7)
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 2.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.25, function(a)
					for i = 1, 2 do
						gs[i].turn = math.pi * S.ease.out(a) * gs[i].sgn
					end
				end)
				S.show("label", P + UP * 6, { tx = "FRONT!", c = COAT, size = 1.3 })
				S.hit(me, P, 3.6, 8 * k, { knock = 28, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.75, function()
				for i = 1, 2 do
					for j = 1, #gs[i].parts do
						S.fade(gs[i].parts[j], 0.25)
					end
				end
				S.fade(sheet, 0.25)
			end },
			{ 2.9, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 35, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return guard(me, target, rec)
			end }
		end,
	}
end
