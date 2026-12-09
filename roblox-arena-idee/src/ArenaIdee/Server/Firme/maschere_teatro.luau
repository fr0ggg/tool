-- MASCHERE DEL TEATRO (stella M, aura): tu ti curi e i nemici si disperano, come sempre. In piu' sopra il
-- nemico si appendono le due maschere, una d'oro che ride e una d'argento che piange. Quella triste
-- singhiozza "SNIF... SNIF..." e gli piove addosso a gocce (il cerchio e' l'avviso); quella allegra ride
-- cosi' forte, "AH AH AH!", che le sue risate volano da te come note e ti curano. Alla fine la maschera
-- triste fa il broncio piu' grande di tutti: "BUAAAH!", e gli rovescia addosso un LACRIMONE enorme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAR = Color3.fromRGB(110, 180, 255)
	local DARK = Color3.fromRGB(40, 30, 30)

	local function mask(color, L)
		local face = S.part({ shape = "Ball", size = Vector3.new(0.8, 3, 2.6), color = color, mat = "Metal", life = L })
		local eyeL = S.part({ size = Vector3.new(0.3, 0.35, 0.6), color = DARK, life = L })
		local eyeR = S.part({ size = Vector3.new(0.3, 0.35, 0.6), color = DARK, life = L })
		local mouth = S.part({ size = Vector3.new(0.3, 0.3, 1.2), color = DARK, life = L })
		return { face = face, eyeL = eyeL, eyeR = eyeR, mouth = mouth }
	end

	local function place(m, cf, smile)
		m.face.CFrame = cf
		m.eyeL.CFrame = cf * CFrame.new(0.35, 0.45, -0.55) * CFrame.Angles(smile * 0.4, 0, 0)
		m.eyeR.CFrame = cf * CFrame.new(0.35, 0.45, 0.55) * CFrame.Angles(-smile * 0.4, 0, 0)
		m.mouth.CFrame = cf * CFrame.new(0.35, -0.65, 0) * CFrame.Angles(0, 0, 0) * CFrame.new(0, -smile * 0.1, 0)
		m.mouth.Size = Vector3.new(0.3, 0.3 + math.abs(smile) * 0.3, 1.2)
	end

	local function play(ps, item)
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
		local cGold = item.colors[1] or Color3.fromRGB(240, 190, 50)
		local cSil = item.colors[2] or Color3.fromRGB(200, 205, 215)
		local c = G.fxColor(item.fx, TEAR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local happy = mask(cGold, L)
		local sad = mask(cSil, L)
		local st = { sob = 0, laugh = 0, big = 0 }
		S.loop(function(dt, t)
			if not happy.face.Parent then
				return false
			end
			local base = CFrame.lookAt(P + UP * 7.5, P + UP * 7.5 - d) * CFrame.Angles(0, math.pi / 2, 0)
			place(happy, base * CFrame.new(0, math.sin(t * 22) * 0.3 * st.laugh, -2.2) * CFrame.Angles(math.sin(t * 22) * 0.15 * st.laugh, 0, 0), 1)
			place(sad, base * CFrame.new(0, -st.big * 0.5, 2.2) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.1 * st.sob), -1)
			return true
		end, L)
		S.fx("spawn", { c = cGold, pos = P + UP * 7.5, r = 3 })
		S.show("sparkle", P + UP * 7.5, { c = cGold, n = 6 })
		-- la maschera triste piange a gocce
		G.after(0.3, function()
			st.sob = 1
			S.say(sad.face, "SNIF... SNIF...", TEAR, 0.9)
			S.warn(P, 3.5, 1.6, c)
		end, "maschere snif")
		for j = 0, 2 do
			G.after(1.1 + j * 0.3, function()
				if not u.alive then
					return
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 1, 0.7), color = TEAR, transp = 0.2, life = 0.6 })
				local from = sad.face.Position + UP * -1
				S.fly(drop, from, P + UP * 0.5 + side * (j - 1) * 1.2, 0.25, 0, function()
					S.fx("pop", { c = TEAR, pos = P, r = 2 })
					S.hit(u, P, 3.5, 3 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = bag })
					S.remove(drop)
				end)
			end, "maschere goccia")
		end
		-- la maschera allegra ride e le risate ti curano
		G.after(1.3, function()
			st.laugh = 1
			S.say(happy.face, "AH AH AH!", cGold, 0.9)
			for j = 1, 3 do
				G.after(j * 0.2, function()
					if not (u.alive and happy.face.Parent) then
						return
					end
					local note = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cGold, neon = true, life = 1 })
					S.fly(note, happy.face.Position, G.pos(u) + UP * 2, 0.5, 3, function()
						if u.alive then
							G.heal(u, 3 * math.min(k, 1.5), u)
							S.show("glyphs", u, { tx = "♪", c = cGold, n = 2 })
						end
						S.remove(note)
					end)
				end, "maschere nota")
			end
		end, "maschere ride")
		-- finale: il lacrimone
		G.after(2.2, function()
			if not u.alive then
				return
			end
			st.laugh = 0
			st.big = 1
			local Q = S.ground(e.alive and G.pos(e) or P)
			S.say(sad.face, "BUAAAH!", TEAR, 0.8)
			S.warn(Q, 4, 0.7, c)
			local tear = S.part({ shape = "Ball", size = Vector3.new(2.6, 3.4, 2.6), color = TEAR, transp = 0.25, mat = "Glass", life = 1.5 })
			S.anim(0.7, function(a)
				if tear.Parent then
					tear.CFrame = CFrame.new(sad.face.Position + UP * (-1.5 - a * 0.5))
					tear.Size = Vector3.new(2.6, 3.4, 2.6) * (0.3 + a * 0.7)
				end
			end, function()
				S.fly(tear, tear.Position, Q + UP * 1.5, 0.2, 0, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "PLOFF!", c = TEAR, size = 1.3 })
					S.fx("geyser", { c = TEAR, pos = Q, r = 4 })
					S.hit(u, Q, 4, 9 * k, { knock = 16, slow = 2.5, stun = 0.4, fx = item.fx, bag = bag })
					S.remove(tear)
				end)
			end)
		end, "maschere lacrimone")
		G.after(3.3, function()
			for _, m in ipairs({ happy, sad }) do
				for _, p in pairs(m) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
			end
		end, "maschere via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				play(ps, item)
			end, "maschere teatro")
		end,
	}
end
