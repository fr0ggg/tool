-- AUTOVELOX (stella I, strike): davanti e dietro al nemico spuntano da terra due portali grigi e arancioni
-- con le telecamere, e tra loro si accende la corsia di controllo (l'avviso). "MISURAZIONE...": un laser
-- rosso percorre la corsia da un portale all'altro e chi ci sta dentro rallenta; il tabellone segna una
-- velocita' folle ("187 KM/H!"). Poi CLICK! il flash bianco dei due portali inchioda tutti, storditi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(120, 125, 130)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local RED = Color3.fromRGB(255, 40, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[2] or ORANGE)
			local W = 3 * sz
			local HALF = 7 * sz
			local R = 4.5 * sz
			local P, d, side, gates, cams, screen
			local function gate(center)
				local cf = S.face(center, d)
				local list = {
					{ S.part({ size = Vector3.new(0.6, 6, 0.6), color = item.colors[1] or GREY, mat = "Metal", life = 3.4 }), CFrame.new(-W - 0.5, 3, 0) },
					{ S.part({ size = Vector3.new(0.6, 6, 0.6), color = item.colors[1] or GREY, mat = "Metal", life = 3.4 }), CFrame.new(W + 0.5, 3, 0) },
					{ S.part({ size = Vector3.new(2 * W + 1.6, 0.8, 0.8), color = c, life = 3.4 }), CFrame.new(0, 6.2, 0) },
					{ S.part({ size = Vector3.new(1.2, 0.9, 1.4), color = GREY, mat = "Metal", life = 3.4 }), CFrame.new(0, 5.4, 0) },
				}
				return { cf = cf, list = list }
			end
			local function put(g, y)
				for i = 1, #g.list do
					local p = g.list[i]
					if p[1].Parent then
						p[1].CFrame = g.cf * CFrame.new(0, y, 0) * p[2]
					end
				end
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					side = Vector3.new(-d.Z, 0, d.X)
					gates = { gate(P - d * HALF), gate(P + d * HALF) }
					for i = 1, 2 do
						local g = gates[i]
						g.cf = S.face(g.cf.Position, i == 1 and d or -d)
						put(g, -7)
					end
					S.anim(0.35, function(a)
						local y = -7 * (1 - S.ease.back(a))
						put(gates[1], y)
						put(gates[2], y)
					end)
					local lane = S.part({ size = Vector3.new(2 * W, 0.1, 2 * HALF), color = c, neon = true, transp = 0.55, life = 2.4,
						cf = S.face(P + UP * 0.08, d), shadow = false })
					S.fade(lane, 2.3)
					S.warn(P, W + 1, 1.0, c)
					S.say(P + UP * 8, "MISURAZIONE...", c, 0.9)
					cams = { gates[1].list[4][1], gates[2].list[4][1] }
				end },
				-- il laser percorre la corsia
				{ 0.8, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local beam = S.part({ size = Vector3.new(2 * W, 4, 0.2), color = RED, neon = true, transp = 0.3, life = 0.7 })
					local A = P - d * HALF + UP * 2
					local B = P + d * HALF + UP * 2
					local prev = A
					local seen = {}
					S.anim(0.5, function(a)
						local p = A:Lerp(B, a)
						if beam.Parent then
							beam.CFrame = S.face(p, d)
						end
						if u.alive then
							S.sweep(u, prev - side * W, prev + side * W, 0.8, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec }, seen)
							S.sweep(u, p - side * W, p + side * W, 0.8, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec }, seen)
						end
						prev = p
					end, function()
						S.remove(beam)
					end)
				end },
				-- il tabellone
				{ 1.35, function()
					if not (S.alive(rec) and P) then
						return
					end
					screen = S.part({ size = Vector3.new(3, 1.6, 0.3), color = Color3.fromRGB(20, 20, 20), life = 1.6,
						cf = gates[2].cf * CFrame.new(0, 8, 0) })
					S.say(screen, tostring(math.random(140, 240)) .. " KM/H!", RED, 1.2)
					S.warn(P, R, 0.65, Color3.new(1, 1, 1))
				end },
				-- CLICK!
				{ 2.0, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					for i = 1, #cams do
						if cams[i].Parent then
							S.flash(cams[i].Position, Color3.new(1, 1, 1), 5)
						end
					end
					S.show("label", P + UP * 7, { tx = "CLICK!", c = Color3.new(1, 1, 1), size = 1.4 })
					S.show("flash", P, { c = Color3.new(1, 1, 1), r = 14 })
					S.hit(u, P, R, 9 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
					S.say(P + UP * 5, "FOTO RIUSCITA!", c, 0.9)
				end },
				{ 2.8, function()
					if not gates then
						return
					end
					S.anim(0.4, function(a)
						put(gates[1], -7 * a * a)
						put(gates[2], -7 * a * a)
					end)
				end },
			})
		end,
	}
end
