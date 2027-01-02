-- SILO (stella I, sradica): strappi il silo dal campo, "STRAP!", e lo scagli davanti al nemico, dove si
-- pianta dritto: "TUNF!". Poi il silo si piega verso di lui come un cannone, "CARICO PIENO!", la cupola
-- salta via ("POP!") e ne esce un getto di grano che spazza e rallenta (tre raffiche).
-- Svuotato, "VUOTO!", si raddrizza; la cupola torna indietro e ci bussa sopra: il silo vuoto rimbomba come
-- un tamburo gigante, "BOOOONG!", e l'onda del rimbombo fa volare chi gli sta intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRAIN = Color3.fromRGB(240, 205, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local silver = item.colors[1] or Color3.fromRGB(200, 205, 210)
			local red = item.colors[2] or Color3.fromRGB(190, 50, 45)
			local c = G.fxColor(item.fx, GRAIN)
			local H, Rr = 11 * sz, 2.6 * sz
			local fwd = dir or S.dir(u, rec.ps.aim)
			local body = S.part({ shape = "Cylinder", size = Vector3.new(H, Rr * 2, Rr * 2), color = silver, mat = "CorrodedMetal", life = 3.9 })
			local cap = S.part({ shape = "Ball", size = Vector3.new(Rr * 2, Rr * 2, Rr * 2), color = red, mat = "Metal", life = 3.9 })
			local d = fwd
			local st = { base = S.ground(G.pos(u) + fwd * 5) - UP * H, tilt = 0, capOn = true }
			local function put()
				if not body.Parent then
					return
				end
				local v = UP * math.cos(st.tilt) + d * math.sin(st.tilt)
				body.CFrame = S.face(st.base + v * (H / 2), d) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.Angles(0, 0, math.rad(90))
				if st.capOn and cap.Parent then
					cap.CFrame = CFrame.new(st.base + v * H)
				end
			end
			put()
			local A = st.base + UP * H
			S.fx("uproot", { pos = A, r = 5 })
			S.say(u.model, "STRAP!", silver, 0.6)
			S.anim(0.3, function(a)
				st.base = A - UP * (H * (1 - a)) + UP * (2 * a)
				put()
			end)
			local L
			local function ok()
				return S.alive(rec) and u.alive and L ~= nil
			end
			S.seq({
				{ 0.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					d = G.flatDir(G.pos(u), T)
					if d.Magnitude < 0.5 then
						d = fwd
					end
					L = T - d * 4
					S.warn(L, 5.5, 0.8, c)
					local from = st.base
					S.anim(0.8, function(a)
						st.base = from:Lerp(L, a) + UP * (12 * 4 * a * (1 - a))
						put()
					end)
				end },
				{ 1.15, function()
					if not ok() then
						return
					end
					S.show("label", L + UP * (H + 3), { tx = "TUNF!", c = silver, size = 1.2 })
					S.fx("quake", { pos = L, r = 6 })
					S.hit(u, L, 5.5, 7 * k, { knock = 25, fx = item.fx, bag = rec })
				end },
				{ 1.3, function()
					if not ok() then
						return
					end
					S.say(cap, "CARICO PIENO!", c, 0.7)
					S.warn(L + d * 8, 5, 0.75, c)
					S.anim(0.4, function(a)
						st.tilt = math.rad(60) * S.ease.out(a)
						put()
					end)
				end },
				{ 2.05, function()
					if not ok() then
						return
					end
					st.capOn = false
					local v = UP * math.cos(st.tilt) + d * math.sin(st.tilt)
					S.fly(cap, L + v * H, S.ground(L + d * 12) + UP * Rr, 0.6, 6, nil, 2)
					S.show("label", L + v * H + UP * 2, { tx = "POP!", c = red, size = 1 })
				end },
			})
			-- tre raffiche di grano a cono
			for i = 1, 3 do
				G.after(2.05 + (i - 1) * 0.3, function()
					if not ok() then
						return
					end
					local mouth = L + (UP * 0.5 + d * 0.87) * H
					S.show("props", mouth, { c = GRAIN, n = 8, mode = "rain" })
					S.fx("cone", { c = GRAIN, dir = d, from = S.ground(mouth) + UP * 2, range = 14 })
					S.cone(u, L, d, 15, 55, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec })
				end, "silo grano")
			end
			-- finale: il silo vuoto rimbomba come un tamburo
			S.seq({
				{ 2.45, function()
					if ok() then
						S.say(body, "VUOTO!", silver, 0.6)
						S.warn(L, 8, 0.75, c)
						S.anim(0.3, function(a)
							st.tilt = math.rad(60) * (1 - S.ease.inOut(a))
							put()
						end)
					end
				end },
				{ 2.75, function()
					if not ok() or not cap.Parent then
						return
					end
					-- la cupola torna indietro e bussa sul silo
					S.fly(cap, cap.Position, L + UP * (H * 0.6) + d * Rr * 1.2, 0.45, 5, nil, 2)
				end },
				{ 3.2, function()
					if not ok() then
						return
					end
					S.show("label", L + UP * (H + 3), { tx = "BOOOONG!", c = silver, size = 1.4 })
					S.show("ring", L + UP, { c = c, r = 8, n = 3 })
					S.show("glyphs", L + UP * (H * 0.6), { tx = "ong... ong...", c = silver, n = 2, mode = "rise", dur = 0.8 })
					S.shake(L, 0.8)
					S.fx("nova", { c = c, pos = L + UP, r = 8 })
					S.hit(u, L, 8, 7 * k, { knock = 30, up = 8, stun = 0.5, fx = item.fx, bag = rec })
					local b0 = st.base
					S.anim(0.5, function(a)
						st.base = b0 + d * math.sin(a * 40) * 0.3 * (1 - a)
						put()
					end)
				end },
				{ 3.55, function()
					S.fade(body, 0.3)
					S.fade(cap, 0.3)
				end },
			})
		end,
	}
end
