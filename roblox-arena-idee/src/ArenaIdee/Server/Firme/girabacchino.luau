-- GIRABACCHINO (stella Q, beam): il raggio lento che rallenta resta. In piu' sopra il nemico si pianta un
-- vecchio trapano a manovella gigante e la manovella gira piano piano, "CRIIK... CRIIK...": la segatura
-- si allarga in cerchio e il nemico rallenta. Poi la punta sfonda: "BUCO!", il nemico ci sprofonda fino
-- alla vita... e "PLOP!" schizza fuori come un tappo di spumante, in una fontana di trucioli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local IRON = Color3.fromRGB(105, 110, 120)
	local DUST = Color3.fromRGB(225, 190, 130)

	local function drill(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.bucoT = G.now() + 4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cI = item.colors[2] or IRON
		local c = G.fxColor(item.fx, DUST)
		local P = S.ground(G.pos(e))
		local life = 3.4
		local bit = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = cI, mat = "Metal", life = life })
		local low = S.part({ shape = "Cylinder", size = Vector3.new(2.5, 0.6, 0.6), color = cI, mat = "Metal", life = life })
		local armA = S.part({ size = Vector3.new(2.6, 0.4, 0.4), color = cI, mat = "Metal", life = life })
		local armB = S.part({ size = Vector3.new(2.6, 0.4, 0.4), color = cI, mat = "Metal", life = life })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.9, 0.9), color = cW, mat = "Wood", life = life })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.6, 0.6), color = cI, mat = "Metal", life = life })
		local knob = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), color = cW, mat = "Wood", life = life })
		local dust = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = DUST, mat = "Sand", life = life })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 0.1, 0.1), color = Color3.fromRGB(25, 20, 18), transp = 1, life = life })
		-- y = quota della punta, rot = giro della manovella, dr/hr = raggi di segatura e buco
		local st = { y = 12, rot = 0, rate = 2, dr = 0.5, hr = 0.1 }
		S.loop(function(dt)
			if not bit.Parent then
				return false
			end
			st.rot = st.rot + dt * st.rate
			local base = P + UP * st.y
			local spin = CFrame.Angles(0, st.rot, 0)
			local V = CFrame.Angles(0, 0, math.pi / 2)
			bit.CFrame = CFrame.new(base + UP * 1.5) * spin * V
			low.CFrame = CFrame.new(base + UP * 4.2) * spin * V
			local crank = CFrame.new(base + UP * 6.6) * spin
			armA.CFrame = crank * CFrame.new(1.3, -1.2, 0)
			armB.CFrame = crank * CFrame.new(1.3, 1.2, 0)
			handle.CFrame = crank * CFrame.new(2.4, 0, 0) * V
			top.CFrame = CFrame.new(base + UP * 9) * spin * V
			knob.CFrame = CFrame.new(base + UP * 10.3)
			dust.Size = Vector3.new(0.2, st.dr * 2, st.dr * 2)
			dust.CFrame = CFrame.new(P + UP * 0.1) * V
			hole.Size = Vector3.new(0.22, st.hr * 2, st.hr * 2)
			hole.CFrame = CFrame.new(P + UP * 0.12) * V
			return true
		end, life)
		S.say(u.model, "PIANO PIANO...", cW, 0.8)
		S.anim(0.35, function(a)
			st.y = 12 * (1 - S.ease.out(a))
		end, function()
			S.fx("thud", { pos = P, r = 1.5 })
		end)
		S.warn(P, 3.5, 0.9, c)
		S.seq({
			{ 0.5, function()
				S.say(P + UP * 13, "CRIIK... CRIIK...", cW, 1.2)
			end },
			{ 0.9, function()
				if not (u.alive and bit.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SEGATURA!", c = DUST, size = 0.8 })
				S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = bag })
				S.anim(1, function(a)
					st.dr = 0.5 + 3.5 * a
					st.y = -1.2 * a
				end)
				S.warn(P, 3.5, 0.9, c)
			end },
			{ 1.8, function()
				if not (u.alive and bit.Parent) then
					return
				end
				hole.Transparency = 0
				st.rate = 16
				S.anim(0.15, function(a)
					st.hr = 0.1 + 3 * a
				end)
				S.show("label", P + UP * 6, { tx = "BUCO!", c = cW, size = 1.1 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 0.6, c)
				S.say(P + UP * 4, "GLUB!", cI, 0.5)
			end },
			{ 2.4, function()
				if not (u.alive and bit.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PLOP!", c = DUST, size = 1.4 })
				S.show("props", P, { mode = "cube", c = DUST, c2 = cW, n = 12, r = 7, size = 0.4 })
				S.show("smoke", P + UP * 2, { c = DUST, n = 6 })
				S.hit(u, P, 3.5, 7 * k, { knock = 8, up = 45, fx = item.fx, bag = bag })
				local y0 = st.y
				S.anim(0.5, function(a)
					st.y = y0 + 14 * a
					st.rate = 16 + 20 * a
				end)
			end },
			{ 2.9, function()
				S.fade(dust, 0.4)
				S.fade(hole, 0.4)
				S.fade(knob, 0.3)
				S.fade(handle, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.bucoT or 0) then
				return
			end
			drill(ps, item, w)
		end,
	}
end
