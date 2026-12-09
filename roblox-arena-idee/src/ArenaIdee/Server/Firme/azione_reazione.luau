-- AZIONE E REAZIONE (stella O, shield): lo scudo che rimanda indietro i colpi resta. In piu' parte
-- l'esperimento del palloncino a razzo: tra te e il nemico si tende un filo con due paletti, e una cannuccia
-- con un palloncino lungo attaccato col nastro. "PUFF! PUFF!": si gonfia (e se intanto ti colpiscono si gonfia
-- di piu': "GRAZIE PER LA SPINTA!"). "AZIONE...": l'aria esce dietro, "FSSSH!", e il palloncino schizza in
-- avanti lungo il filo fino al nemico (il cerchio e' l'avviso): "...REAZIONE!", "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 170)
	local BLUE = Color3.fromRGB(110, 190, 255)
	local STRAW = Color3.fromRGB(250, 250, 250)
	local POLE = Color3.fromRGB(150, 110, 70)

	local function rocket(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "NESSUNA REAZIONE?", BLUE, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cP = PINK
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local H = 3.6
		local A = S.ground(G.pos(u)) + d * 2 + UP * H
		local E = P + d * 1.8 + UP * H
		local B = P + UP * H
		local L = 2.6
		local len = (E - A).Magnitude
		local wire = S.part({ size = Vector3.new(0.08, 0.08, len), color = STRAW, cf = CFrame.lookAt((A + E) / 2, E), life = L })
		local p1 = S.part({ size = Vector3.new(0.35, H + 0.4, 0.35), color = POLE, mat = "Wood", cf = CFrame.new(A - UP * (H / 2 - 0.2)), life = L })
		local p2 = S.part({ size = Vector3.new(0.35, H + 0.4, 0.35), color = POLE, mat = "Wood", cf = CFrame.new(E - UP * (H / 2 - 0.2)), life = L })
		local straw = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.3, 0.3), color = STRAW, life = L })
		local body = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.2, 0.2), color = cP, life = L })
		local capF = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cP, life = L })
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cP, life = L })
		local st = { at = A + d * 0.8, puff = 0, bonus = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.fromMatrix(st.at, d, UP)
			straw.CFrame = cf
			local r = 0.3 + 0.9 * st.puff + 0.15 * st.bonus
			local bl = 0.4 + 2.2 * st.puff + 0.3 * st.bonus
			local wob = math.sin(t * 30) * 0.05 * st.puff
			body.Size = Vector3.new(bl, 2 * r + wob, 2 * r + wob)
			body.CFrame = cf * CFrame.new(0, -r - 0.15, 0)
			capF.Size = Vector3.new(1, 1, 1) * (2 * r + wob)
			capF.CFrame = cf * CFrame.new(bl / 2, -r - 0.15, 0)
			knot.CFrame = cf * CFrame.new(-bl / 2 - 0.25, -r - 0.15, 0)
			return u.alive
		end, L)
		-- se ti colpiscono mentre si gonfia, si gonfia di piu'
		local stop = S.onHurt(u, function()
			if st.bonus < 3 then
				st.bonus = st.bonus + 1
				S.say(u.model, "GRAZIE PER LA SPINTA!", cB, 0.6)
			end
		end, 1.1)
		S.say(knot, "PUFF! PUFF!", cP, 0.8)
		S.anim(0.9, function(a)
			st.puff = S.ease.out(a)
		end)
		S.seq({
			{ 0.3, function()
				S.warn(P, 3, 1.25, c)
			end },
			{ 1.1, function()
				stop()
				if not u.alive then
					return
				end
				S.say(A + UP * 2, "AZIONE...", cB, 0.5)
				S.show("smoke", st.at - d * 2, { c = Color3.new(1, 1, 1), n = 5 })
				S.show("label", st.at - d * 3 + UP, { tx = "FSSSH!", c = Color3.new(1, 1, 1), size = 0.7 })
				local from = st.at
				local seen = {}
				local prev = from
				local dmg = (7 + 2 * st.bonus) * k
				S.anim(0.4, function(a)
					st.at = from:Lerp(B, a * a)
					S.sweep(u, prev, st.at - UP * 1.2, 1.8, dmg, { knock = 18, fx = item.fx, bag = bag }, seen)
					prev = st.at - UP * 1.2
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "...REAZIONE!", c = cB, size = 1.2 })
					S.show("label", P + UP * 4.5, { tx = "POP!", c = cP, size = 1 })
					S.show("confetti", B, { c = cP, c2 = cB, n = 14 })
					S.hit(u, P, 3, 3 * k, { knock = 8, stun = 0.4, fx = item.fx, bag = bag })
					S.fade(body, 0.1)
					S.fade(capF, 0.1)
					S.fade(knot, 0.1)
					S.fade(straw, 0.3)
				end)
			end },
			{ 1.95, function()
				S.say(u.model, "UGUALE E CONTRARIA!", cB, 0.5)
				S.fade(wire, 0.4)
				S.fade(p1, 0.4)
				S.fade(p2, 0.4)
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
				rocket(ps, item)
			end, "azione_reazione")
		end,
	}
end
