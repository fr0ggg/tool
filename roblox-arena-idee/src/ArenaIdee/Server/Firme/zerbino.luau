-- ZERBINO (stella J, trap): gli zerbini che incollano le scarpe restano. In piu' uno zerbino gigante
-- con scritto "BENVENUTO" scivola sotto i piedi del nemico e strofina avanti e indietro: "PULISCITI I PIEDI!"
-- (lui resta appiccicato). Poi le lettere saltano via una a una: B, E, N... resta "VENUTO". Salta via anche
-- la U e resta... "VENTO!": la parola soffia davvero e una folata spazza via il nemico (la scia e' l'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COIR = Color3.fromRGB(165, 115, 60)
	local EDGE = Color3.fromRGB(70, 45, 25)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or COIR
			local cE = item.colors[2] or EDGE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
			local W, LEN, L = 4, 6, 3.6
			local flat = S.part({ size = Vector3.new(W, 0.25, LEN), color = cM, mat = "Fabric", life = L })
			local rim = S.part({ size = Vector3.new(W + 0.4, 0.2, LEN + 0.4), color = cE, mat = "Fabric", life = L })
			local st = { pos = nil, d = dir, wob = 0 }
			S.loop(function()
				if not flat.Parent then
					return false
				end
				if not st.pos then
					return true
				end
				local cf = S.face(st.pos + UP * 0.15, st.d) * CFrame.new(st.wob, 0, 0)
				flat.CFrame = cf
				rim.CFrame = cf * CFrame.new(0, -0.05, 0)
				return true
			end, L)
			local LET = { "B", "E", "N", "U" }
			local function jump(i)
				if not (st.pos and flat.Parent) then
					return
				end
				local side = Vector3.new(-st.d.Z, 0, st.d.X)
				local from = st.pos + UP * 0.6 + side * (1.6 - (i - 1) * 0.6)
				local to = S.ground(st.pos + side * (5 + i) - st.d * 2) + UP * 0.4
				local cube = S.part({ size = Vector3.new(0.9, 0.9, 0.3), color = cE, cf = CFrame.new(from), life = 1.2 })
				S.say(cube, LET[i], c, 0.7)
				S.fly(cube, from, to, 0.5, 4, function()
					S.fade(cube, 0.3)
				end)
			end
			local P
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					local A = S.ground(G.pos(u) + d * 3)
					S.anim(0.4, function(a)
						st.pos = A:Lerp(P, S.ease.out(a))
					end, function()
						S.show("label", P + UP * 4, { tx = "BENVENUTO", c = cM, size = 0.9 })
					end)
					S.warn(P, 3, 0.85, c)
				end },
				{ 0.6, function()
					if P then
						S.say(P + UP * 6, "PULISCITI I PIEDI!", cM, 0.8)
						S.anim(0.6, function(a)
							st.wob = math.sin(a * math.pi * 6) * 0.7
						end)
					end
				end },
				{ 1.0, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "SCRUB SCRUB!", c = cE, size = 0.8 })
					local _, list = S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 0.9, 1, u)
					end
				end },
				-- le lettere saltano via
				{ 1.3, function()
					jump(1)
				end },
				{ 1.42, function()
					jump(2)
				end },
				{ 1.54, function()
					jump(3)
				end },
				{ 1.7, function()
					if P then
						S.show("label", P + UP * 4, { tx = "VENUTO", c = cM, size = 0.9 })
					end
				end },
				{ 1.95, function()
					jump(4)
				end },
				{ 2.1, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 5, "...VENTO!", c, 0.8)
					S.warn(P, 3.8, 0.65, c)
					S.part({ size = Vector3.new(3.5, 0.06, 12), color = c, neon = true, transp = 0.6, life = 0.7, cf = S.face(P + st.d * 5 + UP * 0.1, st.d) })
				end },
				{ 2.75, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "FIUUUH!", c = c, size = 1.3 })
					S.fx("cone", { c = Color3.fromRGB(230, 245, 255), dir = st.d, from = P - st.d * 2 + UP * 2, range = 14 })
					S.show("smoke", P + st.d * 3, { c = Color3.fromRGB(235, 240, 245), n = 6 })
					S.hit(u, P, 3.8, 7 * k, { knock = 42, up = 10, fx = item.fx, bag = rec })
				end },
				{ 3.1, function()
					S.fade(flat, 0.4)
					S.fade(rim, 0.4)
				end },
			})
		end,
	}
end
