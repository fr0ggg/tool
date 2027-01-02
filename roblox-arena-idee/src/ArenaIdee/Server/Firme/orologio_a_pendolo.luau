-- OROLOGIO A PENDOLO (stella J, melee): il pendolo che gira come una mazza resta. Al primo colpo e poi ogni
-- tre, accanto al nemico spunta da terra la cassa alta dell'orologio del nonno, lo sportello di vetro si
-- apre e il pendolo esce fuori e oscilla di lato: "TIC... TAC..." Ogni oscillazione e' piu' larga della
-- prima, finche' il disco d'ottone spazza proprio dove sta il nemico (cerchio d'avviso) e al "DONG!" lo
-- scaraventa via. Poi il pendolo rientra e la cassa sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(95, 55, 30)
	local BRASS = Color3.fromRGB(225, 180, 70)

	local function pendolo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local wood = item.colors[1] or WOOD
		local brass = item.colors[2] or BRASS
		local c = G.fxColor(item.fx, brass)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 5
		local L = 3.8
		local body = S.part({ size = Vector3.new(3, 8.4, 1.6), color = wood, mat = "Wood", life = L })
		local hood = S.part({ size = Vector3.new(3.6, 1.4, 2), color = wood, mat = "Wood", life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.4, 2.4), color = Color3.fromRGB(245, 235, 210), life = L })
		local hand = S.part({ size = Vector3.new(0.15, 1, 0.1), color = Color3.fromRGB(30, 30, 30), life = L })
		local door = S.part({ size = Vector3.new(2.2, 4.2, 0.12), color = Color3.fromRGB(190, 220, 235), mat = "Glass", transp = 0.4, life = L })
		local rod = S.part({ size = Vector3.new(0.25, 1, 0.25), color = brass, mat = "Metal", life = L })
		local bob = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = brass, mat = "Metal", life = L })
		local st = { h = -9, door = 0, len = 3, th = 0, prev = nil }
		local seen1, seen2 = {}, {}
		S.anim(0.4, function(a)
			st.h = -9 + 9 * S.ease.back(a)
		end)
		S.fx("uproot", { pos = Q, r = 3 })
		S.say(u.model, "CHE ORE SONO?", brass, 0.9)
		S.loop(function(dt, t)
			if not (rod.Parent and u.alive) then
				return false
			end
			local base = S.face(Q + UP * st.h, -d)
			body.CFrame = base * CFrame.new(0, 4.2, 0)
			hood.CFrame = base * CFrame.new(0, 9, 0)
			face.CFrame = base * CFrame.new(0, 7.4, -0.85) * CFrame.Angles(0, math.pi / 2, 0)
			hand.CFrame = base * CFrame.new(0, 7.4, -1) * CFrame.Angles(0, 0, t * 9) * CFrame.new(0, 0.45, 0)
			door.CFrame = base * CFrame.new(-1.1, 3.4, -0.86) * CFrame.Angles(0, -st.door, 0) * CFrame.new(1.1, 0, 0)
			-- il pendolo: oscilla nel piano di lato, davanti alla cassa; ampiezza che cresce
			local amp = 25 + math.clamp((t - 1) / 0.4, 0, 1) * 25 + math.clamp((t - 2) / 0.3, 0, 1) * 35
			if t > 0.6 and t < 3.2 then
				st.th = math.rad(amp) * math.sin((t - 0.6) * math.pi * 2)
			else
				st.th = st.th * 0.85
			end
			local H = Q + UP * (st.h + 8.6) - d * 1.2
			local tip = H + (-side * math.sin(st.th) - UP * math.cos(st.th)) * st.len
			rod.Size = Vector3.new(0.25, st.len, 0.25)
			rod.CFrame = CFrame.lookAt((H + tip) / 2, tip, d) * CFrame.Angles(math.pi / 2, 0, 0)
			bob.CFrame = CFrame.lookAt(tip, tip + d) * CFrame.Angles(0, math.pi / 2, 0)
			if st.prev and t > 1.2 then
				if t < 2.4 then
					S.sweep(u, st.prev, tip, 1.8, 6 * k, { knock = 12, fx = item.fx, bag = w }, seen1)
				else
					S.sweep(u, st.prev, tip, 2, 10 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = w }, seen2)
				end
			end
			st.prev = tip
			return t < L - 0.1
		end, L)
		S.seq({
			{ 0.45, function()
				S.anim(0.3, function(a)
					st.door = S.ease.back(a) * 1.9
					st.len = 3 + 5 * S.ease.out(a)
				end)
			end },
			{ 0.85, function() S.show("label", Q + UP * 11, { tx = "TIC...", c = brass, size = 0.8 }) end },
			{ 1.0, function()
				S.warn(P, 2.8, 0.85, c)
			end },
			{ 1.35, function() S.show("label", Q + UP * 11, { tx = "TAC...", c = brass, size = 0.9 }) end },
			{ 1.85, function() S.show("label", P + UP * 6, { tx = "TIC!", c = c, size = 1 }) end },
			{ 2.1, function()
				S.warn(P, 3.2, 0.7, c)
				S.say(Q + UP * 11, "SCOCCA L'ORA!", c, 0.8)
			end },
			{ 2.85, function()
				S.show("label", P + UP * 7, { tx = "DONG!", c = c, size = 1.4 })
				S.shake(P, 0.6)
				S.show("ring", Q + UP * 7.4, { c = brass, r = 4, dur = 0.5 })
			end },
			{ 3.2, function()
				S.anim(0.5, function(a)
					st.len = 8 - 5 * a
					st.door = 1.9 * (1 - a)
					st.h = -9 * a * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.pendT or -10) < 3.8 then
				return
			end
			w.pendT = G.now()
			pendolo(ps, item, w)
		end,
	}
end
