-- FESTONE (stella I, trap): i due festoni tesi che impigliano restano. In piu' ai due lati del nemico
-- spuntano due pali con un festone di bandierine teso in mezzo, e il festone comincia a girare come una
-- CORDA PER SALTARE: "SALTA!". La striscia accesa per terra dice dove passa: tre giri sempre piu' veloci,
-- e a ogni giro chi non salta inciampa. Alla fine il festone gli si avvolge attorno a spirale come il nastro
-- di un regalo: "PACCO REGALO!", e lui resta impacchettato per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local ROPE = Color3.fromRGB(245, 240, 225)
	local NP = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(230, 50, 50), item.colors[2] or Color3.fromRGB(255, 210, 40), item.colors[3] or Color3.fromRGB(70, 170, 255) }
			local c = G.fxColor(item.fx, cols[2])
			local segs, flags = {}, {}
			for i = 1, NP - 1 do
				segs[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = 4.4, transp = 1 })
				flags[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1.1, 1), color = cols[(i - 1) % 3 + 1], mat = "Fabric", life = 4.4, transp = 1 })
			end
			local st = { mode = "off", phi = math.pi }
			local function draw(pts, ns)
				for i = 1, NP - 1 do
					local a, b = pts[i], pts[i + 1]
					local m = (a + b) / 2
					local len = math.max(0.1, (b - a).Magnitude)
					segs[i].Transparency = 0
					flags[i].Transparency = 0
					segs[i].Size = Vector3.new(0.15, 0.15, len)
					segs[i].CFrame = CFrame.lookAt(m, b)
					local n = ns[i]
					flags[i].CFrame = CFrame.lookAt(m + n * 0.6, m + n * 0.6 + (b - a), -n)
				end
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					local A, B = P + side * 6, P - side * 6
					st.A, st.B, st.P, st.d = A, B, P, d
					for _, base in ipairs({ A, B }) do
						local pole = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.6, 0.6), color = WOOD, mat = "Wood", life = 4.2,
							cf = CFrame.new(base - UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2) })
						S.anim(0.3, function(a)
							if pole.Parent then
								pole.CFrame = CFrame.new(base + UP * (5 * a - 2.5)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end
					-- la striscia per terra: dove passera' il festone (avviso che resta acceso)
					S.part({ size = Vector3.new(1.6, 0.1, 12), color = c, neon = true, transp = 0.5, life = 2.9,
						cf = CFrame.lookAt(P + UP * 0.08, B + UP * 0.08) })
					S.say(P + UP * 6, "SALTA!", cols[1], 0.8)
					st.mode = "rope"
					st.t0 = G.now()
				end },
			})
			local passes = 0
			S.loop(function(dt)
				if not (S.alive(rec) and u.alive and segs[1].Parent) then
					return false
				end
				if st.mode == "rope" then
					local tt = G.now() - st.t0
					-- tre giri: il primo lento, poi sempre piu' veloce (in fondo a ogni giro tocca terra)
					local speed = (tt < 1.1) and 5.2 or 7.5
					st.phi = st.phi + dt * speed
					if st.phi >= math.pi * 2 then
						st.phi = st.phi - math.pi * 2
						passes = passes + 1
						local hitWide = { knock = 0, up = 10, stun = 0.3, fx = item.fx, bag = rec }
						S.line(u, st.A + UP, st.B + UP, 1.4, 3 * k, hitWide)
						S.show("label", st.P + UP * (4 + passes), { tx = (passes < 3) and "SALTA!" or "ANCORA!", c = cols[passes] or c, size = 0.9 })
						if passes >= 3 then
							st.mode = "wrap"
						end
					end
					local pts, ns = {}, {}
					local n = -UP * math.cos(st.phi) + st.d * math.sin(st.phi)
					for i = 1, NP do
						local s = (i - 1) / (NP - 1)
						pts[i] = st.A:Lerp(st.B, s) + UP * 4.8 + n * (4.6 * math.sin(math.pi * s))
					end
					for i = 1, NP - 1 do
						ns[i] = n
					end
					draw(pts, ns)
				elseif st.mode == "wrap" then
					st.mode = "done"
					local tgt = S.enemy(u, 60)
					local T = tgt and S.ground(G.pos(tgt)) or st.P
					S.warn(T, 3, 0.6, cols[2])
					S.anim(0.6, function(a)
						local pts, ns = {}, {}
						for i = 1, NP do
							local ang = i * 1.1 + a * 6
							local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
							local helix = T + out * 1.9 + UP * (0.6 + i * 0.55)
							local s = (i - 1) / (NP - 1)
							local line = st.A:Lerp(st.B, s) + UP * 4.8
							pts[i] = line:Lerp(helix, S.ease.inOut(a))
							ns[i] = out
						end
						draw(pts, ns)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", T + UP * 7, { tx = "PACCO REGALO!", c = cols[1], size = 1.2 })
						S.show("confetti", T + UP * 4, { c = cols[1], c2 = cols[3], n = 12 })
						local _, list = S.hit(u, T, 3, 6 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.4, 1, u)
						end
						for i = 1, NP - 1 do
							S.fade(segs[i], 0.9)
							S.fade(flags[i], 0.9)
						end
					end)
					return false
				end
				return true
			end, 4.2)
		end,
	}
end
