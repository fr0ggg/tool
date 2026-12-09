-- PORCELLINO DI TERRA (stella N, throw): la pallina che rotola travolgendo i nemici resta. In piu' accanto
-- a te arriva un porcellino di terra gigante a sei placche: "PRONTI...", si arrotola a palla e corre lungo
-- la striscia accesa fino al nemico, "ROTOLONE!". Pero' frena tardi, si srotola e resta A PANCIA IN SU con
-- le zampette che si agitano: "AIUTO!". Allora si da' una spinta, "HOP!", fa una capriola in aria e
-- ricade proprio sul nemico (il cerchio e' l'avviso): "PATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLATE = Color3.fromRGB(95, 95, 105)
	local LEG = Color3.fromRGB(60, 55, 55)
	local R = 1.4

	local function stick(p, a, b)
		local d = (b - a).Magnitude
		if d > 0.05 then
			p.Size = Vector3.new(0.2, 0.2, d)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or PLATE
			local c2 = item.colors[2] or Color3.fromRGB(140, 140, 150)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 120))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local segs, legs = {}, {}
				for i = 1, 6 do
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.5, 1.5), color = (i % 2 == 0) and c2 or c1, mat = "Slate", life = L })
					legs[i] = S.part({ size = Vector3.new(0.2, 0.2, 1), color = LEG, life = L })
				end
				local ant = { S.part({ size = Vector3.new(0.15, 0.15, 1), color = LEG, life = L }), S.part({ size = Vector3.new(0.15, 0.15, 1), color = LEG, life = L }) }
				local st = { pos = S.ground(G.pos(u) + d * 4), curl = 0, roll = 0, flip = 0, y = 0 }
				S.loop(function(dt, t)
					if not segs[1].Parent then
						return false
					end
					local cu = st.curl
					local base = S.face(st.pos + UP * (0.75 + cu * (R - 0.75) + st.y), d) * CFrame.Angles(0, 0, st.flip)
					for i = 1, 6 do
						local z = (i - 3.5) * 0.85
						local phi = st.roll + (i - 1) * math.pi / 3
						local off = Vector3.new(0, 0, z):Lerp(Vector3.new(0, R * math.cos(phi), R * math.sin(phi)), cu)
						segs[i].CFrame = base * CFrame.new(off) * CFrame.Angles(-phi * cu, 0, 0)
					end
					local wig = (st.flip > 1) and 0.6 or 0.25
					for i = 1, 6 do
						local s = (i % 2 == 0) and 1 or -1
						local z = (math.floor((i - 1) / 2) - 1) * 1.2
						local sw = math.sin(t * 16 + i) * wig
						stick(legs[i], base * Vector3.new(s * 0.9, -0.4, z), base * Vector3.new(s * 1.6, -1 + sw, z + sw))
						legs[i].Transparency = (cu > 0.5) and 1 or 0
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						stick(ant[i], base * Vector3.new(s * 0.3, 0.2, -2.5), base * Vector3.new(s * 1, 0.7 + math.sin(t * 10) * 0.2, -3.4))
						ant[i].Transparency = (cu > 0.5) and 1 or 0
					end
					return S.alive(rec)
				end, L)
				S.show("smoke", st.pos, { c = c2, n = 4, r = 2 })
				S.say(st.pos + UP * 4, "PRONTI...", c1, 0.6)
				S.anim(0.4, function(a)
					st.curl = a
					st.roll = a * 0.8
				end)
				local from = st.pos
				local stop = P + d * 4
				local strip = S.part({ size = Vector3.new(3, 0.1, (stop - from).Magnitude), color = c, neon = true, transp = 0.6, life = 1.4, cf = S.face(from:Lerp(stop, 0.5) + UP * 0.08, d) })
				S.warn(P, 3, 0.8, c)
				local seen = {}
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "ROTOLONE!", c = c1, size = 1 })
					local last = from + UP * R
					S.anim(0.5, function(a)
						st.pos = from:Lerp(stop, a)
						st.roll = 0.8 + a * 12
						local now = st.pos + UP * R
						S.sweep(u, last, now, 2.5, 6 * k, { knock = 22, up = 8, fx = item.fx, bag = rec }, seen)
						last = now
					end, function()
						S.fade(strip, 0.2)
					end)
				end, "porcellino rotola")
				G.after(1.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.curl = 1 - a
						st.flip = math.pi * a
					end)
					S.say(st.pos + UP * 4, "AIUTO! PANCIA IN SU!", c1, 0.8)
				end, "porcellino pancia")
				G.after(1.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local T = S.ground(e and e.alive and G.pos(e) or P)
					S.warn(T, 3.5, 0.75, c)
					G.after(0.15, function()
						local p0 = st.pos
						S.say(p0 + UP * 3, "HOP!", c2, 0.4)
						S.anim(0.6, function(a)
							st.pos = p0:Lerp(T, a)
							st.y = 7 * 4 * a * (1 - a)
							st.flip = math.pi * (1 + a)
						end, function()
							st.y = 0
							st.flip = 0
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = T, r = 3.5 })
							S.shake(T, 0.6)
							S.show("label", T + UP * 6, { tx = "PATAPUM!", c = c, size = 1.3 })
							S.hit(u, T, 3.5, 7 * k, { knock = 16, up = 14, stun = 0.5, fx = item.fx, bag = rec })
						end)
					end, "porcellino hop")
				end, "porcellino avviso")
				G.after(3.1, function()
					for i = 1, 6 do
						S.fade(segs[i], 0.3)
						S.fade(legs[i], 0.3)
					end
					S.fade(ant[1], 0.3)
					S.fade(ant[2], 0.3)
				end, "porcellino fine")
			end, "porcellino di terra")
		end,
	}
end
