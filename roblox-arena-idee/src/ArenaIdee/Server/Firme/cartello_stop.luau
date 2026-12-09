-- CARTELLO DI STOP (stella Q, force): lo STOP che respinge tutti attorno resta. Al primo uso e poi ogni
-- terzo, attorno al nemico spuntano da terra OTTO cartelli di stop in cerchio, uno per ogni lato
-- dell'ottagono: "OTTO LATI, OTTO STOP!". Si mettono a girare come una rotonda, sempre piu' veloci (il
-- cerchio rosso e' l'avviso), poi si fermano di colpo e cadono tutti insieme verso il centro come i petali
-- di un fiore che si chiude: "PLAF!". Il nemico resta sotto, fermo come a un incrocio. "TUTTO FERMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 30, 35)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(150, 150, 160)
	local N = 8
	local R = 6

	local function ring(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.stopT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local posts, faces, rims = {}, {}, {}
		for i = 1, N do
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 0.25, 0.25), color = GREY, mat = "Metal", life = L })
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.18, 2.4, 2.4), color = cW, life = L })
			faces[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.22, 2, 2), color = cR, life = L })
		end
		-- y: salita da terra; ang: giro della rotonda; tilt: caduta verso il centro (0 dritti, ~1.45 a terra)
		local st = { y = -5, ang = 0, spd = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not posts[1].Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			for i = 1, N do
				local a = st.ang + i * 2 * math.pi / N
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local n = -out
				local B = P + out * R + UP * (st.y + math.max(0, (i - 1) * 0.15 * (st.y / -5)))
				local dv = UP * math.cos(st.tilt) + n * math.sin(st.tilt)
				local pc = B + dv * 1.8
				posts[i].CFrame = CFrame.lookAt(pc, pc + dv) * CFrame.Angles(0, math.pi / 2, 0)
				local fc = B + dv * 4.3
				local nrm = n * math.cos(st.tilt) - UP * math.sin(st.tilt)
				rims[i].CFrame = CFrame.lookAt(fc - nrm * 0.02, fc + nrm) * CFrame.Angles(0, math.pi / 2, 0)
				faces[i].CFrame = CFrame.lookAt(fc, fc + nrm) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = -5 * (1 - S.ease.back(a))
		end)
		S.say(P + UP * 9, "OTTO LATI, OTTO STOP!", cW, 0.9)
		S.seq({
			{ 0.4, function()
				S.anim(0.9, function(a)
					st.spd = 1 + a * a * 9
				end)
				S.show("label", P + UP * 6, { tx = "ROTONDA!", c = cW, size = 0.9 })
			end },
			{ 0.8, function()
				S.warn(P, R, 0.85, c)
			end },
			{ 1.3, function()
				st.spd = 0
				S.show("label", P + UP * 7, { tx = "S-T-O-P", c = cR, size = 1 })
			end },
			{ 1.42, function()
				S.anim(0.22, function(a)
					st.tilt = 1.45 * a * a
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLAF!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = R })
				S.shake(P, 0.6)
				S.hit(u, P, R - 0.5, 9 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 2.05, function()
				S.say(P + UP * 8, "TUTTO FERMO!", cW, 0.7)
				S.anim(0.3, function(a)
					st.tilt = 1.45 * (1 - S.ease.back(a))
				end)
			end },
			{ 2.6, function()
				S.anim(0.45, function(a)
					st.y = -5.5 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.stopT or 0) then
				return
			end
			ring(ps, item, w)
		end,
	}
end
