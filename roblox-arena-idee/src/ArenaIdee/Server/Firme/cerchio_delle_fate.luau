-- CERCHIO DELLE FATE (stella H, costruzione): il cerchio di funghi che cura resta. In piu' cinque funghetti
-- lilla saltano fuori in fila indiana ("HOP! HOP! HOP!") e vanno a saltelli fino al nemico, dove si mettono
-- in tondo attorno a lui (il cerchio d'avviso). Si gonfiano tutti insieme e "PUFF!": una nuvola di spore
-- lucenti lo fa girare come una trottola, confuso. Poi tornano saltellando al cerchio e ti curano un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 150, 255)
	local STEM = Color3.fromRGB(245, 240, 225)
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cap = item.colors[1] or LILAC
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 240, 160))
			local R = 4
			local home = S.ground(spot)
			local hid = CFrame.new(home - UP * 6)
			local shrooms = {}
			for i = 1, N do
				local a = i * 2 * math.pi / N
				shrooms[i] = {
					stem = S.part({ cf = hid, shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = STEM, life = 4.5 }),
					cap = S.part({ cf = hid, shape = "Cylinder", size = Vector3.new(0.5, 1.8, 1.8), color = cap, life = 4.5 }),
					top = S.part({ cf = hid, shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cap, neon = true, life = 4.5 }),
					from = home + Vector3.new(math.cos(a), 0, math.sin(a)) * 3,
					ang = a,
				}
			end
			local st = { P = nil, puff = 0 }
			local function put(m, p, squash)
				local s = 1 + squash
				if m.stem.Parent then
					m.stem.CFrame = CFrame.new(p + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
					m.cap.Size = Vector3.new(0.5, 1.8 * s, 1.8 * s)
					m.cap.CFrame = CFrame.new(p + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2)
					m.top.CFrame = CFrame.new(p + UP * 1.5)
				end
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) then
					return false
				end
				if t >= 0.2 and not st.P then
					local e = S.enemy(u, 50)
					st.P = S.ground(e and G.pos(e) or (home + dir * 14))
					S.say(home + UP * 3, "HOP! HOP! HOP!", cap, 0.9)
					S.warn(st.P, R + 0.5, 1.45, c)
				end
				for i = 1, N do
					local m = shrooms[i]
					local p, squash = m.from, 0
					if st.P then
						local ring = st.P + Vector3.new(math.cos(m.ang), 0, math.sin(m.ang)) * R
						local go = math.clamp((t - 0.25 - i * 0.1) / 0.9, 0, 1)
						local back = math.clamp((t - 2.2 - i * 0.08) / 0.9, 0, 1)
						local hop = math.abs(math.sin(go * math.pi * 3)) * 2.5 * (1 - back) + math.abs(math.sin(back * math.pi * 3)) * 2.5
						p = m.from:Lerp(ring, go):Lerp(m.from, back) + UP * hop
						if t > 1.25 and t < 1.65 then
							squash = (t - 1.25) * 1.5
						end
					end
					put(m, p, squash)
				end
				if st.P and t >= 1.65 and st.puff == 0 then
					st.puff = 1
					S.show("label", st.P + UP * 5, { tx = "PUFF!", c = cap, size = 1.2 })
					S.fx("cloud", { c = cap, pos = st.P, r = R + 1, time = 1 })
					S.show("sparkle", st.P + UP * 2, { c = c, n = 10 })
					local _, list = S.hit(u, st.P, R + 0.5, 8 * k, { knock = 8, up = 10, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 2, 1, u)
					end
				end
				if t >= 3.3 then
					if st.puff == 1 then
						G.heal(u, 5 * k, u)
						S.fx("heal", { amt = math.floor(5 * k), pos = G.pos(u) })
					end
					for i = 1, N do
						S.fade(shrooms[i].stem, 0.4)
						S.fade(shrooms[i].cap, 0.4)
						S.fade(shrooms[i].top, 0.4)
					end
					return false
				end
				return true
			end, 4)
		end,
	}
end
