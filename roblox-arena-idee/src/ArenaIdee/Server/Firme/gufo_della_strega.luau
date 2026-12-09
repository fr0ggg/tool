-- CIVETTA DELLA STREGA (stella L, summon): la civetta lancia stelline che addormentano, come sempre. Ogni
-- tanto pero' sopra il nemico compare un grande LAMPADARIO col paralume a pois, appeso a niente, con la sua
-- cordicella. La civetta la afferra col becco: "E' ORA DI DORMIRE!" (il cerchio e' l'avviso). "CLIC!": la
-- luce si spegne, sotto di lui si fa buio pesto e lui crolla addormentato, mentre nel buio si accendono due
-- occhioni gialli: "UH-UH...". Poi "CLIC!" di nuovo: la lampadina si riaccende a tutta luce, "SVEGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(120, 60, 170)
	local YELLOW = Color3.fromRGB(255, 225, 80)
	local DARK = Color3.fromRGB(20, 15, 40)
	local BULB = Color3.fromRGB(255, 250, 200)

	local function lamp(me, t, rec)
		local model = me.model
		if me.lampada or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cV = item.colors[1] or PURPLE
		local cY = item.colors[3] or YELLOW
		local c = G.fxColor(item.fx, cV)
		me.lampada = true
		S.hold(me, 3.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local h0 = me.hover or 0
		local L = 3.3
		local top = P + UP * 10
		local shade = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 3.6, 3.6), color = cV, life = L,
			cf = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2) })
		local dots = {}
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cY, life = L,
				pos = top + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.75 })
		end
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = BULB, neon = true, life = L, pos = top - UP * 1.6 })
		local cord = S.part({ size = Vector3.new(0.1, 1, 0.1), color = Color3.fromRGB(240, 240, 240), life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cY, life = L })
		local st = { tug = 0 }
		local spot = S.ground(P + side * 3)
		local p0 = S.ground(me.pos)
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = p0:Lerp(spot, a)
				me.facing = -side
			end
		end)
		S.loop(function()
			if not (cord.Parent and me.alive) then
				return false
			end
			local beak = me.pos + UP * ((me.hover or 0) + (me.height or 3) * 0.7) - side * 0.6
			local a = top + side * 1.2 - UP * 1
			cord.Size = Vector3.new(0.1, math.max(0.2, (beak - a).Magnitude), 0.1)
			cord.CFrame = CFrame.lookAt((a + beak) / 2, beak) * CFrame.Angles(math.pi / 2, 0, 0)
			knob.CFrame = CFrame.new(beak)
			return true
		end, L)
		S.say(model, "E' ORA DI DORMIRE!", cV, 0.8)
		S.warn(P, 4.5, 0.9, c)
		local dark
		local function tug()
			S.pose(model, "WingL", CFrame.Angles(0, 0, 1), 0.1)
			S.pose(model, "WingR", CFrame.Angles(0, 0, -1), 0.1)
			S.anim(0.25, function(a)
				if me.alive then
					me.hover = h0 - 1.2 * math.sin(a * math.pi)
				end
			end, function()
				me.hover = h0
				S.pose(model, "WingL", CFrame.new(), 0.15)
				S.pose(model, "WingR", CFrame.new(), 0.15)
			end)
		end
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				tug()
				bulb.Material = Enum.Material.SmoothPlastic
				bulb.Color = Color3.fromRGB(90, 90, 80)
				S.show("label", P + UP * 6, { tx = "CLIC!", c = cY, size = 1 })
				dark = S.part({ shape = "Cylinder", size = Vector3.new(7, 9, 9), color = DARK, transp = 0.35, life = 1.6,
					cf = CFrame.new(P + UP * 3.4) * CFrame.Angles(0, 0, math.pi / 2) })
				local _, list = S.hit(me, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.5, 1, me)
				end
				S.show("glyphs", P + UP * 5, { tx = "Zz", c = cY, n = 5, mode = "rise" })
			end },
			{ 1.3, function()
				if not dark or not dark.Parent then
					return
				end
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 0.4), color = cY, neon = true, life = 1.1,
						cf = CFrame.lookAt(P + UP * 4.5 + side * (i == 1 and -0.8 or 0.8) - d * 2, P + UP * 4.5 - d * 6) })
				end
				S.say(P + UP * 6, "UH-UH...", cY, 0.8)
				S.warn(P, 4.5, 0.8, cY)
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				tug()
				if dark and dark.Parent then
					S.remove(dark)
				end
				bulb.Material = Enum.Material.Neon
				bulb.Color = BULB
				bulb.Size = Vector3.new(2.4, 2.4, 2.4)
				S.show("label", P + UP * 7, { tx = "CLIC! SVEGLIA!", c = cY, size = 1.3 })
				S.flash(P + UP * 3, BULB, 6)
				S.hit(me, P, 4.5, 7 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				S.fade(shade, 0.4)
				S.fade(bulb, 0.4)
				S.fade(cord, 0.3)
				S.fade(knob, 0.3)
				for i = 1, 3 do
					S.fade(dots[i], 0.3)
				end
			end },
			{ 3.4, function()
				me.lampada = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return lamp(me, t, rec)
			end }
		end,
	}
end
