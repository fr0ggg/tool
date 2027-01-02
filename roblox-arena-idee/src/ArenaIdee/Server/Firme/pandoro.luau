-- PANDORO (stella H, colpo dal cielo): sopra il nemico scende un sacchetto di carta gigante con dentro un
-- pandoro (cerchio d'avviso). Il sacchetto gli cade addosso, lo chiude dentro ("DENTRO!") e poi si scuote
-- come si fa per spargere lo zucchero: "SCUOTI! SCUOTI!", due scossoni che lo sballottano.
-- Finale: il sacchetto scoppia in una nuvola di zucchero a velo, chi c'e' vicino diventa lento: "IMBIANCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(235, 225, 200)
	local SUGAR = Color3.fromRGB(250, 250, 255)
	local GOLD = Color3.fromRGB(245, 205, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local c = G.fxColor(item.fx, SUGAR)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local W, Hb = 6 * s, 8 * s
			S.say(u.model, "UN PO' DI ZUCCHERO?", item.colors[1] or GOLD, 0.8)
			local T, bag, cake, ribbon
			local st = { y = 18, shake = 0 }
			local function put(t)
				if bag and bag.Parent and T then
					local off = Vector3.new(math.sin(t * 40) * st.shake, 0, math.cos(t * 33) * st.shake)
					local cf = S.face(T + UP * (Hb / 2 + st.y) + off, fwd) * CFrame.Angles(0, 0, math.sin(t * 25) * st.shake * 0.12)
					bag.CFrame = cf
					ribbon.CFrame = cf * CFrame.new(0, Hb / 2 - 0.6, 0)
					if cake.Parent then
						S.place(cake, cf * CFrame.new(0, -Hb / 2 + 0.2, 0))
					end
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					S.warn(T, 4.5, 0.8, c)
					bag = S.part({ size = Vector3.new(W, Hb, W), color = PAPER, mat = "Fabric", transp = 0.35, life = 3.2 })
					ribbon = S.part({ size = Vector3.new(W + 0.2, 0.5, W + 0.2), color = item.colors[2] or Color3.fromRGB(220, 60, 70), life = 3.2 })
					cake = S.model(item, { height = 4 * s })
					S.remove(cake, 3.2)
					S.loop(function(dt, t)
						if not (bag.Parent and S.alive(rec)) then
							return false
						end
						put(t)
						return true
					end, 3.1)
					S.anim(0.8, function(a)
						st.y = 18 * (1 - a * a)
					end)
				end },
				{ 1.0, function()
					if not (T and S.alive(rec)) then
						return
					end
					S.fx("thud", { pos = T, r = 4 })
					S.show("label", T + UP * (Hb + 2), { tx = "DENTRO!", c = GOLD, size = 1 })
					S.hit(u, T, 4.5, 6 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
					S.warn(T, 4.5, 1.1, c)
					S.say(T + UP * (Hb + 4), "SCUOTI! SCUOTI!", Color3.new(1, 1, 1), 1.2)
					st.shake = 0.9
				end },
				{ 1.5, function()
					if T and S.alive(rec) then
						S.hit(u, T, 4.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.show("shake", T, { r = 6 })
					end
				end },
				{ 2.0, function()
					if T and S.alive(rec) then
						S.hit(u, T, 4.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(T, 8, 0.6, c)
						st.shake = 1.6
					end
				end },
				{ 2.6, function()
					if not (T and S.alive(rec)) then
						return
					end
					st.shake = 0
					if bag then
						S.remove(bag)
						S.remove(ribbon)
					end
					if cake and cake.Parent then
						S.fly(cake, S.cf(cake).Position, T + UP * 7, 0.5, 0, function()
							S.fade(cake, 0.4)
						end)
					end
					S.fx("cloud", { c = c, pos = T + UP * 2, r = 8, time = 1.5 })
					S.show("smoke", T, { c = c, r = 8 })
					S.show("label", T + UP * 8, { tx = "IMBIANCATO!", c = c, size = 1.3 })
					local _, list = S.hit(u, T, 8, 5 * k, { knock = 25, slow = 3, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "slow", 3, 1, u)
					end
				end },
			})
		end,
	}
end
