-- MUSICA DISCO (stella P, build): la cassa che fa ballare e perdere la strada resta. In piu' parte una
-- seconda cassa piu' piccola che mette i PATTINI A ROTELLE: "SI PATTINA!". Sfreccia fino al nemico e gli
-- fa un giro tondo attorno lasciando per terra una scia di luci colorate (la scia e il cerchio sono
-- l'avviso), pompando i bassi a ogni curva. Poi "GIRAVOLTA!": stringe a spirale e gli piomba addosso col
-- bassone, "BUM-CIAK!", e chi e' colpito resta a ballare tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 60, 255)
	local PINK = Color3.fromRGB(255, 70, 190)
	local DARK = Color3.fromRGB(30, 25, 40)
	local GOLD = Color3.fromRGB(255, 215, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = item.colors[1] or VIOLET
			local cP = item.colors[2] or PINK
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.6
				local box = S.part({ size = Vector3.new(2.4, 3, 2), color = DARK, life = L })
				local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = cV, neon = true, life = L })
				local tw = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.8, 0.8), color = cP, neon = true, life = L })
				local wheels = {}
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.8, 0.8), color = GOLD, life = L })
				end
				-- st.pos = dove sta la cassa, st.face = verso dove guarda, st.pump = quanto pompa il bassone
				local st = { pos = S.ground(G.pos(u) + dir * 3), face = dir, pump = 0, spin = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and box.Parent) then
						return false
					end
					local f = st.face
					if f.Magnitude < 0.1 then
						f = Vector3.new(0, 0, -1)
					end
					local base = CFrame.lookAt(st.pos, st.pos + f) * CFrame.Angles(0, st.spin, 0)
					local hop = math.abs(math.sin(t * 10)) * 0.3
					local bx = base * CFrame.new(0, 2.1 + hop, 0)
					box.CFrame = bx
					local p = 1 + st.pump * math.abs(math.sin(t * 16)) * 0.5
					cone.Size = Vector3.new(0.4, 1.8 * p, 1.8 * p)
					cone.CFrame = bx * CFrame.new(0, -0.5, -1.05) * CFrame.Angles(0, math.pi / 2, 0)
					tw.CFrame = bx * CFrame.new(0, 0.95, -1.05) * CFrame.Angles(0, math.pi / 2, 0)
					for i = 1, 4 do
						local x = (i <= 2) and -0.9 or 0.9
						local z = (i % 2 == 1) and -0.7 or 0.7
						wheels[i].CFrame = base * CFrame.new(x, 0.4, z) * CFrame.Angles(t * 12, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(box, "SI PATTINA!", cP, 0.7)
				local R = 7
				local d0 = G.flatDir(P, st.pos)
				if d0.Magnitude < 0.1 then
					d0 = -dir
				end
				local ang0 = math.atan2(d0.Z, d0.X)
				local start = P + Vector3.new(math.cos(ang0), 0, math.sin(ang0)) * R
				local from = st.pos
				-- 1) sfreccia fino al nemico
				S.anim(0.4, function(a)
					st.pos = from:Lerp(start, a)
					st.face = G.flatDir(from, start)
				end, function()
					-- 2) giro tondo con la scia di luci (l'avviso)
					local dots = 0
					S.anim(0.9, function(a)
						local ang = ang0 + a * math.pi * 2
						local np = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
						st.face = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						st.pos = np
						st.pump = 1
						if a * 10 > dots and dots < 10 then
							dots = dots + 1
							S.part({ shape = "Ball", size = Vector3.new(0.8, 0.3, 0.8), color = (dots % 2 == 0) and cV or cP, neon = true, life = 1.4, cf = CFrame.new(np + UP * 0.15) })
						end
					end)
					S.warn(P, 4.5, 1.2, c)
				end)
				-- 3) GIRAVOLTA: spirale verso il centro e colpo di bassone
				G.after(1.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "GIRAVOLTA!", c = cV, size = 1 })
					local a0 = st.pos
					local ang1 = math.atan2(a0.Z - P.Z, a0.X - P.X)
					S.anim(0.5, function(a)
						local r = R * (1 - a)
						local ang = ang1 + a * math.pi * 1.5
						st.pos = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
						st.spin = a * math.pi * 4
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 0
						S.show("label", P + UP * 8, { tx = "BUM-CIAK!", c = cP, size = 1.5 })
						S.show("confetti", P + UP * 4, { c = cV, c2 = GOLD, n = 16 })
						S.show("ring", P, { c = cP, c2 = cV, r = 8 })
						S.flash(P, cV, 10)
						local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 18, up = 12, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
							S.show("glyphs", list[i].u, { tx = "♪", c = cP, n = 6, mode = "orbit" })
						end
					end)
				end, "disco giravolta")
				G.after(2.6, function()
					st.pump = 0
					S.say(box, "CHE SERATA!", GOLD, 0.6)
					S.fade(box, 0.6)
					S.fade(cone, 0.6)
					S.fade(tw, 0.6)
					for i = 1, 4 do
						S.fade(wheels[i], 0.6)
					end
				end, "disco via")
				G.after(3.4, function()
					st.on = false
				end, "disco stop")
			end, "musica disco")
		end,
	}
end
