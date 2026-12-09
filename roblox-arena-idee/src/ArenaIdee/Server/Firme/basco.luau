-- BASCO (stella L, throw): il basco lanciato come un frisbee resta. In piu' dal cielo scende girando un
-- BASCO GIGANTE morbido che si posa sul nemico come un coperchio: "PLOF!" e lui ci resta sotto, lento.
-- Poi il basco comincia a gonfiarsi come un palloncino ("PFFF..."), sempre piu' tondo e tremolante,
-- finche' "BUM!": scoppia in coriandoli, lo sbalza in aria e il codino in cima vola via come un tappo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 42)
	local RED = Color3.fromRGB(210, 40, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c1 = item.colors[1] or BLACK
			local c2 = item.colors[2] or RED
			local c = G.fxColor(item.fx, c2)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local top = P + UP * 18
				local st = { pos = top, scale = 1, spin = 0, cork = false }
				local dome = S.part({ shape = "Ball", size = Vector3.new(6, 2, 6) * sz, color = c1, mat = "Fabric", life = 3.6 })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 5.6, 5.6) * sz, color = c1, mat = "Fabric", life = 3.6 })
				local stalk = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.45, 0.45) * sz, color = c2, life = 3.6 })
				S.loop(function()
					if not dome.Parent then
						return false
					end
					local s = st.scale * sz
					local rot = CFrame.new(st.pos + UP * 0.5 * (st.scale - 1)) * CFrame.Angles(0, st.spin, 0)
					dome.Size = Vector3.new(6 * s, 2 * s * (0.6 + 0.4 * st.scale), 6 * s)
					dome.CFrame = rot * CFrame.new(0, 0.6 * s, 0)
					rim.Size = Vector3.new(0.5 * s, 5.6 * s, 5.6 * s)
					rim.CFrame = rot * CFrame.Angles(0, 0, math.pi / 2)
					if not st.cork then
						stalk.CFrame = rot * CFrame.new(0, (0.6 + 0.8 * st.scale + 0.6) * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return true
				end, 3.6)
				S.say(G.pos(u) + UP * 6, "OPLA'!", c2, 0.7)
				S.warn(P, 3.5 * sz, 1.0, c)
				S.anim(0.9, function(a)
					st.pos = top:Lerp(P + UP * 4.6, a * a)
					st.spin = a * 12
				end)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "PLOF!", c = c2, size = 1.1 })
						S.fx("poof", { c = c1, pos = P + UP * 3, r = 3 })
						S.hit(u, P, 3.5 * sz, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.say(P + UP * 10, "PFFF...", c2, 1)
						S.warn(P, 5.5 * sz, 1.1, c)
						S.show("glyphs", P + UP * 6, { tx = "~", c = c2, mode = "rise", n = 5 })
						S.anim(1.05, function(a)
							st.scale = 1 + 0.9 * a + 0.08 * math.sin(a * 30)
							st.spin = 12 + a * 3
						end)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 10, { tx = "BUM!", c = c2, size = 1.4 })
						S.show("confetti", P + UP * 5, { c = c1, c2 = c2, n = 16 })
						S.fx("pop", { c = c2, pos = P + UP * 5, r = 5 })
						S.hit(u, P, 5.5 * sz, 9 * k, { knock = 14, up = 36, fx = item.fx, bag = rec })
						st.cork = true
						S.fade(dome, 0.15)
						S.fade(rim, 0.15)
						S.fly(stalk, stalk.Position, P + UP * 22, 0.7, 0, nil, 3)
					end },
					{ 2.8, function()
						if stalk.Parent then
							S.fade(stalk, 0.3)
						end
					end },
				})
			end, "basco")
		end,
	}
end
