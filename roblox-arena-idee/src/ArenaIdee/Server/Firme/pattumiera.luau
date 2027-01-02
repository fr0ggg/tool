-- PATTUMIERA (stella J, summon): la pattumiera viva avanza e morde come sempre. Ogni tanto si ferma e pesta
-- il suo PEDALE: "CLACK!", il coperchio scatta come una catapulta e lancia una pallottola di cartaccia sul
-- nemico. Poi sopra di lui compare una pattumiera gemella a testa in giu' ("IN CASTIGO!"): gli cade sopra,
-- "SBAM!", e lo tiene chiuso dentro mentre traballa ("TUM! TUM!"). Alla fine si alza di scatto: "FUORI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 145, 150)
	local GREEN = Color3.fromRGB(60, 110, 60)
	local PAPER = Color3.fromRGB(235, 230, 215)

	local function pedal(me, t, rec)
		local model = me.model
		if rec.castigo or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or GREY
		local cB = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cB)
		rec.castigo = true
		S.hold(me, 2.7)
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		-- pedale davanti e coperchio sopra la testa
		local ped = S.part({ size = Vector3.new(1.6, 0.4, 1.2), color = cA, mat = "Metal", life = 1.2 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = cB, life = 1.2 })
		local st = { p = 0, l = 0 }
		S.loop(function(dt, tt)
			if not (lid.Parent and me.alive) then
				return false
			end
			local g = S.ground(me.pos)
			ped.CFrame = S.face(g + d * 1.9 + UP * (0.5 - st.p * 0.3), d) * CFrame.Angles(-st.p * 0.4, 0, 0)
			lid.CFrame = S.face(g + UP * (h + 0.2) - d * 1.4, d) * CFrame.Angles(st.l * 1.9, 0, 0) * CFrame.new(0, 0, 1.6) * CFrame.Angles(0, 0, math.pi / 2)
			return tt < 1.2
		end, 1.2)
		S.warn(P, 3.5, 0.8, c)
		S.say(model, "CLACK!", cA, 0.5)
		S.anim(0.1, function(a)
			st.p = a
		end)
		S.anim(0.15, function(a)
			st.l = a
		end)
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = PAPER, mat = "Fabric", life = 1 })
		S.fly(ball, O + UP * (h + 1), P + UP * 1, 0.65, 6, function()
			S.remove(ball)
		end, 2)
		-- la pattumiera gemella a testa in giu'
		local twin = S.prop("can", "trash", { cA, cB }, 5)
		S.remove(twin, 3.4)
		local ts = { y = 14, wob = 0 }
		S.loop(function(dt, tt)
			if not twin.Parent then
				return false
			end
			S.place(twin, CFrame.new(P + UP * (ts.y + 5)) * CFrame.Angles(math.pi + math.sin(tt * 30) * 0.08 * ts.wob, 0, math.sin(tt * 23) * 0.08 * ts.wob))
			return tt < 3.4
		end, 3.4)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CARTACCIA!", c = PAPER, size = 0.9 })
				S.show("props", P + UP * 1.5, { mode = "cube", c = PAPER, n = 6, size = 0.4 })
				S.hit(me, P, 3.5, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 0.75, function()
				S.say(P + UP * 20, "IN CASTIGO!", cB, 0.9)
				S.warn(P, 4, 0.75, c)
			end },
			{ 1.3, function()
				S.anim(0.18, function(a)
					ts.y = 14 * (1 - a * a)
				end)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				ts.wob = 1
				S.show("label", P + UP * 8, { tx = "SBAM!", c = cA, size = 1.3 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(me, P, 4, 7 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
				S.warn(P, 4, 0.7, cA)
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "TUM! TUM!", cA, 0.5)
			end },
			{ 2.2, function()
				ts.wob = 0
				S.anim(0.3, function(a)
					ts.y = a * 9
				end, function()
					S.fade(twin, 0.3)
				end)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "FUORI!", c = cB, size = 1.2 })
				S.hit(me, P, 4, 3 * k, { knock = 15, up = 28, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				rec.castigo = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.2,
				next = G.now() + 0.5,
				fn = function(me, t)
					return pedal(me, t, rec)
				end,
			}
		end,
	}
end
