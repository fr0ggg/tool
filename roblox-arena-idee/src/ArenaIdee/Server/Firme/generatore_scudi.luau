-- GENERATORE DI SCUDI (stella T, shield): la cupola d'energia che copre tutta la squadra resta. In piu' un
-- generatore su quattro rotelle ti scende accanto e corre fino al nemico; la lancetta del suo quadrante sale,
-- "CARICA...", e finisce nel rosso: "TROPPA ENERGIA!". Una cupola gli si gonfia attorno come un palloncino di
-- luce (il cerchio e' l'avviso) e lo spinge fuori, "BOING!"; poi scoppia in bollicine che gli piovono addosso,
-- "POP!", e la lancetta torna sul verde: "TUTTO OK".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(190, 195, 205)
	local CYAN = Color3.fromRGB(70, 230, 255)
	local RED = Color3.fromRGB(255, 70, 60)
	local GREEN = Color3.fromRGB(90, 230, 110)
	local DARK = Color3.fromRGB(40, 40, 48)

	local function overload(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cC = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local A = O + side * 3
		local B = P - d * 3
		local gen = S.prop("tech", "generator", { cS, cC }, 2.6)
		S.remove(gen, L)
		local wheels = {}
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = DARK, life = L })
		end
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = Color3.fromRGB(250, 250, 240), life = L })
		local needle = S.part({ size = Vector3.new(0.12, 0.7, 0.1), color = GREEN, neon = true, life = L })
		local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cC, neon = true, transp = 1, life = L })
		-- go = quanto ha corso, ndl = lancetta (0 verde .. 1 rosso), dr = raggio cupola, shk = tremarella
		local st = { go = 0, ndl = 0, dr = 0, shk = 0, roll = 0 }
		S.loop(function(dt, t)
			if not (dial.Parent and gen.Parent) then
				return false
			end
			st.roll = st.roll + dt * 12 * (st.go < 1 and 1 or 0)
			local pos = A:Lerp(B, S.ease.inOut(st.go)) + side * math.sin(t * 40) * 0.08 * st.shk
			local F = S.face(pos, d)
			S.place(gen, F)
			for i = 1, 4 do
				local sx = (i <= 2) and 1 or -1
				local sz = (i % 2 == 1) and 1 or -1
				wheels[i].CFrame = F * CFrame.new(sx * 1.2, 0.5, sz * 0.9) * CFrame.Angles(st.roll, 0, 0)
			end
			local face = F * CFrame.new(0, 2.2, -1.25)
			dial.CFrame = face * CFrame.Angles(0, math.pi / 2, 0)
			local ang = (-60 + 120 * st.ndl) * math.pi / 180
			needle.CFrame = face * CFrame.new(0, 0, -0.1) * CFrame.Angles(0, 0, -ang) * CFrame.new(0, 0.3, 0)
			needle.Color = GREEN:Lerp(RED, st.ndl)
			if st.dr > 0.1 then
				local wob = 1 + math.sin(t * 18) * 0.04 * st.shk
				dome.Size = Vector3.new(st.dr * 2 * wob, st.dr * 1.7, st.dr * 2 / wob)
				dome.CFrame = CFrame.new(B + UP * 0.6)
			end
			return u.alive
		end, L)
		S.say(gen, "IN ARRIVO!", cC, 0.6)
		S.anim(0.55, function(a)
			st.go = a
		end)
		S.seq({
			{ 0.55, function()
				S.show("meter", B + UP * 5, { tx = "CARICA", c = cC, dur = 0.7 })
				S.warn(B, 7, 1.0, c)
				S.anim(0.65, function(a)
					st.ndl = a
					st.shk = a
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.say(gen, "TROPPA ENERGIA!", RED, 0.8)
				dome.Transparency = 0.55
				S.anim(0.4, function(a)
					st.dr = 0.5 + 6.5 * S.ease.back(a)
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 8, { tx = "BOING!", c = cC, size = 1.3 })
				S.show("ring", B + UP * 1, { c = cC, r = 7.5 })
				S.hit(u, B, 7, 9 * k, { knock = 34, up = 10, fx = item.fx, bag = bag })
			end },
			{ 1.7, function()
				if not (u.alive and e.alive) then
					return
				end
				st.P2 = S.ground(G.pos(e))
				S.warn(st.P2, 4, 0.85, c)
			end },
			{ 2.15, function()
				S.show("label", B + UP * 7, { tx = "POP!", c = RED, size = 1.1 })
				S.fx("pop", { c = cC, pos = B + UP * 2, r = 5 })
				st.dr = 0
				dome.Transparency = 1
				local T = st.P2 or P
				for i = 1, 6 do
					local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cC, neon = true, transp = 0.3, life = 1.2 })
					local an = i * math.pi / 3
					local land = T + Vector3.new(math.cos(an), 0, math.sin(an)) * 1.8 + UP * 0.5
					S.fly(b, B + UP * 4, land, 0.4, 5, function()
						S.fade(b, 0.2)
					end)
				end
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				local T = st.P2 or P
				S.show("props", T + UP, { mode = "ball", c = cC, n = 6, size = 0.4 })
				S.hit(u, T, 4, 5 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.anim(0.3, function(a)
					st.ndl = 1 - a
					st.shk = 1 - a
				end)
				S.say(gen, "TUTTO OK", GREEN, 0.6)
			end },
			{ 3.05, function()
				S.fade(gen, 0.3)
				for i = 1, 4 do
					S.fade(wheels[i], 0.3)
				end
				S.fade(dial, 0.3)
				S.fade(needle, 0.3)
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
				overload(ps, item)
			end, "generatore_scudi")
		end,
	}
end
