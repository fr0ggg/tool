-- CASSETTA DELLA FRUTTA (stella S, shoot): mele e arance a pioggia sui nemici restano. Al primo tiro e poi ogni
-- quattro, davanti a te si monta da sola una CASSETTA-BOLIDE: quattro ruotine, una bandierina a scacchi e la
-- frutta ammucchiata sopra. "PRONTI... VIA!": sfreccia lungo la corsia accesa sobbalzando, "BRRRUM!", e perde
-- una mela per strada... poi si schianta contro il nemico (il cerchio e' l'avviso): "CRASH!", le assi saltano e
-- mele e arance schizzano in tutte le direzioni. Resta solo la bandierina, piantata dritta: "TRAGUARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 115)
	local APPLE = Color3.fromRGB(210, 40, 40)
	local ORANGE = Color3.fromRGB(245, 145, 30)
	local TYRE = Color3.fromRGB(40, 40, 45)
	local FLAG = Color3.fromRGB(250, 250, 250)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.cassT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = U + d * 3
		local len = math.max(2, (P - A).Magnitude - 1.5)
		local L = 2.8
		local crate = S.part({ size = Vector3.new(2.6, 1.2, 3.4), color = cW, mat = "Wood", life = L })
		local wheels = {}
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.9, 0.9), color = TYRE, life = L })
		end
		local pole = S.part({ size = Vector3.new(0.12, 2.2, 0.12), color = TYRE, life = L + 0.6 })
		local flag = S.part({ size = Vector3.new(0.05, 0.7, 1.1), color = FLAG, life = L + 0.6 })
		local fruits = {}
		for i = 1, 4 do
			fruits[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and cO or APPLE, life = L })
		end
		-- s = strada fatta, y = arrivo dall'alto, roll = giro delle ruote, crashed = cassetta sfasciata
		local st = { s = 0, y = 6, roll = 0, bump = 0 }
		S.loop(function(dt, t)
			if not crate.Parent or st.crashed then
				return false
			end
			local F = S.face(A + d * st.s + UP * (st.y + 0.95 + st.bump), d)
			crate.CFrame = F
			for i = 1, 4 do
				local x = (i <= 2) and -1.45 or 1.45
				local z = (i % 2 == 0) and -1.2 or 1.2
				wheels[i].CFrame = F * CFrame.new(x, -0.5, z) * CFrame.Angles(st.roll, 0, 0)
			end
			for i = 1, 4 do
				if not (st.lost == i) then
					fruits[i].CFrame = F * CFrame.new(((i - 1) % 2 - 0.5) * 1, 0.9, (i <= 2 and -0.7 or 0.7))
				end
			end
			pole.CFrame = F * CFrame.new(0.9, 1.6, 1.4)
			flag.CFrame = F * CFrame.new(0.9, 2.3, 1.95) * CFrame.Angles(math.sin(t * 12) * 0.2, 0, 0)
			return true
		end, L)
		S.anim(0.25, function(a)
			st.y = 6 * (1 - a * a)
		end, function()
			S.say(crate, "PRONTI... VIA!", cW, 0.6)
		end)
		S.seq({
			{ 0.35, function()
				local mid = A + d * (len / 2)
				S.part({ size = Vector3.new(3, 0.12, len), cf = CFrame.lookAt(mid + UP * 0.08, mid + d + UP * 0.08), color = c, neon = true, transp = 0.55, life = 1.1 })
				S.warn(P, 3.5, 1.0, c)
			end },
			{ 0.6, function()
				S.show("label", A + UP * 4, { tx = "BRRRUM!", c = cO, size = 1 })
				local seen = {}
				local last = A
				S.anim(0.75, function(a)
					st.s = len * a * a
					st.roll = st.roll + 0.5
					st.bump = math.abs(math.sin(a * 18)) * 0.25
					local now = A + d * st.s
					if u.alive then
						S.sweep(u, last + UP * 1.5, now + UP * 1.5, 1.8, 3 * k, { knock = 10, fx = item.fx, bag = bag }, seen)
					end
					last = now
					if a > 0.4 and not st.lost then
						st.lost = 1
						local p0 = fruits[1].Position
						S.fly(fruits[1], p0, S.ground(p0 - d * 3) + UP * 0.45, 0.4, 2)
					end
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				st.crashed = true
				local C = A + d * len
				S.show("label", P + UP * 5, { tx = "CRASH!", c = cO, size = 1.4 })
				S.fx("blast", { c = cW, pos = C + UP, r = 3.5 })
				S.hit(u, P, 4, 9 * k, { knock = 26, up = 16, slow = 1.5, fx = item.fx, bag = bag })
				local list = { crate, fruits[2], fruits[3], fruits[4], wheels[1], wheels[2], wheels[3], wheels[4] }
				for i = 1, #list do
					local ang = i / #list * math.pi * 2
					local p0 = list[i].Position
					local to = S.ground(C + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (3 + i % 3)) + UP * 0.4
					S.fly(list[i], p0, to, 0.5, 3 + i % 2 * 2, nil, 1)
				end
				pole.CFrame = CFrame.new(C + UP * 1.1)
				flag.CFrame = CFrame.new(C + UP * 1.9 + d * 0.55)
			end },
			{ 1.8, function()
				S.say(pole, "TRAGUARDO!", FLAG, 0.7)
			end },
			{ 2.3, function()
				for i = 1, 4 do
					S.fade(fruits[i], 0.3)
					S.fade(wheels[i], 0.3)
				end
				S.fade(crate, 0.3)
			end },
			{ 3.0, function()
				S.fade(pole, 0.3)
				S.fade(flag, 0.3)
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cassT or 0) then
				return
			end
			G.after(0.15, function()
				go(ps, item, w)
			end, "cassetta_frutta")
		end,
	}
end
