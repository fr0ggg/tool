-- OCCHI DOLCI (stella O, buff): i colpi che ti ridanno vita restano. In piu' davanti alla tua faccia
-- spuntano due OCCHIONI lucidi che tremolano, "PER FAVOREEE...?", e sbattono le ciglia. Un ponte di
-- scintille rosa arriva al nemico e sopra la sua testa si gonfia un CUORE-PALLONCINO, sempre piu' grande:
-- "AWWW!" (il cerchio e' l'avviso). Quando non ce la fa piu' scoppia, "SMACK!", lo lascia incantato e i
-- cuoricini volano indietro fino a te e ti curano. Tu fai l'occhiolino: "GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 170)
	local BROWN = Color3.fromRGB(110, 70, 40)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function eyes(ps, item)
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
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, PINK)
		local L = 3.2
		local ey, pu, gl, lash = {}, {}, {}, {}
		for i = 1, 2 do
			ey[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = WHITE, life = L })
			pu[i] = S.part({ shape = "Ball", size = Vector3.new(1.05, 1.05, 1.05), color = cB, life = L })
			gl[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = WHITE, neon = true, life = L })
			lash[i] = S.part({ size = Vector3.new(1.5, 0.15, 0.3), color = Color3.fromRGB(30, 20, 20), life = L })
		end
		local heart = {}
		for i = 1, 3 do
			heart[i] = S.part({ shape = (i < 3) and "Ball" or "Wedge", size = Vector3.new(1, 1, 1), color = c, mat = "SmoothPlastic", transp = 1, life = L })
		end
		local P = S.ground(G.pos(e))
		-- st.blink = ciglia (0 aperte, 1 chiuse), st.hs = grandezza del cuore
		local st = { blink = 0, hs = 0, on = true, popped = false }
		S.loop(function(dt, t)
			if not (st.on and u.alive and u.root and ey[1].Parent) then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 2.2, -2.2)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local wob = math.sin(t * 25 + i) * 0.05
				local base = cf * CFrame.new(s * 0.85 + wob, 0, 0)
				ey[i].CFrame = base
				pu[i].CFrame = base * CFrame.new(0, -0.1, -0.35)
				gl[i].CFrame = base * CFrame.new(0.2 * s, 0.2, -0.85)
				lash[i].CFrame = base * CFrame.new(0, 0.75 - 0.75 * st.blink, -0.5) * CFrame.Angles(0, 0, -0.25 * s)
			end
			if not st.popped and e.alive then
				local top = G.pos(e) + UP * (4.5 + st.hs)
				local s = math.max(0.05, st.hs) * (1 + math.sin(t * 12) * 0.05)
				heart[1].Size = Vector3.new(1.2, 1.2, 1.2) * s
				heart[2].Size = heart[1].Size
				heart[3].Size = Vector3.new(0.9, 1.2, 1.2) * s
				heart[1].CFrame = CFrame.new(top + Vector3.new(-0.42 * s, 0.3 * s, 0))
				heart[2].CFrame = CFrame.new(top + Vector3.new(0.42 * s, 0.3 * s, 0))
				heart[3].CFrame = CFrame.new(top - UP * 0.35 * s) * CFrame.Angles(math.pi, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return t < L
		end, L)
		S.say(u.model, "PER FAVOREEE...?", c, 0.8)
		local function blink(at)
			G.after(at, function()
				S.anim(0.16, function(a)
					st.blink = math.sin(a * math.pi)
				end)
			end, "occhi dolci ciglia")
		end
		blink(0.3)
		blink(0.55)
		G.after(0.45, function()
			if not (u.alive and e.alive) then
				return
			end
			P = S.ground(G.pos(e))
			S.show("beamto", P + UP * 4, { c = c, from = G.pos(u) + UP * 2 })
			S.show("sparkle", P + UP * 4, { c = c, n = 8 })
			for i = 1, 3 do
				heart[i].Transparency = 0
			end
			S.warn(P, 4, 1.05, c)
			S.anim(1.0, function(a)
				st.hs = 0.4 + 1.8 * a
			end)
			S.say(P + UP * 9, "AWWW!", c, 0.8)
		end, "occhi dolci cuore")
		G.after(1.5, function()
			if not u.alive then
				return
			end
			st.popped = true
			for i = 1, 3 do
				S.fade(heart[i], 0.1)
			end
			S.show("label", P + UP * 8, { tx = "SMACK!", c = c, size = 1.4 })
			S.show("confetti", P + UP * 6, { c = c, c2 = WHITE, n = 12 })
			local _, list = S.hit(u, P, 4, 8 * k, { knock = 6, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "charm", 1.2, 1, u)
			end
			-- i cuoricini tornano da te e ti curano
			for i = 1, 3 do
				local h = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 1.2 })
				local from = P + UP * 5 + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.5
				S.fly(h, from, G.pos(u) + UP * 2, 0.6 + i * 0.08, 4, function()
					S.fade(h, 0.1)
				end)
			end
			if #list > 0 then
				G.after(0.7, function()
					if u.alive then
						G.heal(u, 6 * math.min(k, 1.5), u)
						S.fx("heal", { amt = 6, pos = G.pos(u) })
					end
				end, "occhi dolci cura")
			end
		end, "occhi dolci smack")
		G.after(2.3, function()
			blink(0)
			S.say(u.model, "GRAZIE!", c, 0.6)
			for i = 1, 2 do
				S.fade(ey[i], 0.4)
				S.fade(pu[i], 0.4)
				S.fade(gl[i], 0.4)
				S.fade(lash[i], 0.4)
			end
		end, "occhi dolci fine")
		G.after(L, function()
			st.on = false
		end, "occhi dolci stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			eyes(ps, item)
		end,
	}
end
