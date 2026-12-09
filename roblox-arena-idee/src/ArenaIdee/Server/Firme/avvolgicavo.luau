-- AVVOLGICAVO (stella N, throw): la prolunga che aggancia e riavvolge parte come sempre. In piu' accanto
-- a te si pianta il rocchetto arancione e la SPINA scende a terra e cammina sulle sue due gambette verso
-- il nemico, "TIP TAP TIP TAP"... ma il cavo e' corto! "NON CI ARRIVO!". Il rocchetto molla l'ultimo
-- metro, sotto il nemico spunta una presa dal pavimento (cerchio d'avviso) e "CLIC!": "ZZZAP!". Poi
-- "RIAVVOLGI!": la spina torna indietro a frustate lungo il cavo acceso e spazza chi c'e' in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local BLK = Color3.fromRGB(35, 35, 40)
	local BRASS = Color3.fromRGB(215, 175, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cO = item.colors[1] or ORANGE
			local cB = item.colors[2] or BLK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 240, 90))
			local L = 4.1
			local side0 = Vector3.new(-dir.Z, 0, dir.X)
			local R = S.ground(G.pos(u) + side0 * 2.5) + UP * 1.6
			local drum = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.2, 3.2), color = cO, life = L })
			local crank = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = cB, life = L })
			local plug = S.part({ size = Vector3.new(0.9, 0.8, 1.2), color = cB, life = L })
			local pinA = S.part({ size = Vector3.new(0.15, 0.7, 0.15), color = BRASS, mat = "Metal", life = L })
			local pinB = S.part({ size = Vector3.new(0.15, 0.7, 0.15), color = BRASS, mat = "Metal", life = L })
			local cable = S.part({ size = Vector3.new(0.22, 0.22, 1), color = cO, life = L })
			local st = { p = R, spin = 0, spd = 0, d = dir, walk = 0, jit = 0 }
			S.loop(function(dt, t)
				if not drum.Parent then
					return false
				end
				st.spin = st.spin + st.spd * dt
				local df = CFrame.lookAt(R, R + st.d) * CFrame.Angles(0, math.pi / 2, 0)
				drum.CFrame = df * CFrame.Angles(st.spin, 0, 0)
				crank.CFrame = df * CFrame.Angles(st.spin, 0, 0) * CFrame.new(0.7, 1, 0)
				local p = st.p + Vector3.new(math.sin(t * 40) * st.jit, 0, 0)
				local pc = CFrame.lookAt(p, p + st.d)
				plug.CFrame = pc
				local sw = math.sin(st.walk) * 0.35
				pinA.CFrame = pc * CFrame.new(0.25, -0.6, -sw)
				pinB.CFrame = pc * CFrame.new(-0.25, -0.6, sw)
				local a, b = R, p + st.d * 0.6
				local len = (b - a).Magnitude
				if len > 0.1 then
					cable.Size = Vector3.new(0.22, 0.22, len)
					cable.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
				return S.alive(rec)
			end, L)
			S.say(drum, "PROLUNGA PRONTA!", cO, 0.6)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(R, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.d = d
				local short = P - d * 2.6 + UP * 1
				local p0 = st.p
				st.spd = 10
				S.anim(1, function(a)
					st.p = p0:Lerp(short, a) + UP * math.abs(math.sin(a * 18)) * 0.5
					st.walk = a * 18
				end)
				S.say(plug, "TIP TAP TIP TAP", cB, 0.8)
				local seen = {}
				S.seq({
					{ 1.0, function()
						st.spd = 0
						st.jit = 0.25
						S.say(plug, "NON CI ARRIVO!", cO, 0.7)
						S.show("label", short + UP * 4, { tx = "-1 METRO", c = cO, size = 0.7 })
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spd = -14
						S.show("label", R + UP * 3, { tx = "SROTOLA!", c = cO, size = 0.7 })
						S.part({ size = Vector3.new(1.6, 0.6, 1.2), color = Color3.fromRGB(240, 240, 235), life = 1.6, cf = S.face(P + UP * 0.3, -d) })
						S.warn(P, 3.2, 0.8, c)
					end },
					{ 1.7, function()
						st.spd = 0
						st.jit = 0
						local a0 = st.p
						S.anim(0.3, function(a)
							st.p = a0:Lerp(P + UP * 0.9, a) + UP * 2 * math.sin(a * math.pi)
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CLIC!", c = cB, size = 0.8 })
						S.show("bolt", P, { c = c })
						S.show("label", P + UP * 8, { tx = "ZZZAP!", c = c, size = 1.3 })
						S.hit(u, P, 3.2, 9 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = rec })
						cable.Color = c
						cable.Material = Enum.Material.Neon
						for i = 1, 3 do
							S.warn(R:Lerp(P, i / 4), 2.4, 0.6, c)
						end
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(drum, "RIAVVOLGI!", cO, 0.6)
						st.spd = 30
						local a0 = st.p
						local last = a0
						S.anim(0.45, function(a)
							st.p = a0:Lerp(R + d * 1.5, a) + UP * math.sin(a * 25) * 1.2
							S.sweep(u, last, st.p, 2.4, 5 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
							last = st.p
						end, function()
							st.spd = 0
							cable.Color = cO
							S.show("label", R + UP * 4, { tx = "AVVOLTO!", c = cO, size = 0.8 })
						end)
					end },
					{ 3.6, function()
						S.fade(drum, 0.3)
						S.fade(crank, 0.3)
						S.fade(plug, 0.3)
						S.fade(pinA, 0.3)
						S.fade(pinB, 0.3)
						S.fade(cable, 0.3)
					end },
				})
			end, "avvolgicavo")
		end,
	}
end
