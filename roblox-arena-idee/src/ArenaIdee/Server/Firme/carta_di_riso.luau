-- CARTA DI RISO (stella T, move): il foglio trasparente che ti fa planare leggero resta. In piu' un
-- secondo foglio, rigido come un vetrino, fa "UN TUFFO..." in una ciotola d'acqua accanto al nemico: esce
-- tutto molle e tremolante, "MORBIDA!", e gli si stende sotto i piedi (il cerchio e' l'avviso). Arrivano
-- bastoncini di carota e cetriolo e il foglio si arrotola di scatto: "INVOLTINO!", il nemico resta chiuso
-- dentro il rotolo trasparente. Poi "SROTOLA!": il rotolo parte via srotolandosi e lo catapulta lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local BOWL = Color3.fromRGB(230, 225, 215)
	local WATER = Color3.fromRGB(120, 190, 240)
	local VEG = { Color3.fromRGB(245, 140, 40), Color3.fromRGB(90, 170, 70), Color3.fromRGB(170, 220, 110) }

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local c = G.fxColor(item.fx, WATER)
		local U = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 6)
		local L = 3.4
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 5, 5), color = BOWL, life = L, cf = CFrame.new(B + UP * 0.7) * flat })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4.4, 4.4), color = WATER, transp = 0.3, life = L, cf = CFrame.new(B + UP * 1.35) * flat })
		local sheet = S.part({ size = Vector3.new(6, 0.12, 6), color = cP, transp = 0.45, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(6, 1, 1), color = cP, transp = 1, life = L })
		local sticks = {}
		for i = 1, 3 do
			sticks[i] = S.part({ size = Vector3.new(4.6, 0.45, 0.45), color = VEG[i], transp = 1, life = L })
		end
		-- mode: "fly" (il foglio vola/si immerge), "roll" (si arrotola), "unroll" (si srotola)
		local st = { mode = "fly", pos = U + UP * 5, tilt = 0, soft = 0, f = 0, g = 0 }
		local function span(a, b)
			local v = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
			sheet.Size = Vector3.new(6, 0.12, math.max(0.2, v.Magnitude))
			sheet.CFrame = CFrame.fromMatrix((a + b) / 2, side, UP)
		end
		S.loop(function(dt, tt)
			if not sheet.Parent then
				return false
			end
			local wob = math.sin(tt * 14) * 0.18 * st.soft
			if st.mode == "fly" then
				sheet.Size = Vector3.new(6, 0.12, 7.5)
				sheet.CFrame = CFrame.fromMatrix(st.pos, side, UP) * CFrame.Angles(st.tilt * math.pi / 2 + wob, 0, wob * 0.5)
			else
				local rc, r
				if st.mode == "roll" then
					r = 0.3 + 2.3 * st.f
					rc = P - d * (6 - 6 * st.f) + UP * r
					span(rc, P + d * 1.5 + UP * 0.1)
				else
					r = 2.6 - 2.3 * st.g
					rc = P + d * (9 * st.g) + UP * r
					span(P + UP * 0.1, rc)
				end
				local pulse = 1 + math.sin(tt * 10) * 0.05 * (1 - st.g)
				roll.Size = Vector3.new(6, r * 2 * pulse, r * 2 * pulse)
				roll.CFrame = CFrame.fromMatrix(rc, side, UP)
				for i = 1, 3 do
					local o = (i - 2) * 0.6
					if st.f > 0.85 and st.g < 0.3 then
						sticks[i].CFrame = CFrame.fromMatrix(rc + d * o + UP * o * 0.5, side, UP)
					end
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "UN TUFFO...", WATER, 0.8)
		S.anim(0.45, function(a)
			st.pos = (U + UP * 5):Lerp(B + UP * 2.4, a) + UP * (3 * a * (1 - a))
			st.tilt = a
		end)
		S.seq({
			{ 0.45, function()
				S.anim(0.2, function(a)
					st.pos = (B + UP * 2.4):Lerp(B + UP * 1.3, a)
				end)
			end },
			{ 0.62, function()
				S.show("label", B + UP * 4, { tx = "PLIF!", c = WATER, size = 0.8 })
				S.fx("pop", { c = WATER, pos = B + UP * 1.5, r = 2.5 })
				st.soft = 1
				S.say(sheet, "MORBIDA!", cP, 0.8)
				S.warn(P, 3.5, 1.05, c)
				local from = st.pos
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P - d * 2.25 + UP * 0.15, S.ease.out(a)) + UP * (2.5 * a * (1 - a))
					st.tilt = 1 - a
				end)
			end },
			{ 1.1, function()
				for i = 1, 3 do
					sticks[i].Transparency = 0
					local to = P + UP * 0.4 + d * ((i - 2) * 0.9)
					sticks[i].CFrame = CFrame.fromMatrix(to + UP * 5, side, UP)
					S.anim(0.2, function(a)
						sticks[i].CFrame = CFrame.fromMatrix(to + UP * 5 * (1 - a), side, UP)
					end)
				end
			end },
			{ 1.2, function()
				st.mode = "roll"
				roll.Transparency = 0.45
				S.anim(0.47, function(a)
					st.f = a
				end)
			end },
			{ 1.68, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "INVOLTINO!", c = VEG[1], size = 1.1 })
				S.hit(u, P, 3.5, 7 * k, { knock = 0, stun = 0.8, slow = 1, fx = item.fx, bag = bag })
				S.warn(P - d * 1.5, 5, 0.75, c)
			end },
			{ 2.43, function()
				if not u.alive then
					return
				end
				st.mode = "unroll"
				S.say(roll, "SROTOLA!", cP, 0.7)
				S.anim(0.35, function(a)
					st.g = S.ease.out(a)
				end)
				for i = 1, 3 do
					S.fly(sticks[i], sticks[i].Position, P + d * (6 + i * 2) + side * ((i - 2) * 3), 0.5, 4)
				end
				S.hit(u, P - d * 1.5, 5, 8 * k, { knock = 30, up = 18, fx = item.fx, bag = bag })
			end },
			{ 2.95, function()
				S.fade(sheet, 0.3)
				S.fade(roll, 0.3)
				S.fade(bowl, 0.3)
				S.fade(water, 0.3)
				for i = 1, 3 do
					S.fade(sticks[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "carta_di_riso")
		end,
	}
end
