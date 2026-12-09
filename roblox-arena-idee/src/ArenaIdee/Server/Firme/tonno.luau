-- TONNO (stella H, lancio): il tonno intero parte in faccia come sempre. In piu' sopra il nemico compare
-- una scatoletta gigante: la linguetta si tira "CRIIIK!", il coperchio si arrotola, la scatola si capovolge
-- e "SBAM!" gli cade addosso: il nemico resta INSCATOLATO per un attimo. Poi la scatola trema e salta
-- via "STAPPATO!", sbalzandolo in aria, e rotola lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 210)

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
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 20) }, rec.ps)
			local k = S.mul(item)
			local band = item.colors[1] or Color3.fromRGB(30, 60, 140)
			local c = G.fxColor(item.fx, TIN)
			local R, H = 4.5, 3.4
			local st = { y = 14, flip = 0, lid = 0, P = nil }
			local can, ring, lid, tab
			local function put()
				if not (st.P and can and can.Parent) then
					return
				end
				local cf = CFrame.new(st.P + UP * (st.y + H / 2)) * CFrame.Angles(math.rad(180 * st.flip), 0, 0)
				can.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
				ring.CFrame = can.CFrame
				if lid.Parent then
					local hinge = cf * CFrame.new(0, H / 2 + 0.1, R)
					lid.CFrame = hinge * CFrame.Angles(math.rad(150 * st.lid), 0, 0) * CFrame.new(0, 0, -R) * CFrame.Angles(0, 0, math.rad(90))
					tab.CFrame = hinge * CFrame.Angles(math.rad(150 * st.lid), 0, 0) * CFrame.new(0, 0.25, -2 * R + 0.6)
				end
			end
			S.seq({
				-- la scatoletta sopra il nemico: mira bloccata
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					st.P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 18)
					can = S.part({ shape = "Cylinder", size = Vector3.new(H, 2 * R, 2 * R), color = TIN, mat = "Metal", life = 3.6 })
					ring = S.part({ shape = "Cylinder", size = Vector3.new(H * 0.6, 2 * R + 0.15, 2 * R + 0.15), color = band, life = 3.6 })
					lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2 * R - 0.2, 2 * R - 0.2), color = TIN, mat = "Metal", life = 3.6 })
					tab = S.part({ size = Vector3.new(1, 0.15, 1.2), color = TIN, mat = "Metal", life = 3.6 })
					put()
					S.fx("spawn", { c = TIN, pos = st.P + UP * st.y, r = 4 })
					S.warn(st.P, R, 1.3, c)
					S.say(st.P + UP * (st.y + H + 2), "CRIIIK!", TIN, 0.7)
					S.anim(0.5, function(a)
						st.lid = a
						put()
					end)
				end },
				-- si capovolge
				{ 0.85, function()
					if not (can and S.alive(rec)) then
						return
					end
					S.anim(0.35, function(a)
						st.flip = S.ease.inOut(a)
						put()
					end)
					S.show("props", st.P + UP * (st.y - 1), { mode = "cube", c = Color3.fromRGB(230, 170, 150), n = 6, size = 0.4 })
				end },
				-- SBAM!
				{ 1.3, function()
					if not (can and S.alive(rec)) then
						return
					end
					S.anim(0.2, function(a)
						st.y = 14 * (1 - a * a)
						put()
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.P + UP * (H + 3), { tx = "SBAM!", c = band, size = 1.2 })
						S.shake(st.P, 1)
						S.hit(u, st.P, R, 9 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = rec })
						S.say(st.P + UP * (H + 5), "INSCATOLATO!", TIN, 0.8)
					end)
				end },
				-- trema
				{ 2.0, function()
					if not (can and S.alive(rec)) then
						return
					end
					S.warn(st.P, R + 0.5, 0.65, band)
					local base = st.P
					S.anim(0.6, function(a)
						st.P = base + Vector3.new(math.sin(a * 50) * 0.2, 0, 0)
						put()
					end, function()
						st.P = base
					end)
				end },
				-- STAPPATO!
				{ 2.7, function()
					if not (can and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * (H + 4), { tx = "STAPPATO!", c = c, size = 1.1 })
					S.hit(u, st.P, R + 0.5, 5 * k, { knock = 25, up = 30, fx = item.fx, bag = rec })
					local P0 = st.P
					local away = P0 + dir * 10
					S.anim(0.6, function(a)
						st.P = P0:Lerp(away, a)
						st.y = math.sin(a * math.pi) * 6
						st.flip = 1 + a * 2
						put()
					end, function()
						S.fade(can, 0.3)
						S.fade(ring, 0.3)
						S.fade(lid, 0.3)
						S.fade(tab, 0.3)
					end)
				end },
			})
		end,
	}
end
