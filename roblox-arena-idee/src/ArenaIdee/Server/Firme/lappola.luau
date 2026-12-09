-- LAPPOLA (stella N, throw): le palline che si attaccano ai calzini restano. In piu' arriva rotolando un
-- ROTOLO di lappole tutto uncini che si srotola sotto i piedi del nemico come un tappeto (cerchio):
-- "SCRATCH!", ci resta attaccato. Poi il tappeto si riarrotola con lui dentro come un involtino
-- ("ARROTOLATO!"), trema un po'... e "STRAPP!": si srotola di scatto come un velcro e lo sputa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(125, 90, 50)
	local OLIVE = Color3.fromRGB(120, 125, 55)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cB = item.colors[1] or BROWN
			local cO = item.colors[2] or OLIVE
			local c = G.fxColor(item.fx, cO)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P - d * 5
				local W = 4.2 * sz
				local L = 3.8
				local strip = S.part({ size = Vector3.new(W, 0.25, 0.2), color = cB, mat = "Fabric", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.2, 2.6, 2.6), color = cB, mat = "Fabric", life = L })
				local dots, rdots = {}, {}
				for i = 1, 8 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cO, mat = "Grass", life = L })
				end
				for i = 1, 4 do
					rdots[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cO, mat = "Grass", life = L })
				end
				local st = { x = 0, dia = 2.6, spin = 0, start = G.pos(u) + d * 2, arrive = 0, shake = 0 }
				S.loop(function(dt, t)
					if not roll.Parent then
						return false
					end
					local x = st.x
					local base = Q
					if st.arrive < 1 then
						base = S.ground(st.start):Lerp(Q, st.arrive)
					end
					local mid = base + d * (x / 2) + UP * 0.15
					strip.Size = Vector3.new(W, 0.25, math.max(0.2, x))
					strip.CFrame = CFrame.lookAt(mid, mid + d)
					local jig = side * math.sin(t * 50) * 0.25 * st.shake
					local rp = base + d * x + UP * (st.dia / 2) + jig
					roll.Size = Vector3.new(W + 0.2, st.dia, st.dia)
					roll.CFrame = CFrame.lookAt(rp, rp + d) * CFrame.Angles(st.spin, 0, 0)
					for i = 1, 8 do
						local f = i - 0.5
						dots[i].Transparency = (f < x) and 0 or 1
						dots[i].CFrame = CFrame.new(base + d * f + side * ((i % 2 == 0) and 1.2 or -1.2) + UP * 0.35)
					end
					for i = 1, 4 do
						local a = st.spin + i * math.pi / 2
						local off = (UP * math.cos(a) + d * math.sin(a)) * (st.dia / 2)
						rdots[i].CFrame = CFrame.new(rp + off + side * ((i - 2.5) * 0.9))
					end
					return S.alive(rec)
				end, L)
				S.say(G.pos(u) + UP * 6, "TAPPETO NUOVO!", cO, 0.7)
				S.anim(0.4, function(a)
					st.arrive = a
					st.spin = st.spin + 0.4
				end)
				S.seq({
					{ 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, W, 0.9, c)
						S.anim(0.5, function(a)
							st.x = 8 * a
							st.dia = 2.6 - 1.6 * a
							st.spin = st.spin + 0.5
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCRATCH!", c = cO, size = 1.1 })
						local _, list = S.hit(u, P, W, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.6, 1, u)
						end
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, W + 0.3, 1.3, c)
						S.anim(0.6, function(a)
							st.x = 8 - 3 * a
							st.dia = 1 + 3.4 * S.ease.out(a)
							st.spin = st.spin - 0.5
						end, function()
							st.shake = 1
							S.say(roll, "ARROTOLATO!", cB, 0.9)
							S.show("glyphs", P + UP * 5, { tx = "?!", c = cO, mode = "rise", n = 4 })
						end)
					end },
					{ 2.8, function()
						st.shake = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "STRAPP!", c = c, size = 1.4 })
						S.show("props", P + UP * 2, { c = cO, n = 8, mode = "ball" })
						S.hit(u, P, W + 0.3, 8 * k, { knock = 20, up = 34, fx = item.fx, bag = rec })
						S.anim(0.25, function(a)
							st.x = 5 + 7 * a
							st.dia = 4.4 - 3.6 * a
							st.spin = st.spin + 1
						end)
					end },
					{ 3.3, function()
						S.fade(strip, 0.4)
						S.fade(roll, 0.4)
						for i = 1, 8 do
							S.fade(dots[i], 0.4)
						end
						for i = 1, 4 do
							S.fade(rdots[i], 0.4)
						end
					end },
				})
			end, "lappola")
		end,
	}
end
