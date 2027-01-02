-- BACCHETTA D'OSSO (stella J, shoot): i dardi verdi che rubano vita partono come sempre. Al primo colpo e
-- poi ogni quarto la bacchetta lancia un ossone che gira in aria e cade dietro al nemico ("TOC!"). Dal
-- nulla salta fuori un cagnolino fantasma verde e trasparente: "BAU BAU!". Corre dritto all'osso lungo la
-- striscia accesa, travolgendo chi c'e' in mezzo (e la vita rubata torna a te), lo addenta ("GNAM!"),
-- scodinzola tutto contento e te lo riporta prima di svanire.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(120, 255, 150)
	local BONE = Color3.fromRGB(245, 240, 220)
	local EYE = Color3.fromRGB(20, 40, 25)

	local function fetch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.dogBusy = G.now() + 2.6
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GHOST)
		local bone = item.colors[1] or BONE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u)) + d * 2
		local Bp = P + d * 4
		-- l'ossone: un bastoncino con due palline per parte (pezzi mossi a mano)
		local bone_parts = { S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.5, 0.5), color = bone, life = 2.6 }) }
		local KNOBS = { Vector3.new(-1.1, 0, 0.3), Vector3.new(-1.1, 0, -0.3), Vector3.new(1.1, 0, 0.3), Vector3.new(1.1, 0, -0.3) }
		for i = 1, 4 do
			bone_parts[i + 1] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = bone, life = 2.6 })
		end
		local function putBone(cf)
			if not bone_parts[1].Parent then
				return
			end
			bone_parts[1].CFrame = cf
			for i = 1, 4 do
				bone_parts[i + 1].CFrame = cf * CFrame.new(KNOBS[i])
			end
		end
		local b0 = u.root.Position + UP * 2
		S.anim(0.5, function(a)
			local p = b0:Lerp(Bp + UP * 0.4, a) + UP * (24 * a * (1 - a))
			putBone(CFrame.new(p) * CFrame.Angles(0, a * 6, a * 9))
		end)
		S.say(u.model, "VAI, PRENDI!", c, 0.7)
		local len = (Bp - A).Magnitude
		S.part({ size = Vector3.new(3, 0.1, len), cf = S.face((A + Bp) / 2 + UP * 0.08, d), color = c, neon = true, transp = 0.6, life = 1.2 })
		S.warn(P, 3, 0.8, c)
		-- il cagnolino fantasma
		local dog = {
			S.part({ size = Vector3.new(1.3, 1.1, 2.1), color = c, neon = true, transp = 0.35, life = 2.6 }),
			S.part({ size = Vector3.new(1.1, 1, 1.1), color = c, neon = true, transp = 0.35, life = 2.6 }),
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.6, 0.5), color = c, neon = true, transp = 0.35, life = 2.6 }),
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.6, 0.5), color = c, neon = true, transp = 0.35, life = 2.6 }),
			S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, transp = 0.35, life = 2.6 }),
			S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = EYE, life = 2.6 }),
			S.part({ shape = "Ball", size = Vector3.new(0.25, 0.25, 0.25), color = EYE, life = 2.6 }),
		}
		local st = { pos = A + UP * 1.2, face = d, show = false, carry = false }
		for i = 1, #dog do
			dog[i].Transparency = 1
		end
		S.loop(function(dt, tt)
			if not dog[1].Parent then
				return false
			end
			if not st.show then
				return true
			end
			local cf = S.face(st.pos + UP * math.abs(math.sin(tt * 14)) * 0.3, st.face)
			dog[1].CFrame = cf
			dog[2].CFrame = cf * CFrame.new(0, 0.6, -1.3)
			dog[3].CFrame = cf * CFrame.new(-0.35, 1.3, -1.2)
			dog[4].CFrame = cf * CFrame.new(0.35, 1.3, -1.2)
			dog[5].CFrame = cf * CFrame.new(0, 0.6, 1.2) * CFrame.Angles(0.6, math.sin(tt * 25) * 0.8, 0)
			dog[6].CFrame = cf * CFrame.new(-0.28, 0.8, -1.85)
			dog[7].CFrame = cf * CFrame.new(0.28, 0.8, -1.85)
			if st.carry then
				putBone(cf * CFrame.new(0, 0.3, -2.2))
			end
			return true
		end, 2.6)
		S.seq({
			{ 0.5, function()
				S.show("label", Bp + UP * 3, { tx = "TOC!", c = bone, size = 0.8 })
				st.show = true
				for i = 1, #dog do
					dog[i].Transparency = (i >= 6) and 0 or 0.35
				end
				S.show("smoke", A + UP, { c = c, n = 4 })
				S.say(dog[2], "BAU BAU!", c, 0.6)
			end },
			-- la corsa verso l'osso
			{ 0.85, function()
				if not u.alive then
					return
				end
				local from = st.pos
				local to = Bp + UP * 1.2
				local seen, last = {}, from
				S.anim(0.35, function(a)
					st.pos = from:Lerp(to, a)
					if u.alive then
						local hit = S.sweep(u, last, st.pos, 2.3, 7 * k, { knock = 22, up = 8, fx = item.fx, bag = w }, seen)
						for j = 1, #hit do
							G.heal(u, 2 * k, u)
							S.show("beamto", hit[j], { c = c, from = G.pos(u) })
						end
					end
					last = st.pos
				end, function()
					st.carry = true
					S.show("label", to + UP * 3, { tx = "GNAM!", c = c, size = 1 })
				end)
			end },
			-- te lo riporta, poi svanisce
			{ 1.6, function()
				if not (u.alive and u.root) then
					return
				end
				local from = st.pos
				st.face = -d
				S.anim(0.6, function(a)
					if u.root then
						st.pos = from:Lerp(u.root.Position - UP * 1.5 + d * 2.5, a)
					end
				end, function()
					S.show("glyphs", st.pos + UP, { tx = "<3", c = c, n = 4, mode = "rise" })
					for i = 1, #dog do
						S.fade(dog[i], 0.3)
					end
					for i = 1, #bone_parts do
						S.fade(bone_parts[i], 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.dogBusy or 0) then
				return
			end
			fetch(ps, item, w)
		end,
	}
end
