-- PASS DEL BACKSTAGE (stella P, move): il pass ti porta dritto dietro le quinte, come sempre. E dietro le
-- quinte c'e' l'angolo degli EFFETTI SONORI fatti a mano: accanto al nemico spuntano la vecchia macchina del
-- vento (un tamburo di legno con la manovella) e una grande lastra di latta appesa. "SILENZIO IN QUINTA!":
-- la manovella gira sempre piu' veloce e "FIUUUU!", il vento lo spinge contro la lastra. Poi la lastra trema
-- (il cerchio avvisa) e fa il TUONO: "TRRROOOM!". Alla fine si sgancia e gli cade addosso: "BOOONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local TIN = Color3.fromRGB(190, 195, 205)
	local GOLD = Color3.fromRGB(255, 200, 60)

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local W = P - d * 3.6 + s * 1.2 -- la macchina del vento, davanti al nemico
		local T = P + d * 4.2 -- la lastra del tuono, alle sue spalle
		local base = S.part({ size = Vector3.new(1.2, 1.6, 2.6), color = WOOD:Lerp(Color3.new(0, 0, 0), 0.3), mat = "Wood", life = L })
		local drum = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.8, 2.8), color = WOOD, mat = "Wood", life = L })
		local slats = {}
		for i = 1, 2 do
			slats[i] = S.part({ size = Vector3.new(2.7, 0.25, 2.9), color = Color3.fromRGB(235, 225, 200), mat = "Fabric", life = L })
		end
		local crank = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = cG, mat = "Metal", life = L })
		local beam = S.part({ size = Vector3.new(5, 0.4, 0.4), color = WOOD, mat = "Wood", life = L })
		local posts = {}
		for i = 1, 2 do
			posts[i] = S.part({ size = Vector3.new(0.4, 6.4, 0.4), color = WOOD, mat = "Wood", life = L })
		end
		local sheet = S.part({ size = Vector3.new(3.8, 4.6, 0.12), color = TIN, mat = "Metal", life = L })
		local st = { rise = -7, spin = 0, speed = 1, wob = 0, fall = 0 }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			local y = UP * st.rise
			st.spin = st.spin + dt * st.speed
			-- macchina del vento: il tamburo gira lungo l'asse che punta verso il nemico
			local dcf = S.face(W + UP * 2.6 + y, s)
			base.CFrame = S.face(W + UP * 0.8 + y, d)
			drum.CFrame = dcf * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin, 0, 0)
			for i = 1, 2 do
				slats[i].CFrame = dcf * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.spin + i * math.pi / 2, 0, 0) * CFrame.new(0, 0, 0)
			end
			crank.CFrame = dcf * CFrame.new(0, 0, 1.5) * CFrame.Angles(0, 0, st.spin) * CFrame.new(0, 0.6, 0)
			-- la lastra appesa alla trave
			local top = T + UP * 6 + y
			beam.CFrame = S.face(top, d)
			posts[1].CFrame = S.face(T + s * 2.4 + UP * 3.2 + y, d)
			posts[2].CFrame = S.face(T - s * 2.4 + UP * 3.2 + y, d)
			if st.fall > 0 then
				-- sganciata: cade in avanti facendo perno sul bordo in basso
				sheet.CFrame = S.face(T + UP * 0.1, d) * CFrame.Angles(st.fall * math.pi / 2, 0, 0) * CFrame.new(0, 2.3, 0)
			else
				local w = math.sin(t * 40) * st.wob
				sheet.CFrame = S.face(top, d) * CFrame.Angles(w, 0, 0) * CFrame.new(0, -2.5, 0)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = -7 * (1 - S.ease.back(a))
		end)
		S.say(G.pos(u) + UP * 4, "SILENZIO IN QUINTA!", cG, 0.9)
		S.show("label", P + UP * 8, { tx = "EFFETTI SPECIALI DAL VIVO", c = cG, size = 0.8 })
		S.warn(P, 4, 0.8, c)
		S.anim(0.8, function(a)
			st.speed = 1 + 24 * a
		end)
		S.say(drum, "FRRRRR...", WOOD, 0.8)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FIUUUU!", c = Color3.fromRGB(220, 240, 255), size = 1.1 })
				S.show("smoke", P - d * 1.5, { c = Color3.fromRGB(235, 240, 250), n = 5 })
				-- il vento soffia dalla macchina verso la lastra
				S.hit(u, P - d * 1.6, 4.4, 4 * k, { knock = 24, fx = item.fx, bag = bag })
				S.warn(T - d * 1.8, 4.6, 0.9, c)
				st.wob = 0.06
				S.say(sheet, "E ORA... IL TUONO!", TIN, 0.8)
			end },
			{ 1.25, function()
				st.wob = 0.15
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				st.wob = 0.3
				S.show("label", T + UP * 8, { tx = "TRRROOOM!", c = c, size = 1.4 })
				S.show("ring", T - d * 1.8 + UP * 2, { c = TIN, r = 5, n = 3, dur = 0.5 })
				S.shake(T, 0.8)
				S.hit(u, T - d * 1.8, 4.6, 7 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(T - d * 2.6, 3, 0.65, c)
			end },
			{ 2.2, function()
				st.wob = 0
				S.say(sheet, "OPS... SI SGANCIA!", TIN, 0.6)
				S.anim(0.25, function(a)
					st.fall = math.max(0.01, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.fx("thud", { pos = T - d * 2.6, r = 3 })
					S.show("label", T - d * 2.6 + UP * 6, { tx = "BOOONG!", c = TIN, size = 1.3 })
					S.hit(u, T - d * 2.6, 3, 4 * k, { knock = 6, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.9, function()
				S.fade(sheet, 0.4)
				S.fade(beam, 0.4)
				S.fade(drum, 0.4)
				S.fade(base, 0.4)
				S.fade(crank, 0.4)
				for i = 1, 2 do
					S.fade(posts[i], 0.4)
					S.fade(slats[i], 0.4)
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
			G.after(0.15, function()
				act(ps, item)
			end, "pass_backstage")
		end,
	}
end
