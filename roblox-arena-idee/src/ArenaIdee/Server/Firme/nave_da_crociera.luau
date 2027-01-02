-- NAVE DA CROCIERA (stella J, strike): accanto al nemico il prato diventa mare e una nave da crociera
-- affiora tutta bianca ("TUTTI A BORDO!"). Dal ponte piu' alto si srotola uno scivolo d'acqua che arriva
-- dritto su di lui, e giu' per lo scivolo arrivano le valigie dei turisti, una alla volta, ognuna col suo
-- cerchio: "VALIGIA!", e scoppiano in camicie a fiori. Gran finale: "TUTTI IN PISCINA!", la piscina del
-- ponte si svuota giu' per lo scivolo e lo travolge con un tuffo enorme. Poi la nave saluta e si immerge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 140, 220)
	local POOL = Color3.fromRGB(90, 220, 240)
	local WHITE = Color3.fromRGB(245, 245, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cShip = item.colors[1] or WHITE
			local cStripe = item.colors[2] or SEA
			local c = G.fxColor(item.fx, POOL)
			local st = {}
			local function pathAt(a)
				if a < 0.5 then
					return st.A:Lerp(st.M, a * 2)
				end
				return st.M:Lerp(st.B, (a - 0.5) * 2)
			end
			local function suitcase(n)
				S.seq({ { 0.95 + n * 0.3, function()
					if not (S.alive(rec) and u.alive and st.B) then
						return
					end
					S.warn(st.B, 3.2, 0.7, c)
					local cols = { Color3.fromRGB(200, 60, 60), Color3.fromRGB(60, 130, 200), Color3.fromRGB(240, 190, 50) }
					local ok, bag = pcall(S.prop, "container", "suitcase", { cols[n], cols[(n % 3) + 1] }, 1.4)
					S.anim(0.7, function(a)
						if ok and bag and bag.Parent then
							local p = pathAt(a * a) + UP * 0.9
							S.place(bag, CFrame.lookAt(p, p + st.d) * CFrame.Angles(0, a * 6, 0))
						end
					end, function()
						if ok and bag then
							S.remove(bag)
						end
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", st.B + UP * (4 + n * 0.5), { tx = "VALIGIA!", c = cols[n], size = 0.9 })
						S.show("confetti", st.B + UP * 2, { c = cols[n], c2 = Color3.fromRGB(255, 120, 200), n = 10 })
						S.hit(u, st.B, 3.2, 4 * k, { knock = 12, up = 6, fx = item.fx, bag = rec })
					end)
				end } })
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					st.d, st.B = d, P
					local C = S.ground(P + side * 13)
					st.sea = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = SEA, mat = "Glass", transp = 0.2, life = 4.5,
						cf = CFrame.new(C + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.anim(0.4, function(a)
						if st.sea.Parent then
							st.sea.Size = Vector3.new(0.3, 4 + 22 * a, 4 + 22 * a)
						end
					end)
					local ok, m = pcall(S.model, item, { height = 9 })
					if ok and m then
						st.m = m
						S.remove(m, 4.5)
						st.base = S.face(C, d)
						S.place(m, st.base - UP * 10)
						S.anim(0.6, function(a)
							if m.Parent then
								S.place(m, st.base - UP * 10 * (1 - S.ease.out(a)) + UP * math.sin(a * math.pi) * 0.8)
							end
						end)
						S.say(m, "TUTTI A BORDO!", cStripe, 1.2)
					end
					S.show("smoke", C + UP * 2, { c = WHITE, n = 6, r = 4 })
					-- lo scivolo dal ponte fino al nemico
					st.A = C - side * 3 + UP * 8.5
					st.M = (st.A + P) / 2 + d * 4 + UP * 1.5
					st.segs = {}
					for i = 1, 2 do
						st.segs[i] = S.part({ size = Vector3.new(2.4, 0.3, 0.2), color = (i == 1) and cStripe or POOL, life = 4.2 })
					end
				end },
				{ 0.7, function()
					if not (st.segs and st.segs[1].Parent) then
						return
					end
					S.anim(0.3, function(a)
						for i = 1, 2 do
							local a0 = (i == 1) and st.A or st.M
							local a1 = (i == 1) and st.M or st.B
							local b = a0:Lerp(a1, a)
							if st.segs[i].Parent then
								st.segs[i].Size = Vector3.new(2.4, 0.3, math.max(0.2, (b - a0).Magnitude))
								st.segs[i].CFrame = CFrame.lookAt((a0 + b) / 2, b)
							end
						end
					end)
				end },
			})
			for n = 1, 3 do
				suitcase(n)
			end
			S.seq({
				{ 2.35, function()
					if not (S.alive(rec) and u.alive and st.B) then
						return
					end
					S.say(st.A, "TUTTI IN PISCINA!", POOL, 1)
					S.warn(st.B, 5, 0.8, c)
					local blob = S.part({ shape = "Ball", size = Vector3.new(2.5, 2.5, 2.5), color = POOL, mat = "Glass", transp = 0.3, life = 1.2 })
					S.anim(0.8, function(a)
						if blob.Parent then
							local s = 2.5 + 3 * a
							blob.Size = Vector3.new(s, s * 0.7, s)
							blob.CFrame = CFrame.new(pathAt(a) + UP * 1.2)
						end
					end, function()
						S.remove(blob)
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", st.B + UP * 7, { tx = "SPLAAASH!", c = POOL, size = 1.5 })
						S.fx("geyser", { c = POOL, pos = st.B, r = 5 })
						S.shake(st.B, 0.8)
						S.hit(u, st.B, 5, 11 * k, { knock = 22, up = 20, slow = 1.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.6, function()
					if st.m and st.m.Parent then
						S.say(st.m, "BUON VIAGGIO!", cShip, 0.9)
						S.anim(0.8, function(a)
							if st.m.Parent then
								S.place(st.m, st.base - UP * 10 * a * a)
							end
						end)
					end
					for i = 1, #(st.segs or {}) do
						S.fade(st.segs[i], 0.5)
					end
					if st.sea then
						S.fade(st.sea, 0.9)
					end
				end },
			})
		end,
	}
end
