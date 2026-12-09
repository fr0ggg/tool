-- ZERBINO (stella J, trap): gli zerbini che incollano le scarpe restano. In piu' uno zerbino gigante
-- con scritto "BENVENUTO" scivola sotto i piedi del nemico e comincia a strofinare avanti e indietro:
-- "PULISCITI I PIEDI!" (lui resta appiccicato e rallentato). Poi il bordo lontano si arriccia e lo
-- zerbino si arrotola come un tappeto passandogli sopra, "ARROTOLATO!", e alla fine si srotola di scatto
-- dall'altra parte, che dice "ARRIVEDERCI!", sparandolo via.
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
			local roll = S.part({ shape = "Cylinder", size = Vector3.new(W, 0.3, 0.3), color = cE, mat = "Fabric", transp = 1, life = L })
			-- z = punto dove arriva il rotolo (da -LEN/2 lontano a +LEN/2 vicino), rr = raggio del rotolo
			local st = { pos = nil, d = dir, z = -LEN / 2, rr = 0.15, wob = 0 }
			S.loop(function()
				if not flat.Parent then
					return false
				end
				if not st.pos then
					return true
				end
				local cf = S.face(st.pos + UP * 0.15, st.d) * CFrame.new(st.wob, 0, 0)
				local len = math.max(0.2, LEN / 2 - st.z)
				flat.Size = Vector3.new(W, 0.25, len)
				flat.CFrame = cf * CFrame.new(0, 0, (st.z + LEN / 2) / 2)
				rim.Size = Vector3.new(W + 0.4, 0.2, len + 0.4)
				rim.CFrame = cf * CFrame.new(0, -0.05, (st.z + LEN / 2) / 2)
				roll.Size = Vector3.new(W + 0.2, st.rr * 2, st.rr * 2)
				roll.CFrame = cf * CFrame.new(0, st.rr, st.z)
				return true
			end, L)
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
					S.warn(P, 3.2, 0.9, c)
				end },
				-- il rotolo passa sopra il nemico
				{ 1.4, function()
					if not (P and S.alive(rec)) then
						return
					end
					roll.Transparency = 0
					S.anim(0.6, function(a)
						st.z = -LEN / 2 + LEN * a
						st.rr = 0.15 + 1.1 * a
					end)
				end },
				{ 1.9, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "ARROTOLATO!", c = cM, size = 1.2 })
					S.hit(u, P, 3.2, 7 * k, { knock = 4, stun = 0.9, fx = item.fx, bag = rec })
					S.warn(P, 3.5, 0.6, cE)
				end },
				-- si srotola di scatto e lo spara via
				{ 2.5, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.z = LEN / 2 - LEN * a
						st.rr = 1.25 - 1.1 * a
					end)
					S.show("label", P + UP * 6, { tx = "ARRIVEDERCI!", c = cE, size = 1.2 })
					S.fx("poof", { c = cM, pos = P, r = 3 })
					S.hit(u, P, 3.5, 4 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
				end },
				{ 3.0, function()
					S.fade(flat, 0.4)
					S.fade(rim, 0.4)
					S.fade(roll, 0.4)
				end },
			})
		end,
	}
end
