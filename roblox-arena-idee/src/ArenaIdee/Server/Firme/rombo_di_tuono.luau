-- ROMBO DI TUONO (stella M, aura): il tuono che stordisce tutti attorno a te resta. In piu' davanti al nemico
-- arriva una NUVOLA DA CORSA: un nuvolone nero su due ruote, col manubrio, il faro e la marmitta. Da' gas
-- "BRUM! BRUM!" sputando fumo, la barra dei GIRI si riempie e ogni sgasata fa tremare il cerchio d'avviso.
-- Poi "BRUUUUM!": parte a tutto gas, passa sopra il nemico lasciando una sgommata di fulmini e se ne va
-- impennando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(80, 85, 100)
	local TYRE = Color3.fromRGB(30, 30, 35)
	local CHROME = Color3.fromRGB(200, 205, 215)
	local BOLT = Color3.fromRGB(255, 235, 80)

	local function racer(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CLOUD
		local c = G.fxColor(item.fx, item.colors[2] or BOLT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Q = P - d * 9
		local L = 3.4
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3) * (i == 2 and 1.3 or 1), color = cC, life = L })
		end
		local wheels = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2, 2), color = TYRE, life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2, 2), color = TYRE, life = L }),
		}
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.25, 0.25), color = CHROME, mat = "Metal", life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = L })
		local pipe = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.5, 0.5), color = CHROME, mat = "Metal", life = L })
		local st = { x = 0, spin = 0, shake = 0, tilt = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and puffs[1].Parent) then
				return false
			end
			local p = Q + d * st.x + UP * (2.2 + math.sin(t * 40) * 0.08 * st.shake)
			local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(st.tilt, 0, 0)
			puffs[1].CFrame = cf * CFrame.new(0, 0.6, 1.4)
			puffs[2].CFrame = cf * CFrame.new(0, 1.1, 0)
			puffs[3].CFrame = cf * CFrame.new(0, 0.7, -1.4)
			wheels[1].CFrame = cf * CFrame.new(0, -1.2, 1.9) * CFrame.Angles(st.spin, 0, 0)
			wheels[2].CFrame = cf * CFrame.new(0, -1.2, -1.9) * CFrame.Angles(st.spin, 0, 0)
			bar.CFrame = cf * CFrame.new(0, 2.3, -1.9)
			lamp.CFrame = cf * CFrame.new(0, 0.9, -3)
			pipe.CFrame = cf * CFrame.new(0.9, -0.5, 2.6) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		local function rev(n)
			st.shake = 1
			S.anim(0.25, function(a)
				st.spin = st.spin + 0.6
				st.shake = 1 - a
			end)
			S.show("smoke", pipe.Position, { c = Color3.fromRGB(60, 60, 70), n = 5, r = 1.5 })
			S.say(puffs[2], n, c, 0.35)
		end
		S.warn(P, 4.5, 1.4, c)
		S.show("meter", Q + UP * 7, { tx = "GIRI", c = c, dur = 1.3 })
		S.seq({
			{ 0.2, function()
				rev("BRUM!")
			end },
			{ 0.6, function()
				rev("BRUM! BRUM!")
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("ring", P + UP, { c = cC, r = 4.5, n = 1 })
				S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				rev("BRUUM!")
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "BRUUUUM!", c = c, size = 1.4 })
				S.shake(P, 0.6)
				local seen = {}
				local last = Q + d * st.x + UP
				S.anim(0.7, function(a)
					st.x = 20 * a * a
					st.spin = st.spin + 1.2
					local now = Q + d * st.x + UP
					if u.alive then
						S.sweep(u, last, now, 3.2, 10 * k, { knock = 30, up = 8, stun = 0.9, fx = item.fx, bag = bag }, seen)
					end
					last = now
				end)
				for i = 0, 3 do
					local a0, a1 = Q + d * (i * 5) + UP * 0.2, Q + d * (i * 5 + 5) + UP * 0.2
					G.after(0.1 + i * 0.12, function()
						S.fx("bolt", { c = c, from = a0, to = a1 })
					end, "rombo sgommata")
				end
			end },
			{ 2.15, function()
				S.say(puffs[2], "VROOOM!", cC, 0.6)
				S.anim(0.6, function(a)
					st.tilt = 0.7 * S.ease.out(a)
					st.x = 20 + 10 * a
				end)
				for i = 1, 3 do
					S.fade(puffs[i], 0.8)
				end
				S.fade(wheels[1], 0.8)
				S.fade(wheels[2], 0.8)
				S.fade(bar, 0.8)
				S.fade(lamp, 0.8)
				S.fade(pipe, 0.8)
			end },
			{ 3.2, function()
				st.on = false
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				racer(ps, item)
			end, "rombo_di_tuono")
		end,
	}
end
