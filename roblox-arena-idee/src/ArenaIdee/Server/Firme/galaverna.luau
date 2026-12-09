-- GALAVERNA (stella I, trappola): le tre chiazze di brina si posano come sempre. In piu' accanto al
-- nemico spunta dalla nebbia un alberello spoglio: "CRIC... CRIC..." e i rami si coprono a vista di aghi
-- bianchi di galaverna, sempre piu' grossi, finche' si piegano sotto il peso (cerchio d'avviso). Poi
-- "SCROLLATA!": l'albero trema e tutta la brina gli piove addosso come aghi di ghiaccio, congelandolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(235, 248, 255)
	local BARK = Color3.fromRGB(85, 70, 60)
	local FOG = Color3.fromRGB(210, 220, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local st = { rise = -7, rime = 0.3, tilt = 0.5, shake = 0 }
			local trunk, branches, rimes = nil, {}, {}
			S.seq({
				-- l'alberello spunta accanto al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or S.front(u, 14, rec.ps.aim))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir or Vector3.new(0, 0, -1)
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					local T = S.ground(P + side * 3)
					st.C = S.ground(P + side * 1.5)
					S.show("smoke", T + UP * 2, { c = FOG, n = 8, r = 4 })
					trunk = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.9, 0.9), color = BARK, mat = "Wood", life = 3.4 })
					for i = 1, 4 do
						branches[i] = S.part({ size = Vector3.new(0.35, 0.35, 3.5), color = BARK, mat = "Wood", life = 3.4 })
						rimes[i] = S.part({ size = Vector3.new(0.4, 0.4, 3.6), color = c, mat = "Ice", transp = 0.15, life = 3.4 })
					end
					S.anim(0.4, function(a)
						st.rise = -7 * (1 - S.ease.out(a))
					end)
					S.loop(function(dt, t)
						if not (S.alive(rec) and trunk.Parent) then
							return false
						end
						local j = math.sin(t * 60) * st.shake
						local base = T + UP * st.rise + side * j
						trunk.CFrame = CFrame.new(base + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2)
						local top = base + UP * 6.5
						for i = 1, 4 do
							local yaw = i * math.pi / 2 + 0.4
							local v = Vector3.new(math.cos(yaw) * math.sin(st.tilt), math.cos(st.tilt), math.sin(yaw) * math.sin(st.tilt))
							local mid = top + v * 1.75
							local cf = CFrame.lookAt(mid, mid + v)
							branches[i].CFrame = cf
							rimes[i].Size = Vector3.new(st.rime, st.rime, 3.6)
							rimes[i].CFrame = cf + UP * 0.1
						end
						return t < 3.2
					end, 3.3)
					S.say(T + UP * 8, "CRIC... CRIC...", c, 1)
					-- la galaverna cresce e i rami si piegano
					S.anim(1.1, function(a)
						st.rime = 0.4 + 0.9 * a
						st.tilt = 0.5 + 1.1 * a * a
					end)
				end },
				{ 0.8, function()
					if st.C and S.alive(rec) then
						S.warn(st.C, 5.5 * sz, 0.9, c)
						S.show("glyphs", st.C + UP * 6, { tx = "*", c = c, n = 6, mode = "rain", dur = 0.9 })
					end
				end },
				-- SCROLLATA: tutta la brina piove giu'
				{ 1.7, function()
					if not (st.C and S.alive(rec) and u.alive) then
						return
					end
					local C = st.C
					st.shake = 0.35
					S.show("label", C + UP * 8, { tx = "SCROLLATA!", c = c, size = 1.2 })
					for i = 1, 8 do
						local a = i * math.pi / 4
						local p = C + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + (i % 3) * 1.4) * sz
						local n = S.part({ size = Vector3.new(0.25, 1.4, 0.25), color = c, mat = "Ice", life = 0.9, cf = CFrame.new(p + UP * 7) })
						S.anim(0.25, function(t)
							if n.Parent then
								n.CFrame = CFrame.new(p + UP * (7 - 6.3 * t * t))
							end
						end, function()
							S.fade(n, 0.5)
						end)
					end
					for i = 1, 4 do
						if rimes[i] then
							S.fade(rimes[i], 0.3)
						end
					end
					G.after(0.25, function()
						if S.alive(rec) and u.alive then
							S.fx("pulse", { c = c, pos = C, r = 5.5 * sz })
							S.show("label", C + UP * 4, { tx = "BRRR!", c = ICE, size = 0.9 })
							S.hit(u, C, 5.5 * sz, 9 * k, { knock = 6, freeze = 1.2, fx = item.fx, bag = rec })
						end
					end, "galaverna")
				end },
				{ 2.1, function()
					st.shake = 0
					st.tilt = 0.5
				end },
				{ 2.9, function()
					if trunk then
						S.fade(trunk, 0.4)
					end
					for i = 1, #branches do
						S.fade(branches[i], 0.4)
					end
				end },
			})
		end,
	}
end
