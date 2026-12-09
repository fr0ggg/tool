-- SELLA (stella S, buff): in sella galoppi via veloce e salti gli ostacoli, come sempre. In piu' accanto a te
-- compare una seconda sella con la coperta rossa... ma il cavallo non si vede! Le staffe ballonzolano, "HIIIH!",
-- e un CAVALLO INVISIBILE parte al galoppo verso il nemico: si vedono solo la sella che sobbalza e le impronte
-- di zoccolo che spuntano dal nulla nella polvere, "CLOP CLOP CLOP". Davanti a lui si impenna (la sella si
-- drizza, il cerchio e' l'avviso) e ricade sugli zoccoli davanti: "PATAPUM!", e chi c'era vola via in un
-- polverone. Poi la sella torna da te al trotto, tutta fiera: "BRAVO, CAVALLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(120, 70, 35)
	local BLANKET = Color3.fromRGB(190, 40, 45)
	local DUST = Color3.fromRGB(200, 175, 130)
	local PRINT = Color3.fromRGB(95, 75, 55)
	local IRON = Color3.fromRGB(150, 150, 160)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cB = item.colors[2] or BLANKET
		local c = G.fxColor(item.fx, DUST)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S0 = U + side * 3
		local L = 3.6
		local seat = S.part({ size = Vector3.new(2, 0.6, 2.8), color = cL, mat = "Fabric", life = L })
		local horn = S.part({ size = Vector3.new(0.5, 0.9, 0.5), color = cL, mat = "Fabric", life = L })
		local cantle = S.part({ size = Vector3.new(1.8, 0.9, 0.4), color = cL, mat = "Fabric", life = L })
		local blanket = S.part({ size = Vector3.new(2.6, 0.15, 3.2), color = cB, mat = "Fabric", life = L })
		local stirL = S.part({ size = Vector3.new(0.15, 1.6, 0.5), color = IRON, mat = "Metal", life = L })
		local stirR = S.part({ size = Vector3.new(0.15, 1.6, 0.5), color = IRON, mat = "Metal", life = L })
		-- pos = punto a terra sotto il cavallo, rear = impennata, hop = sobbalzo, face = dove guarda
		local st = { pos = S0, rear = 0, hop = 0, face = d, gallop = 0 }
		S.loop(function(dt, t)
			if not seat.Parent then
				return false
			end
			local bounce = math.abs(math.sin(t * 13)) * 0.7 * st.gallop
			local F = S.face(st.pos + UP * (4.2 + bounce + st.hop), st.face) * CFrame.Angles(st.rear, 0, 0)
			blanket.CFrame = F * CFrame.new(0, -0.35, 0)
			seat.CFrame = F
			horn.CFrame = F * CFrame.new(0, 0.6, -1.2)
			cantle.CFrame = F * CFrame.new(0, 0.5, 1.3)
			local sw = math.sin(t * 13) * 0.5 * (0.3 + st.gallop)
			stirL.CFrame = F * CFrame.new(-1.15, -0.2, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -0.8, 0)
			stirR.CFrame = F * CFrame.new(1.15, -0.2, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -0.8, 0)
			return u.alive
		end, L)
		S.say(seat, "HIIIH!", cB, 0.6)
		S.fx("poof", { c = DUST, pos = S0 + UP, r = 2 })
		local stop = P - d * 3.5
		local seen = {}
		S.seq({
			{ 0.45, function()
				st.gallop = 1
				local from = st.pos
				local last = from
				local n = 0
				S.anim(1.1, function(a)
					st.pos = from:Lerp(stop, a)
					if u.alive then
						S.sweep(u, last + UP * 2, st.pos + UP * 2, 2, 3 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					end
					last = st.pos
					local want = math.floor(a * 8)
					while n < want do
						n = n + 1
						local off = side * (((n % 2) == 0) and 0.7 or -0.7)
						S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 0.8), cf = CFrame.new(from:Lerp(stop, n / 8) + off + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = PRINT, life = 1.6 })
					end
				end)
				S.show("label", from + UP * 6, { tx = "CLOP CLOP CLOP", c = cL, size = 0.9 })
			end },
			{ 1.0, function()
				S.warn(P, 4, 0.9, c)
			end },
			{ 1.55, function()
				st.gallop = 0.3
				S.anim(0.3, function(a)
					st.rear = 0.9 * S.ease.out(a)
					st.hop = 1.5 * a
				end)
				S.say(seat, "HIIIIIH!", cB, 0.5)
			end },
			{ 1.9, function()
				st.rear = -0.15
				st.hop = 0
				if not (S.alive(rec_dummy or bag) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PATAPUM!", c = cL, size = 1.3 })
				S.show("smoke", P + UP, { c = DUST, n = 6 })
				S.fx("thud", { pos = P, r = 4 })
				for j = -1, 1, 2 do
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.6, 1.4), cf = CFrame.new(P - d * 1.5 + side * j * 0.8 + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = PRINT, life = 1.5 })
				end
				S.hit(u, P, 4, 10 * k, { knock = 30, up = 22, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				st.rear = 0
				st.gallop = 0.6
				st.face = d * -1
				local from = st.pos
				local to = S.ground(G.pos(u)) + side * 3
				S.anim(0.8, function(a)
					st.pos = from:Lerp(to, a)
				end)
			end },
			{ 2.7, function()
				S.say(seat, "BRAVO, CAVALLO!", cL, 0.7)
			end },
			{ 3.2, function()
				S.fade(seat, 0.3)
				S.fade(horn, 0.3)
				S.fade(cantle, 0.3)
				S.fade(blanket, 0.3)
				S.fade(stirL, 0.3)
				S.fade(stirR, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "sella")
		end,
	}
end
