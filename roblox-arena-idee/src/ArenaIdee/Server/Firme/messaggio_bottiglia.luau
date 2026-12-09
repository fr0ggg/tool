-- MESSAGGIO IN BOTTIGLIA (stella L, summon): il pirata naufrago arriva ad aiutarti come sempre. Ogni tanto
-- si ferma, alza la sua bottiglia verde e la stappa: "POP!", il tappo vola in fronte al nemico. Il rotolo
-- del messaggio esce e si srotola per terra sotto di lui come un tappeto, con un pensiero gentile
-- ("SORRIDI, SEI SPECIALE!"). Il pirata si commuove... e il rotolo si riavvolge di scatto: "ARROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(90, 190, 120)
	local CORK = Color3.fromRGB(170, 120, 70)
	local PAPER = Color3.fromRGB(240, 225, 180)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local MSG = { "SORRIDI, SEI SPECIALE!", "OGGI SARA' UNA BELLA GIORNATA!", "CHIUNQUE TU SIA: SEI FORTE!", "UN ABBRACCIO DAL MARE!" }

	local function letter(me, t, rec)
		local model = me.model
		if me.lettera or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = GLASS
		local c = G.fxColor(item.fx, GOLD)
		local cP = item.colors[2] and PAPER:Lerp(item.colors[2], 0.15) or PAPER
		me.lettera = true
		S.hold(me, 3.2)
		local M = G.pos(me)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local hand = M + side * 1.6 + UP * 2.5 + d * 0.8
		local bottle = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.2, 1.2), color = cG, mat = "Glass", transp = 0.3, life = 3.2, cf = CFrame.new(hand) * VERT })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.5, 0.5), color = cG, mat = "Glass", transp = 0.3, life = 3.2, cf = CFrame.new(hand + UP * 1.5) * VERT })
		local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.45, 0.45), color = CORK, life = 3.2, cf = CFrame.new(hand + UP * 2.1) * VERT })
		S.pose(model, "ArmR", CFrame.Angles(0, 0, -2.4), 0.2)
		S.say(model, "UN MESSAGGIO PER ME?", GOLD, 0.8)
		S.warn(P, 3, 0.7, c)
		local strip, roll
		local S0 = P - d * 4
		local LEN = 9
		local st = { len = 0 }
		local function lay()
			if not (strip and strip.Parent) then
				return
			end
			local l = math.max(0.1, st.len)
			strip.Size = Vector3.new(3, 0.12, l)
			strip.CFrame = CFrame.lookAt(S0 + d * (l / 2) + UP * 0.1, S0 + d * (l / 2 + 1) + UP * 0.1)
			roll.CFrame = CFrame.lookAt(S0 + d * l + UP * 0.55, S0 + d * l + UP * 0.55 + side) * CFrame.Angles(0, math.pi / 2, 0)
		end
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(neck, "POP!", CORK, 0.6)
				S.fly(cork, cork.Position, P + UP * 3, 0.2, 2, function()
					S.fade(cork, 0.3)
					if me.alive then
						S.show("label", P + UP * 5, { tx = "TOC!", c = CORK, size = 0.9 })
						S.hit(me, P, 3, 4 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = rec })
					end
				end)
			end },
			{ 0.95, function()
				if not S.alive(rec) then
					return
				end
				roll = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 1, 1), color = cP, life = 2.3 })
				strip = S.part({ size = Vector3.new(3, 0.12, 0.1), color = cP, mat = "Fabric", life = 2.3 })
				S.fly(roll, neck.Position, S0 + UP * 0.55, 0.3, 3)
				S.warn(P, 4, 1.25, c)
			end },
			{ 1.25, function()
				S.anim(0.5, function(a)
					st.len = LEN * S.ease.out(a)
					lay()
				end)
			end },
			{ 1.6, function()
				if not (strip and strip.Parent) then
					return
				end
				S.say(strip, MSG[math.random(1, #MSG)], Color3.fromRGB(60, 40, 20), 1.2)
				S.say(model, "CHE BELLO... SNIF!", GOLD, 0.8)
				S.show("glyphs", P + UP * 3, { tx = "♥", c = Color3.fromRGB(255, 120, 160), n = 6 })
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.len = LEN * (1 - a * 0.9)
					lay()
				end)
			end },
			{ 2.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ARROTOLATO!", c = c, size = 1.3 })
				S.fx("poof", { c = cP, pos = P + UP, r = 3 })
				S.hit(me, P, 4, 8 * k, { knock = 10, up = 18, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				if strip then
					S.fade(strip, 0.3)
					S.fade(roll, 0.3)
				end
				S.fade(bottle, 0.3)
				S.fade(neck, 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.25)
				if me.alive then
					S.say(model, "RISPONDERO' DOMANI!", GOLD, 0.7)
				end
			end },
			{ 3.2, function()
				me.lettera = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 3, next = G.now() + 0.4, fn = function(me, t)
				return letter(me, t, rec)
			end }
		end,
	}
end
