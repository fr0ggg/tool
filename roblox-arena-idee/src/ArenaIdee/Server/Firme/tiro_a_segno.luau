-- TIRO A SEGNO (stella M, build): la bancarella spara palline ai nemici come sempre. In piu' proprio
-- dietro al nemico si impila una PIRAMIDE DI LATTINE giganti a strisce: "UN TIRO, UN PREMIO!". La
-- bancarella lancia una pallona di gomma ad arco (il cerchio a terra e' l'avviso), "PAM!": la piramide
-- crolla e le lattine rotolano addosso al nemico. Poi una lattina rimasta in bilico casca per ultima,
-- "TONC!", e parte la festa: "TUTTE GIU'! PREMIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 215)
	local STACK = { { -2.4, 0 }, { 0, 0 }, { 2.4, 0 }, { -1.2, 1 }, { 1.2, 1 }, { 0, 2 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 50)
			local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
			local c = G.fxColor(item.fx, cR)
			local L = 4
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local A = spot or G.pos(u)
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + d * 3
				local cans = {}
				for i = 1, #STACK do
					local s = STACK[i]
					local home = Q + side * s[1] + UP * (1.4 + s[2] * 2.8)
					local can = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = (i % 2 == 0) and cW or cR, mat = "Metal", life = L })
					local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.3, 2.3), color = TIN, mat = "Metal", life = L })
					cans[i] = { can, band, home }
					local cf = CFrame.new(home) * CFrame.Angles(0, 0, math.pi / 2)
					can.CFrame = cf
					band.CFrame = cf
				end
				S.fx("build", { c = cR, pos = Q, r = 4 })
				S.say(Q + UP * 9, "UN TIRO, UN PREMIO!", cR, 1)
				S.warn(P, 5, 1.1, c)
				-- la pallona di gomma
				G.after(0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cR, life = 2 })
					local from = A + UP * 4
					local to = Q + UP * 3
					S.fly(ball, from, to, 0.6, 6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 8, { tx = "PAM!", c = cW, size = 1.3 })
						S.fx("pop", { c = cR, pos = to, r = 3 })
						S.fly(ball, to, to + d * 8 + UP * 2, 0.5, 3)
						S.fade(ball, 0.6)
						-- le lattine volano addosso al nemico (e oltre, verso chi ha tirato)
						for i = 1, #cans - 1 do
							local cn = cans[i]
							local land = S.ground(P - d * (1 + (i % 3) * 2) + side * ((i % 3) - 1) * 3) + UP * 1.1
							S.fly(cn[1], cn[3], land, 0.45, 3, nil, 1)
							S.fly(cn[2], cn[3], land, 0.45, 3, nil, 1)
						end
						S.hit(u, P, 5, 10 * k, { knock = 22, up = 6, fx = item.fx, bag = rec })
						S.shake(P, 0.8)
					end)
				end, "tiro pallona")
				-- l'ultima lattina in bilico: trema, avviso, poi casca in testa
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local cn = cans[#cans]
					S.say(cn[1], "BILICO...", TIN, 0.6)
					S.warn(P, 2.8, 0.6, Color3.fromRGB(255, 90, 90))
					S.anim(0.6, function(a)
						local w = math.sin(a * 30) * 0.25
						local cf = CFrame.new(cn[3]) * CFrame.Angles(w, 0, math.pi / 2)
						cn[1].CFrame = cf
						cn[2].CFrame = cf
					end, function()
						S.fly(cn[1], cn[3], P + UP * 1.1, 0.3, 2, nil, 1)
						S.fly(cn[2], cn[3], P + UP * 1.1, 0.3, 2, nil, 1)
						G.after(0.3, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TONC!", c = TIN, size = 1 })
							S.hit(u, P, 2.8, 6 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = rec })
							S.show("label", P + UP * 9, { tx = "TUTTE GIU'! PREMIO!", c = cR, size = 1.2 })
							S.show("confetti", P + UP * 3, { c = cR, c2 = cW, n = 16 })
						end, "tiro tonc")
					end)
				end, "tiro bilico")
				G.after(3.2, function()
					for i = 1, #cans do
						if cans[i][1].Parent then
							S.fade(cans[i][1], 0.4)
							S.fade(cans[i][2], 0.4)
						end
					end
				end, "tiro via")
			end, "tiro a segno")
		end,
	}
end
