-- OVERBOOKING (stella R, force): "Non c'e' posto!" e tutti spinti fuori, come sempre. Al primo uso e poi ogni
-- terzo, accanto al nemico cominciano a piovere dal cielo SEDILI imbottiti, tutti con lo stesso numero:
-- "12B!... 12B!... 12B!". Si impilano uno sull'altro in una torre sempre piu' alta e traballante (il cerchio
-- e' l'avviso), finche' l'ultimo, quello di troppo, la fa pendere... e crollare tutta sul nemico: "TUTTI
-- SEDUTI?!". I sedili rimbalzano via da tutte le parti e resta solo un cartellino: "POSTI ESAURITI".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEAT = Color3.fromRGB(200, 40, 50)
	local TRIM = Color3.fromRGB(245, 245, 245)
	local N = 5
	local STEP = 1.25

	local function stack(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.postiT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SEAT
		local cT = item.colors[2] or TRIM
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 3
		local axis = Vector3.new(0, 1, 0):Cross(P - Q).Unit
		local rot = CFrame.lookAt(Vector3.new(0, 0, 0), -d)
		local L = 3.3
		local seats = {}
		for i = 1, N do
			seats[i] = {
				S.part({ size = Vector3.new(2.4, 0.6, 2.2), color = cS, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(2.4, 2.1, 0.45), color = cS, mat = "Fabric", life = L }),
				S.part({ size = Vector3.new(2, 0.5, 0.5), color = cT, life = L }),
			}
		end
		-- drop: quanto manca all'arrivo di ogni sedile (in studs); lean: inclinazione della torre
		-- free: dopo il crollo ogni sedile vola per conto suo
		local st = { drop = {}, lean = 0, wob = 0, free = false }
		for i = 1, N do
			st.drop[i] = 40
		end
		local function draw(i, cf)
			local s = seats[i]
			s[1].CFrame = cf
			s[2].CFrame = cf * CFrame.new(0, 1.3, 1)
			s[3].CFrame = cf * CFrame.new(0, 2.4, 1)
		end
		S.loop(function(dt, t)
			if not seats[1][1].Parent then
				return false
			end
			if st.free then
				return true
			end
			local ang = st.lean + math.sin(t * 7) * 0.05 * st.wob
			local tower = CFrame.new(Q) * CFrame.fromAxisAngle(axis, ang)
			for i = 1, N do
				local h = 0.3 + (i - 1) * STEP + st.drop[i]
				draw(i, tower * CFrame.new(0, h, 0) * rot * CFrame.Angles(0, (i % 2) * 0.25 - 0.12, 0))
			end
			return true
		end, L)
		S.say(u.model, "NON C'E' POSTO!", cS, 0.6)
		S.warn(P, 3.8, 1.6, c)
		for i = 1, N do
			G.after(0.1 + (i - 1) * 0.26, function()
				S.anim(0.2, function(a)
					st.drop[i] = 40 * (1 - a * a)
				end, function()
					S.say(seats[i][2], "12B!", cT, 0.4)
					st.wob = i / N
					S.fx("thud", { pos = Q, r = 1.5 })
				end)
			end, "overbooking")
		end
		S.seq({
			{ 1.45, function()
				S.show("label", Q + UP * 9, { tx = "UNO DI TROPPO!", c = cT, size = 0.8 })
				S.anim(0.3, function(a)
					st.lean = 1.3 * a * a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.free = true
				for i = 1, N do
					local s = seats[i]
					local from = s[1].Position
					local to = S.ground(P + Vector3.new(math.random() * 10 - 5, 0, math.random() * 10 - 5)) + UP * 0.4
					for j = 1, 3 do
						local off = s[j].Position - from
						S.fly(s[j], s[j].Position, to + off, 0.45 + i * 0.03, 4 + i, nil, 1)
					end
				end
				S.show("label", P + UP * 7, { tx = "TUTTI SEDUTI?!", c = c, size = 1.3 })
				S.fx("crater", { pos = P, r = 3 })
				S.shake(P, 0.7)
				S.hit(u, P, 3.8, 10 * k, { knock = 20, up = 12, stun = 0.4, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.say(P + UP * 3, "POSTI ESAURITI", cT, 0.8)
			end },
			{ 2.8, function()
				for i = 1, N do
					for j = 1, 3 do
						S.fade(seats[i][j], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.postiT or 0) then
				return
			end
			stack(ps, item, w)
		end,
	}
end
