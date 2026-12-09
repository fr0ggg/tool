-- LENTIGGINI (stella K, shoot): la pioggia di lentiggini a ventaglio resta. Al primo colpo e poi ogni quattro
-- sopra il nemico spunta un SOLE sorridente pieno di lentiggini: "BACI DEL SOLE!". Sei puntini color pesca
-- si accendono per terra attorno al nemico (il cerchio e' l'avviso) e corrono a spirale fino ai suoi piedi:
-- "PIC PIC PIC!". Poi il sole fa l'occhiolino e gli manda la lentiggine piu' grossa di tutte: "MUA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 200, 60)
	local RAY = Color3.fromRGB(255, 160, 40)
	local DARK = Color3.fromRGB(60, 40, 30)

	local function sunKiss(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cF = item.colors[1] or Color3.fromRGB(150, 90, 50)
		local cP = item.colors[2] or Color3.fromRGB(255, 190, 150)
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(P, G.pos(u))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = P + UP * 13 + d * 2
		local L = 3.2
		local st = { grow = 0.1, wink = 1, spiral = 0, R = 6.5 }
		local sun = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = SUN, neon = true, life = L })
		local rays = {}
		for i = 1, 8 do
			rays[i] = S.part({ size = Vector3.new(0.5, 0.5, 2), color = RAY, neon = true, life = L })
		end
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = DARK, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = DARK, life = L })
		local spots = {}
		for i = 1, 3 do
			spots[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = cF, life = L })
		end
		local dots = {}
		for i = 1, 6 do
			dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = cP, neon = true, life = 1.7 })
		end
		S.loop(function(dt, t)
			if not sun.Parent then
				return false
			end
			local g = st.grow
			local r = 2 * g
			sun.Size = Vector3.new(4, 4, 4) * g
			sun.CFrame = CFrame.new(C + UP * math.sin(t * 3) * 0.3)
			local sp = sun.Position
			for i = 1, 8 do
				local a = i * math.pi / 4 + t * 1.5
				local o = (side * math.cos(a) + UP * math.sin(a)) * (r + 1.2 * g)
				rays[i].Size = Vector3.new(0.5, 0.5, 2) * g
				rays[i].CFrame = CFrame.lookAt(sp + o, sp + o * 2)
			end
			local f = sp + d * r * 0.85
			eyeL.CFrame = CFrame.new(f + side * 0.7 * g + UP * 0.5 * g)
			eyeR.Size = Vector3.new(0.6, 0.6 * st.wink + 0.1, 0.6)
			eyeR.CFrame = CFrame.new(f - side * 0.7 * g + UP * 0.5 * g)
			spots[1].CFrame = CFrame.new(f + side * 1.1 * g - UP * 0.2 * g)
			spots[2].CFrame = CFrame.new(f - side * 1.1 * g - UP * 0.2 * g)
			spots[3].CFrame = CFrame.new(f - side * 1.4 * g - UP * 0.05 * g)
			if st.spiral < 1 then
				for i = 1, 6 do
					if dots[i].Parent then
						local a = i * math.pi / 3 + st.spiral * 4
						local rr = st.R * (1 - st.spiral)
						dots[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * rr + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end
			end
			return t < L - 0.05
		end, L)
		S.anim(0.4, function(a)
			st.grow = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.say(C + UP * 3, "BACI DEL SOLE!", SUN, 0.9)
		S.warn(P, st.R, 1, c)
		S.seq({
			{ 1.0, function()
				S.anim(0.45, function(a)
					st.spiral = S.ease.inOut(a)
				end)
			end },
			{ 1.45, function()
				st.spiral = 1
				for i = 1, 6 do
					S.fade(dots[i], 0.2)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PIC PIC PIC!", c = cF, size = 1 })
				S.show("props", P + UP, { c = cP, n = 8, mode = "ball", dur = 0.6 })
				S.hit(u, P, 3.6, 5 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 1.6, function()
				st.wink = 0
				S.say(sun, "MUA!", RAY, 0.7)
				S.warn(P, 3.2, 0.7, RAY)
			end },
			{ 2.0, function()
				local big = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cF, cf = CFrame.new(C), life = 1.2 })
				S.fly(big, C, P + UP * 1.3, 0.3, 1, function()
					S.fade(big, 0.3)
					if not u.alive then
						return
					end
					S.fx("pop", { c = cP, pos = P + UP, r = 3.5 })
					S.show("sparkle", P + UP * 2, { c = SUN, n = 10 })
					S.hit(u, P, 3.2, 6 * k, { knock = 18, up = 10, fx = item.fx, bag = w })
				end)
			end },
			{ 2.4, function()
				st.wink = 1
			end },
			{ 2.7, function()
				S.fade(sun, 0.4)
				S.fade(eyeL, 0.3)
				S.fade(eyeR, 0.3)
				for i = 1, 8 do
					S.fade(rays[i], 0.3)
				end
				for i = 1, 3 do
					S.fade(spots[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.15, function()
				sunKiss(ps, item, w)
			end, "lentiggini")
		end,
	}
end
