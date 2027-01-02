-- MISCELATORE PER MALTA (stella Q, aura): giri la malta e chi si avvicina finisce impastato, come sempre. In
-- piu' accanto al nemico cala una tinozza nera piena di malta e il miscelatore blu ci si tuffa dentro:
-- "VRRRR!"... ma la malta e' troppo dura! "TROPPO DURA!": la frusta resta incastrata e a girare e' la
-- TINOZZA, che parte in tondo attorno al nemico come una giostra impazzita e lo urta due volte (il cerchio e'
-- l'avviso). Alla fine "PLOP!": la frusta si stappa e una gran palla di malta gli piomba addosso, "IMPASTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 110, 210)
	local TUB = Color3.fromRGB(30, 30, 34)
	local MORTAR = Color3.fromRGB(150, 148, 140)

	local function mix(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or BLUE
		local cS = item.colors[2] or Color3.fromRGB(190, 195, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 40))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local L = 3.6
		local tub = S.part({ shape = "Cylinder", size = Vector3.new(2, 4, 4), color = TUB, life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.6, 3.6), color = MORTAR, mat = "Sand", life = L })
		local drill = S.part({ size = Vector3.new(1.2, 1.6, 2.6), color = cD, life = L })
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = cS, mat = "Metal", life = L })
		local a0 = math.atan2(-d.Z, -d.X)
		local st = { ang = a0, r = 3.4, dy = 7, spin = 0, ts = 0, wob = 0 }
		S.loop(function(dt, t)
			if not tub.Parent then
				return false
			end
			if st.wob > 0 then
				st.ts = st.ts + 3 * (dt or 0.03)
			else
				st.spin = st.spin + 12 * (dt or 0.03)
			end
			local T = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
			local base = CFrame.new(T + UP * 1) * CFrame.Angles(math.sin(t * 25) * st.wob, st.ts, 0)
			tub.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			top.CFrame = base * CFrame.new(0, 0.95, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local dcf = CFrame.new(T + UP * (2.6 + st.dy)) * CFrame.Angles(0, st.spin + st.ts, 0)
			drill.CFrame = dcf * CFrame.new(0, 1.6, 0)
			shaft.CFrame = dcf * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.anim(0.4, function(a)
			st.dy = 7 * (1 - S.ease.out(a))
		end)
		S.say(drill, "VRRRR!", cD, 0.5)
		S.warn(P, 4.6, 0.9, c)
		local function bump(dmg)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 5, { tx = "TUNK!", c = cD, size = 0.8 })
			S.hit(u, P, 4.6, dmg * k, { knock = 8, slow = 1.5, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.55, function()
				S.say(top, "TROPPO DURA!", c, 0.7)
				st.wob = 0.12
				S.anim(1.5, function(a)
					st.ang = a0 + math.pi * 4 * a
				end)
			end },
			{ 0.9, function()
				bump(4)
				S.warn(P, 4.6, 0.6, c)
			end },
			{ 1.5, function()
				bump(4)
			end },
			{ 2.05, function()
				st.wob = 0
				local T = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.r
				S.show("label", T + UP * 6, { tx = "PLOP!", c = MORTAR, size = 1 })
				S.anim(0.5, function(a)
					st.dy = 12 * a
				end)
				S.fade(drill, 0.5)
				S.fade(shaft, 0.5)
				S.warn(P, 3.4, 0.6, c)
				local blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = MORTAR, mat = "Sand", life = 1.2 })
				S.fly(blob, T + UP * 2, P + UP * 1.5, 0.6, 6, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "IMPASTATO!", c = c, size = 1.1 })
					S.fx("poof", { c = MORTAR, pos = P + UP, r = 3 })
					S.hit(u, P, 3.4, 8 * k, { knock = 16, up = 5, slow = 2.5, fx = item.fx, bag = bag })
					S.fade(blob, 0.4)
				end)
			end },
			{ 2.9, function()
				S.fade(tub, 0.5)
				S.fade(top, 0.5)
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
				mix(ps, item)
			end, "miscelatore_malta")
		end,
	}
end
