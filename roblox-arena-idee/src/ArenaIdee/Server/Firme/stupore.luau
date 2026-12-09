-- STUPORE (stella K, aura): resti a bocca aperta e chi ti sta attorno resta di stucco con te, come sempre.
-- In piu' sopra la tua testa spuntano due OCCHIONI da cartone animato: "OOOH!", e schizzano fuori su due
-- molle lunghissime fino sopra il nemico (cerchio giallo sotto di lui). Lo guardano dall'alto, "BOING!",
-- gli rimbalzano in testa, risalgono... e al secondo rimbalzo "SDENG!" lo mandano via. Poi tornano a casa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local METAL = Color3.fromRGB(190, 195, 205)
	local N = 7

	local function eyes(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or Color3.fromRGB(255, 220, 60)
		local c = G.fxColor(item.fx, cY)
		local life = 2.9
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local set = {}
			for j = 1, 2 do
				local eye = { white = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = WHITE, life = life }),
					pupil = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = BLACK, life = life }),
					coil = {}, s = (j == 1) and -1 or 1 }
				for i = 1, N do
					eye.coil[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.18, 0.18), color = METAL, mat = "Metal", life = life })
				end
				set[j] = eye
			end
			-- st.ext = quanto sono fuori le molle (0..1), st.y = altezza sopra il nemico
			local st = { ext = 0, y = 6 }
			S.loop(function(dt, t)
				if not set[1].white.Parent or not (u.alive and u.root) then
					return false
				end
				local head = u.root.Position + UP * 3.4
				for j = 1, 2 do
					local eye = set[j]
					local A = head + side * (0.6 * eye.s)
					local B0 = A + d * 0.8 + UP * 0.6
					local B1 = P + UP * st.y + side * (0.95 * eye.s)
					local B = B0:Lerp(B1, st.ext)
					eye.white.CFrame = CFrame.new(B)
					local look = (P + UP * 2.5) - B
					if look.Magnitude < 0.1 then
						look = d
					end
					eye.pupil.CFrame = CFrame.new(B + look.Unit * 0.55)
					-- la molla a zig-zag fra la testa e l'occhio
					local prev = A
					for i = 1, N do
						local q = A:Lerp(B, i / N)
						if i < N then
							q = q + side * (((i % 2 == 0) and 0.35 or -0.35))
						end
						local seg = q - prev
						local L = math.max(0.1, seg.Magnitude)
						eye.coil[i].Size = Vector3.new(L, 0.18, 0.18)
						eye.coil[i].CFrame = CFrame.lookAt((prev + q) / 2, q) * CFrame.Angles(0, math.pi / 2, 0)
						prev = q
					end
				end
				return t < life
			end, life)
			S.say(u.model, "OOOH!", cY, 0.8)
			S.show("glyphs", u, { tx = "!?", c = cY, n = 5, mode = "burst", dur = 0.5 })
			local function bonk(dmg, big)
				S.anim(0.12, function(a)
					st.y = 6 - 2.4 * a
				end, function()
					S.anim(0.25, function(a)
						st.y = 3.6 + (big and 4.4 or 3.4) * S.ease.out(a)
					end)
				end)
				G.after(0.1, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = big and "SDENG!" or "BOING!", c = c, size = big and 1.4 or 1 })
					S.hit(u, P, big and 4 or 3.2, dmg, { knock = big and 28 or 0, up = big and 16 or nil, stun = (not big) and 0.6 or nil, fx = item.fx, bag = bag })
				end, "stupore bonk")
			end
			S.seq({
				{ 0.15, function()
					S.warn(P, 3.2, 0.75, c)
				end },
				{ 0.3, function()
					S.anim(0.45, function(a)
						st.ext = S.ease.back(a)
					end)
				end },
				{ 0.8, function()
					if u.alive then
						bonk(3 * k, false)
					end
				end },
				{ 1.15, function()
					S.warn(P, 4, 0.7, c)
					S.say(set[1].white, "GUARDA LI'!", cY, 0.6)
				end },
				{ 1.75, function()
					if u.alive then
						bonk(6 * k, true)
					end
				end },
				{ 2.2, function()
					S.show("label", G.pos(u) + UP * 7, { tx = "WOW!", c = cY, size = 1.2 })
					S.anim(0.35, function(a)
						st.ext = 1 - a
					end)
				end },
				{ 2.6, function()
					for j = 1, 2 do
						S.fade(set[j].white, 0.25)
						S.fade(set[j].pupil, 0.25)
						for i = 1, N do
							S.fade(set[j].coil[i], 0.25)
						end
					end
				end },
			})
		end, "stupore")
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
