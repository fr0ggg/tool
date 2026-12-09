-- SECCHIO CON STRIZZATORE (stella N, trap): la trappola che strizza chi ci mette il piede resta. In piu'
-- un secondo secchio arriva cigolando sulle sue rotelline fino al nemico: "CIGOLA CIGOLA". Il mocio ci si
-- tuffa ("PLUF!") e gli piomba in testa come una parrucca bagnata (cerchio azzurro): "PARRUCCA NUOVA!".
-- Poi torna nello strizzatore, la leva scende, "STRIZZ!", e il getto d'acqua lo spara via lungo la corsia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 180, 255)
	local STRAND = Color3.fromRGB(235, 235, 220)
	local STICK = Color3.fromRGB(70, 130, 220)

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
			local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = STRAND, mat = "Fabric", life = L })
			local wheels = {}
			for i = 1, 4 do
				wheels[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(40, 40, 45), life = L })
			end
			local st = { pos = S.ground(G.pos(u) + dir * 3), d = dir, mop = nil, lev = 0, roll = 0 }
			S.loop(function(dt)
				if not bucket.Parent then
					return false
				end
				local base = S.face(st.pos, st.d)
				st.roll = st.roll + dt * 20
				bucket.CFrame = base * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
				water.CFrame = base * CFrame.new(0, 2.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
				press.CFrame = base * CFrame.new(0, 3.5, 0.8)
				lever.CFrame = base * CFrame.new(0, 4, 0.8) * CFrame.Angles(math.rad(25 - 55 * st.lev), 0, 0) * CFrame.new(0, 0, -1.1)
				for i = 1, 4 do
					local x = (i <= 2) and -1.2 or 1.2
					local z = (i % 2 == 0) and -1.2 or 1.2
					wheels[i].CFrame = base * CFrame.new(x, 0.3, z)
				end
				local mp = st.mop or (base * CFrame.new(0, 2.4, 0.8)).Position
				head.CFrame = CFrame.new(mp)
				stick.CFrame = CFrame.new(mp + UP * 2.8) * CFrame.Angles(0, 0, st.mop and 0 or 0.2)
				return S.alive(rec)
			end, L)
			local e, P
			S.say(bucket, "CIGOLA CIGOLA", cY, 0.7)
			-- arriva sulle rotelline e il mocio si tuffa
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
				end, function()
					S.show("label", st.pos + UP * 5, { tx = "PLUF!", c = WATER, size = 0.9 })
					S.fx("drop", { c = WATER, pos = st.pos + UP * 3 })
				end)
			end, "mocio arriva")
			-- il mocio vola in testa al nemico
			G.after(0.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				P = S.ground(e and e.alive and G.pos(e) or (st.pos + st.d * 5))
				S.warn(P, 2.8, 0.6, c)
				S.say(head, "SPLISH!", WATER, 0.5)
			end, "mocio avviso")
			G.after(1.35, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				local from = head.Position
				S.anim(0.2, function(a)
					st.mop = from:Lerp(P + UP * 4.5, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					S.show("label", P + UP * 7, { tx = "PARRUCCA NUOVA!", c = STRAND, size = 1 })
					S.fx("drop", { c = WATER, pos = P + UP * 4 })
					local _, list = S.hit(u, P, 2.8, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.status(list[j].u, "slow", 1.5)
					end
				end)
			end, "mocio parrucca")
			-- torna nello strizzatore: avviso a corsia, STRIZZ e getto
			local A, B
			G.after(2.0, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				st.mop = nil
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
				S.say(bucket, "PAVIMENTO LUCIDO!", cY, 0.6)
				for _, p in ipairs({ bucket, water, press, lever, stick, head }) do
					S.fade(p, 0.4)
				end
				for i = 1, 4 do
					S.fade(wheels[i], 0.4)
				end
			end, "mocio fine")
		end,
	}
end
