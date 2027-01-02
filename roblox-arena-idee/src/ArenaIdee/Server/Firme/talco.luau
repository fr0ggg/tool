-- TALCO (stella N, aura): la nuvola bianca profumata che fa tossire e ti fa sgusciare via resta. In piu' il
-- barattolo di talco si sdraia per terra e spolvera una PISTA bianca fino al nemico: "PISTA PRONTA!". Poi
-- gira su se stesso come una trottola e SCIVOLA lungo la pista come una stele da curling, "WHEEE!",
-- travolge chi ci sta sopra e si svuota addosso al nemico: "PUFFF!", resta tutto bianco come un fantasma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SKY = Color3.fromRGB(165, 210, 245)

	local function curling(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cB)
		local e = S.enemy(u, 50)
		local me = G.pos(u)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(me + d * 3)
		local len = math.max(4, (P - A).Magnitude + 2)
		local L = 3
		-- il barattolo sdraiato (asse del cilindro in orizzontale) e il tappo celeste
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.7, 1.7), color = cW, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.8, 1.8), color = cB, life = L })
		local strip = S.part({ size = Vector3.new(2.6, 0.12, 0.2), color = cW, transp = 0.15, life = L })
		local st = { pos = A + UP * 0.9, spin = 0, rate = 0, lane = 0 }
		S.loop(function(dt)
			if not body.Parent then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			body.CFrame = cf
			cap.CFrame = cf * CFrame.new(1.55, 0, 0)
			local l = math.max(0.2, len * st.lane)
			strip.Size = Vector3.new(2.6, 0.12, l)
			strip.CFrame = S.face(A + d * (l / 2) + UP * 0.08, d)
			return true
		end, L)
		S.say(body, "PISTA PRONTA!", cB, 0.8)
		S.anim(0.4, function(a)
			st.lane = S.ease.out(a)
		end)
		for i = 1, 3 do
			G.after(0.12 * i, function()
				S.show("smoke", A:Lerp(P, i / 3) + UP, { c = cW, n = 2 })
			end, "talco spolvero")
		end
		local seen = {}
		S.seq({
			{ 0.4, function()
				S.warn(A:Lerp(P, 0.5), 2.4, 0.7, c)
				S.warn(P, 2.6, 0.7, c)
				st.rate = 28
				S.say(body, "WHEEE!", cB, 0.7)
			end },
			{ 1.0, function()
				S.warn(P, 5, 0.6, c)
			end },
			{ 1.1, function()
				local last = st.pos
				S.anim(0.45, function(a)
					local p = (A + UP * 0.9):Lerp(P + UP * 0.9, S.ease.inOut(a))
					st.pos = p
					if u.alive then
						S.sweep(u, last, p, 2.2, 5 * k, { knock = 10, fx = item.fx, bag = bag }, seen)
					end
					last = p
				end)
			end },
			{ 1.6, function()
				st.rate = 0
				S.show("label", P + UP * 5, { tx = "PUFFF!", c = cW, size = 1.3 })
				S.show("smoke", P + UP * 2, { c = cW, n = 12 })
				S.show("flash", P, { c = cW, r = 6 })
				S.fx("poof", { c = cW, pos = P + UP * 2, r = 5 })
				if u.alive then
					local n = S.hit(u, P, 5, 8 * k, { knock = 6, up = 6, slow = 2, fx = item.fx, bag = bag })
					if n > 0 then
						S.say(P + UP * 7, "SEMBRI UN FANTASMA!", cB, 0.9)
					end
				end
				S.fade(body, 0.6)
				S.fade(cap, 0.6)
				S.fade(strip, 1)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				curling(ps, item)
			end, "talco curling")
		end,
	}
end
