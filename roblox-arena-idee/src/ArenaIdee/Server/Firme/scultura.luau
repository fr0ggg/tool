-- SCULTURA (stella S, summon): la scultura che si sveglia e ti fa da guardia resta. Ogni tanto pero' si
-- mette in posa e annuncia "ARTE MODERNA!": dal suo piedistallo saltano fuori tre forme di pietra. Il CUBO
-- vola sopra il nemico e cade di piatto, "TONF!"; la SFERA atterra di lato e gli rotola addosso, "ROLL!"
-- (prima si accendono il cerchio e la corsia). Infine sotto i suoi piedi spunta un PIEDISTALLO che lo alza
-- in aria come un'opera esposta: "L'OPERA SEI TU!", con la targhetta d'ottone: "SENZA TITOLO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(200, 200, 195)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local BRASS = Color3.fromRGB(210, 170, 70)

	local function art(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STONE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, BRASS)
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local sd = Vector3.new(-d.Z, 0, d.X)
		local top = me.pos + UP * 6
		S.say(model, "ARTE MODERNA!", c, 0.8)
		S.fx("poof", { c = cW, pos = top, r = 2 })
		local cube = S.part({ size = Vector3.new(3.4, 3.4, 3.4), color = cS, mat = "Marble", life = 3.4, cf = CFrame.new(top) })
		local ball = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = cW, mat = "Marble", life = 3.4, cf = CFrame.new(top) })
		-- 1) il cubo vola sopra e cade
		S.fly(cube, top, P + UP * 10, 0.4, 4, nil, 1)
		S.seq({
			{ 0.25, function()
				S.warn(P, 3, 0.65, c)
			end },
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.15, function(a)
					cube.CFrame = CFrame.new(P + UP * (10 - 8.3 * a * a))
				end, function()
					S.show("label", P + UP * 5, { tx = "TONF!", c = cS, size = 1 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(me, P, 3, 5 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
					S.fade(cube, 0.6)
				end)
			end },
		})
		-- 2) la sfera atterra di lato e rotola attraverso
		local A = S.ground(P - sd * 8) + UP * 1.7
		local B = S.ground(P + sd * 8) + UP * 1.7
		S.fly(ball, top, A, 0.5, 5)
		S.seq({
			{ 0.95, function()
				S.part({ size = Vector3.new(16, 0.08, 3), color = c, neon = true, transp = 0.5, life = 0.65, cf = CFrame.fromMatrix(P + UP * 0.05, sd, UP) })
				S.warn(P, 2.6, 0.6, c)
			end },
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", A + UP * 3, { tx = "ROLL!", c = cW, size = 0.9 })
				local seen = {}
				local last = A
				S.anim(0.35, function(a)
					local cur = A:Lerp(B, a)
					ball.CFrame = CFrame.new(cur) * CFrame.fromAxisAngle(d, -a * 9)
					S.sweep(me, last, cur, 2.4, 4 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
					last = cur
				end, function()
					S.fade(ball, 0.4)
				end)
			end },
		})
		-- 3) il piedistallo: l'opera sei tu
		S.seq({
			{ 1.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(P + UP * 7, "E ORA...", c, 0.5)
				S.warn(P, 3.2, 0.65, c)
			end },
			{ 2.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local ped = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5, 5), color = cW, mat = "Marble", life = 1.4 })
				local plate = S.part({ size = Vector3.new(2.6, 0.9, 0.1), color = BRASS, mat = "Metal", life = 1.4 })
				S.anim(0.15, function(a)
					local h = 4 * S.ease.back(a)
					ped.Size = Vector3.new(math.max(h, 0.1), 5, 5)
					ped.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					plate.CFrame = CFrame.lookAt(P - d * 2.56 + UP * (h * 0.5), P - d * 3.56 + UP * (h * 0.5))
				end)
				S.show("label", P + UP * 8, { tx = "L'OPERA SEI TU!", c = c, size = 1.2 })
				S.hit(me, P, 3.2, 7 * k, { knock = 4, up = 30, fx = item.fx, bag = rec })
				S.say(plate, "SENZA TITOLO", BRASS, 0.9)
				G.after(0.9, function()
					S.fade(ped, 0.4)
					S.fade(plate, 0.4)
				end, "scultura piedistallo via")
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				fn = function(me, t)
					return art(me, t, rec)
				end,
			}
		end,
	}
end
