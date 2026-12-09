-- CARTOLINA (stella M, throw): la cartolina lanciata come un frisbee resta. In piu' ne vola una GIGANTE con
-- il mare, il sole e un buco tondo per la faccia, come i cartelloni delle foto ricordo: "SALUTI DAL MARE!".
-- Si raddrizza sopra il nemico e gli scende addosso, la sua testa spunta dal buco: "INCORNICIATO!". Poi
-- "SORRIDI!"... "CLICK!": il flash lo abbaglia. Infine la cartolina si ribalta e riparte in volo girando
-- come un frisbee, portandoselo in aria: "SPEDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 200, 255)
	local SEA = Color3.fromRGB(30, 110, 200)
	local SUN = Color3.fromRGB(255, 215, 60)
	local RED = Color3.fromRGB(220, 50, 50)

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
			local c1 = item.colors[1] or SKY
			local c2 = item.colors[2] or SUN
			local c = G.fxColor(item.fx, c2)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 16))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local sky = S.part({ size = Vector3.new(7, 2.4, 0.3), color = c1, life = L })
				local sea = S.part({ size = Vector3.new(7, 2.4, 0.3), color = SEA, life = L })
				local sun = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 0.4), color = c2, neon = true, life = L })
				local foam = S.part({ size = Vector3.new(7, 0.3, 0.35), color = Color3.new(1, 1, 1), life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.1, 2.1), color = Color3.fromRGB(40, 30, 30), transp = 0.55, life = L })
				local stamp = S.part({ size = Vector3.new(1, 1.2, 0.35), color = RED, life = L })
				local rot = CFrame.lookAt(Vector3.new(), -d)
				local st = { pos = me + UP * 6, tilt = 0, spin = 0 }
				S.loop(function()
					if not sky.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * rot * CFrame.Angles(-(1 - st.tilt) * math.pi / 2, 0, 0)
					sky.CFrame = cf * CFrame.new(0, 1.2, 0)
					sea.CFrame = cf * CFrame.new(0, -1.2, 0)
					foam.CFrame = cf * CFrame.new(0, 0, -0.05)
					sun.CFrame = cf * CFrame.new(-2.3, 1.4, -0.2)
					hole.CFrame = cf * CFrame.new(0, 0.9, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
					stamp.CFrame = cf * CFrame.new(2.8, 1.6, -0.1)
					return true
				end, L)
				S.say(me + UP * 6, "SALUTI DAL MARE!", c1, 0.9)
				S.warn(P, 3, 1.0, c)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * 9, a) + UP * math.sin(a * math.pi) * 3
					st.spin = a * math.pi * 4
				end)
				S.seq({
					{ 0.6, function()
						S.anim(0.25, function(a)
							st.tilt = S.ease.back(a)
						end)
					end },
					{ 0.85, function()
						S.anim(0.15, function(a)
							st.pos = (P + UP * 9):Lerp(P + UP * 3.6, a * a)
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "INCORNICIATO!", c = c, size = 1 })
						S.hit(u, P, 3, 4 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
						S.say(sky, "SORRIDI!", c2, 0.6)
						S.warn(P, 3.5, 0.6, Color3.new(1, 1, 1))
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "CLICK!", c = Color3.new(1, 1, 1), size = 1.2 })
						S.show("flash", P, { c = Color3.new(1, 1, 1), r = 14 })
						S.flash(P + UP * 4, Color3.new(1, 1, 1), 6)
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
						S.warn(P, 4, 0.6, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SPEDITO!", c = RED, size = 1.3 })
						S.show("confetti", P + UP * 4, { c = c1, c2 = c2, n = 10 })
						S.hit(u, P, 4, 8 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
						local p0 = st.pos
						S.anim(0.25, function(a)
							st.tilt = 1 - a
						end)
						S.anim(0.8, function(a)
							st.pos = p0:Lerp(P + UP * 30 + d * 12, a * a)
							st.spin = a * math.pi * 6
						end)
					end },
					{ 2.8, function()
						S.fade(sky, 0.3)
						S.fade(sea, 0.3)
						S.fade(sun, 0.3)
						S.fade(foam, 0.3)
						S.fade(hole, 0.3)
						S.fade(stamp, 0.3)
					end },
				})
			end, "cartolina")
		end,
	}
end
