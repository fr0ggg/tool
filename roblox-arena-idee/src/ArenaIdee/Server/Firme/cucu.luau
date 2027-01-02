-- OROLOGIO A CUCU (stella H, summon): l'uccellino vola e becca come sempre. Ogni tanto pero' torna a casa:
-- davanti al nemico spunta da terra la sua casetta-orologio di legno, le pigne dei pesi scendono, a terra
-- si accende la striscia e l'anta si apre. Un uccellino di legno schizza fuori su una molla a fisarmonica:
-- "CU-CU'!" tre volte, ogni volta piu' lungo, beccando lungo la striscia. Poi "DONG!" e la casetta sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 75, 40)
	local DARK = Color3.fromRGB(70, 40, 20)
	local CREAM = Color3.fromRGB(245, 235, 210)

	local function clock(me, t, rec)
		if me.cucu or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.cucu = true
		S.hold(me, 3)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(250, 210, 60))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local C = P - d * 7
		local st = { y = -4.5, w = 0, out = 0 }
		local body = S.part({ size = Vector3.new(3, 4, 1.6), color = cW, mat = "Wood", life = 3.2 })
		local roofL = S.part({ size = Vector3.new(2.4, 0.3, 2), color = DARK, mat = "Wood", life = 3.2 })
		local roofR = S.part({ size = Vector3.new(2.4, 0.3, 2), color = DARK, mat = "Wood", life = 3.2 })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.5, 1.5), color = CREAM, life = 3.2 })
		local cones, chains = {}, {}
		for i = 1, 2 do
			cones[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 1.2, 0.7), color = DARK, mat = "Wood", life = 3.2 })
			chains[i] = S.part({ size = Vector3.new(0.1, 1, 0.1), color = Color3.fromRGB(200, 170, 60), mat = "Metal", life = 3.2 })
		end
		local springs = {}
		for i = 1, 4 do
			springs[i] = S.part({ size = Vector3.new(0.9, 0.12, 0.12), color = Color3.fromRGB(180, 180, 190), mat = "Metal", transp = 1, life = 3.2 })
		end
		local bird = S.model(item, { height = 1.4 })
		S.remove(bird, 3.2)
		local door = S.lid(body, { size = Vector3.new(1.1, 1.2, 0.15), pos = Vector3.new(0, -0.4, -0.85), hinge = Vector3.new(-0.55, 0, 0), axis = "y", color = DARK })
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local cf = S.face(C + UP * (st.y + 2), d)
			body.CFrame = cf
			roofL.CFrame = cf * CFrame.new(-0.85, 2.4, 0) * CFrame.Angles(0, 0, 0.6)
			roofR.CFrame = cf * CFrame.new(0.85, 2.4, 0) * CFrame.Angles(0, 0, -0.6)
			face.CFrame = cf * CFrame.new(0, 1, -0.82) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 2 do
				local drop = 1 + st.w * (i == 1 and 1.5 or 0.8)
				chains[i].Size = Vector3.new(0.1, drop, 0.1)
				chains[i].CFrame = cf * CFrame.new((i - 1.5) * 1.6, -2 - drop / 2, 0)
				cones[i].CFrame = cf * CFrame.new((i - 1.5) * 1.6, -2.4 - drop, 0)
			end
			-- la molla a fisarmonica e l'uccellino in punta
			local mouth = (cf * CFrame.new(0, -0.4, -0.9)).Position
			local L = 0.3 + st.out
			for i = 1, 4 do
				local p = mouth + d * (L * (i - 0.5) / 4)
				springs[i].Transparency = (st.out > 0.1) and 0 or 1
				springs[i].CFrame = S.face(p, d) * CFrame.Angles(0, (i % 2 == 0) and 0.8 or -0.8, 0)
			end
			if bird.Parent then
				S.place(bird, S.face(mouth + d * L - UP * 0.5, d))
			end
			return true
		end, 3.2)
		local hp = G.pos(me)
		S.say(me.model, "TORNO A CASA!", c, 0.8)
		S.anim(0.4, function(a)
			if me.alive then
				me.pos = hp:Lerp(C + UP * 5, a)
				me.facing = d
			end
		end)
		S.anim(0.3, function(a)
			st.y = -4.5 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.3, function()
				S.anim(0.4, function(a)
					st.w = a
				end)
				local strip = S.part({ size = Vector3.new(2.6, 0.1, 9.4), cf = S.face(C + d * 4.7 + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 1.9 })
				S.remove(strip, 1.9)
				S.warn(P, 2.6, 0.7, c)
			end },
			{ 0.7, function()
				door:open(0.2, 100)
			end },
		})
		-- tre CU-CU', ogni volta la molla va piu' lontano
		for n = 1, 3 do
			S.seq({ { 0.5 + n * 0.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local L = 3 + n * 2.2
				local mouth = C + UP * 1.6
				S.show("label", mouth + UP * 3, { tx = "CU-CU'!", c = c, size = 0.7 + n * 0.15 })
				S.anim(0.12, function(a)
					st.out = L * a
				end, function()
					S.sweep(me, mouth, mouth + d * (L + 0.5), 1.5, 4 * k, { knock = 6 + n * 6, fx = item.fx, bag = rec }, {})
					S.anim(0.2, function(a)
						st.out = L * (1 - a)
					end)
				end)
			end } })
		end
		S.seq({
			{ 2.4, function()
				S.show("label", C + UP * 6, { tx = "DONG!", c = CREAM, size = 1.1 })
				S.show("ring", C + UP * 2, { c = c, r = 5 })
				door:close(0.15)
				S.anim(0.4, function(a)
					st.y = -4.6 * a * a
				end)
			end },
			{ 2.9, function()
				me.cucu = nil
				S.release(me)
				S.fx("poof", { pos = C, r = 3, c = cW })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 1,
				next = G.now() + 0.8,
				fn = function(me, t)
					return clock(me, t, rec)
				end,
			}
		end,
	}
end
