-- SECCHIO CON STRIZZATORE (stella N, trap): la trappola che strizza chi ci mette il piede resta. In piu'
-- un secondo secchio arriva cigolando sulle sue rotelline fino al nemico: "CIGOLA CIGOLA". Il mocio salta
-- fuori, si mette in punta accanto al nemico ("UN, DUE, TRE...") e fa la PIROETTA: le frange si aprono come
-- un tutu e spruzzano un anello di goccioline. Poi torna nello strizzatore, "STRIZZ!", e il getto lo spara via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 180, 255)
	local STRAND = Color3.fromRGB(235, 235, 220)
	local STICK = Color3.fromRGB(70, 130, 220)
	local NS = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or Color3.fromRGB(250, 210, 40)
			local c = G.fxColor(item.fx, WATER)
			local L = 4.2
			local bucket = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 3, 3), color = cY, life = L })
			local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = WATER, transp = 0.3, life = L })
			local press = S.part({ size = Vector3.new(1.6, 0.8, 1.4), color = item.colors[2] or Color3.fromRGB(120, 120, 130), life = L })
			local lever = S.part({ size = Vector3.new(0.25, 0.25, 2.4), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = L })
			local stick = S.part({ size = Vector3.new(0.3, 5, 0.3), color = STICK, life = L })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.9, 1.4), color = STRAND, mat = "Fabric", life = L })
			local wheels, fr = {}, {}
			for i = 1, 4 do
				wheels[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(40, 40, 45), life = L })
			end
			for i = 1, NS do
				fr[i] = S.part({ size = Vector3.new(0.35, 0.15, 1.6), color = STRAND, mat = "Fabric", life = L })
			end
			-- mop = posto del mocio fuori dal secchio, spin = giro della piroetta, fan = frange aperte (0..1)
			local st = { pos = S.ground(G.pos(u) + dir * 3), d = dir, mop = nil, lev = 0, spin = 0, spd = 0, fan = 0 }
			S.loop(function(dt)
				if not bucket.Parent then
					return false
				end
				local base = S.face(st.pos, st.d)
				bucket.CFrame = base * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
				water.CFrame = base * CFrame.new(0, 2.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				press.CFrame = base * CFrame.new(0, 3.5, 0.8)
				lever.CFrame = base * CFrame.new(0, 4, 0.8) * CFrame.Angles(math.rad(25 - 55 * st.lev), 0, 0) * CFrame.new(0, 0, -1.1)
				for i = 1, 4 do
					wheels[i].CFrame = base * CFrame.new((i <= 2) and -1.2 or 1.2, 0.3, (i % 2 == 0) and -1.2 or 1.2)
				end
				st.spin = st.spin + st.spd * dt
				local mp = st.mop or (base * CFrame.new(0, 2.4, 0.8)).Position
				head.CFrame = CFrame.new(mp) * CFrame.Angles(0, st.spin, 0)
				stick.CFrame = CFrame.new(mp + UP * 2.6) * CFrame.Angles(0, st.spin, st.mop and 0 or 0.2)
				local len = 1.6 + 1.6 * st.fan
				for i = 1, NS do
					local tilt = -1.35 * (1 - st.fan) - 0.15
					fr[i].Size = Vector3.new(0.35, 0.15, len)
					fr[i].CFrame = CFrame.new(mp) * CFrame.Angles(0, st.spin + i * math.pi * 2 / NS, 0) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, 0, -len / 2)
				end
				return S.alive(rec)
			end, L)
			local e, P
			S.say(bucket, "CIGOLA CIGOLA", cY, 0.7)
			-- arriva sulle rotelline vicino al nemico
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 55)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(st.pos, E)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				local from, to = st.pos, E - st.d * 5
				S.anim(0.5, function(a)
					st.pos = from:Lerp(to, S.ease.out(a))
				end)
			end, "mocio arriva")
			-- il mocio salta fuori e si mette in punta accanto al nemico
			G.after(0.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				P = S.ground(e and e.alive and G.pos(e) or (st.pos + st.d * 5))
				S.warn(P, 4.5, 0.65, c)
				S.say(head, "UN, DUE, TRE...", STRAND, 0.6)
				local from = head.Position
				S.anim(0.3, function(a)
					st.mop = from:Lerp(P + UP * 1.4, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					S.anim(0.3, function(a)
						st.spd = 30 * a
						st.fan = a
					end)
				end)
			end, "mocio in punta")
			G.after(1.4, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PIROETTA!", c = STRAND, size = 1.2 })
				S.show("ring", P + UP * 0.5, { c = WATER, r = 4.5, n = 2 })
				S.show("props", P + UP * 1.5, { mode = "ball", c = WATER, c2 = STRAND, n = 12, r = 5, size = 0.35 })
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 14, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "slow", 1.5)
				end
				S.anim(0.45, function(a)
					st.spd = 30 * (1 - a)
					st.fan = 1 - a
				end)
			end, "mocio piroetta")
			-- torna nello strizzatore: avviso a corsia, STRIZZ e getto
			local A, B
			G.after(2.0, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				st.mop = nil
				st.spd = 0
				A = st.pos + UP * 2
				local T = S.ground(e and e.alive and G.pos(e) or P)
				local d = G.flatDir(st.pos, T)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				B = A + st.d * 12
				local mid = S.ground((A + B) / 2)
				S.part({ size = Vector3.new(3, 0.1, 12), color = c, neon = true, transp = 0.55, life = 0.6, cf = CFrame.lookAt(mid + UP * 0.1, mid + UP * 0.1 + st.d) })
				S.warn(T, 3, 0.6, c)
			end, "mocio corsia")
			G.after(2.6, function()
				if not (S.alive(rec) and u.alive and A) then
					return
				end
				S.anim(0.15, function(a)
					st.lev = a
				end, function()
					S.anim(0.3, function(a)
						st.lev = 1 - a
					end)
				end)
				S.show("label", st.pos + UP * 6, { tx = "STRIZZ!", c = cY, size = 1.2 })
				S.fx("line", { c = c, from = A, to = B, w = 1.2 })
				S.fx("cone", { c = c, dir = st.d, from = A, range = 12 })
				S.line(u, A, B, 1.8, 8 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
			end, "mocio strizz")
			G.after(3.5, function()
				if not bucket.Parent then
					return
				end
				S.say(bucket, "INCHINO!", cY, 0.6)
				for _, p in ipairs({ bucket, water, press, lever, stick, head }) do
					S.fade(p, 0.4)
				end
				for i = 1, 4 do
					S.fade(wheels[i], 0.4)
				end
				for i = 1, NS do
					S.fade(fr[i], 0.4)
				end
			end, "mocio fine")
		end,
	}
end
