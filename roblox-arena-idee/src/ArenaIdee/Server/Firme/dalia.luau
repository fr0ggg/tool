-- DALIA (stella S, shoot): i petali sparati a raggiera restano. Al primo colpo e poi ogni cinque, sopra il
-- nemico si apre una DALIA POMPON, una palla di petali a tubetto perfetta come un disegno col compasso, che
-- fa la maestrina di matematica: "1, 1, 2, 3, 5, 8!". I petali scendono a ondate da 1, 1, 2, 3, 5 e 8,
-- ognuno sul suo cerchietto, disposti proprio come nella dalia vera: lungo la SPIRALE perfetta che gira e
-- si stringe verso il centro. L'ultima ondata da otto si chiude tutta attorno a lui: "GEOMETRIA PERFETTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAGENTA = Color3.fromRGB(215, 40, 140)
	local YELLOW = Color3.fromRGB(255, 205, 50)
	local GOLDEN = 2.39996
	local WAVES = { 1, 1, 2, 3, 5, 8 }

	local function spiral(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local cM = item.colors[1] or MAGENTA
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cM)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local C = P + UP * 9
		local st = { on = true, s = 0.2 }
		local ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cM, mat = "Fabric", life = L })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.8, 4.8), color = cY, neon = true, life = L })
		S.loop(function(dt, t)
			if not (st.on and ball.Parent) then
				return false
			end
			local s = st.s
			ball.Size = Vector3.new(4, 4, 4) * s
			ball.CFrame = CFrame.new(C) * CFrame.Angles(0, t * 1.5, 0)
			ring.Size = Vector3.new(0.4, 4.8 * s, 4.8 * s)
			ring.CFrame = CFrame.new(C) * CFrame.Angles(0, t * 1.5, math.pi / 2) * CFrame.Angles(0.3 * math.sin(t * 2), 0, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.s = 0.2 + 0.8 * S.ease.back(a)
		end)
		S.say(C + UP * 3, "1, 1, 2, 3, 5, 8!", cY, 1)
		local n = 20
		local t0 = 0.35
		for wv = 1, #WAVES do
			local pts = {}
			for j = 1, WAVES[wv] do
				local r = 0.75 * math.sqrt(n)
				local a = n * GOLDEN
				pts[j] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r
				n = n - 1
			end
			local last = wv == #WAVES
			G.after(t0, function()
				S.show("label", C + UP * 4.5, { tx = tostring(WAVES[wv]) .. "!", c = cY, size = 0.6 + wv * 0.12 })
				if last then
					S.warn(P, 3.2, 0.5, c)
				end
				for j = 1, #pts do
					local Q = pts[j]
					S.warn(Q, 1.4, 0.5, c)
					local pe = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.45, 0.45), color = (j % 2 == 0) and cY or cM, mat = "Fabric", life = 1.4 })
					S.fly(pe, C + (Q - P) * 0.4, Q + UP * 0.4, 0.5, 1.5, function()
						S.fade(pe, 0.4)
					end, 0.75)
				end
				G.after(0.5, function()
					if not (u.alive and w.item == item) then
						return
					end
					local seen = {}
					local dmg = last and 7 * k or (wv == 5 and 3 or 2) * k
					for j = 1, #pts do
						local _, list = S.hit(u, pts[j], 1.6, dmg, { knock = last and 14 or 3, up = last and 16 or nil, fx = item.fx, bag = w, skip = seen })
						for q = 1, #list do
							seen[list[q].u] = true
						end
					end
					if last then
						S.show("label", P + UP * 7, { tx = "GEOMETRIA PERFETTA!", c = cM, size = 1.2 })
						S.show("ring", P + UP, { c = cY, r = 3.2, n = 2 })
						S.hit(u, P, 3.2, 3 * k, { knock = 14, fx = item.fx, bag = w, skip = seen })
					end
				end, "dalia petali")
			end, "dalia ondata")
			t0 = t0 + 0.38
		end
		G.after(3, function()
			st.on = false
			S.fade(ball, 0.4)
			S.fade(ring, 0.4)
		end, "dalia fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			spiral(ps, item, w)
		end,
	}
end
