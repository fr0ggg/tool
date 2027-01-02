-- CANARINO (stella H, shoot): le note che stordiscono partono come sempre. Al primo colpo e poi ogni
-- quattro, sopra il nemico si alzano due pali con un filo teso e cinque canarini ci si posano in fila:
-- e' il CORO SUL FILO. Uno alla volta gonfiano il petto e cantano "DO RE MI FA SOL", e ogni nota cade
-- giu' nel suo cerchietto. Poi "CIIIIP!" tutti insieme: il filo vibra e stordisce chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local ORANGE = Color3.fromRGB(250, 150, 40)
	local WOOD = Color3.fromRGB(120, 85, 50)
	local NOTES = { "DO", "RE", "MI", "FA", "SOL" }
	local H = 6.5

	local function choir(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YELLOW)
		local body = item.colors[1] or YELLOW
		local beakC = item.colors[2] or ORANGE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- i due pali e il filo
		local poles = {}
		for i = 1, 2 do
			local base = P + side * (i == 1 and -6 or 6)
			poles[i] = S.part({ size = Vector3.new(0.4, H, 0.4), color = WOOD, mat = "Wood", life = 3.2, cf = CFrame.new(base - UP * H / 2) })
			local p = poles[i]
			S.anim(0.3, function(a)
				if p.Parent then
					p.CFrame = CFrame.new(base + UP * (H / 2) * (2 * a - 1))
				end
			end)
		end
		local wire = S.part({ size = Vector3.new(12, 0.1, 0.1), color = Color3.fromRGB(40, 40, 40), life = 3.2, cf = S.face(P + UP * H, d) })
		-- cinque canarini (pancia + becco) che volano dalla tua spalla al filo
		local birds = {}
		for i = 1, 5 do
			local spot = P + side * ((i - 3) * 2) + UP * (H + 0.5)
			local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = body, life = 3.4 })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.25, 0.4), color = beakC, life = 3.4 })
			birds[i] = { b = b, beak = beak, spot = spot }
			S.fly(b, u.root.Position + UP * 2, spot, 0.35 + i * 0.05, 3, function()
				if beak.Parent then
					beak.CFrame = CFrame.lookAt(spot - d * 0.5, spot - d * 2)
				end
			end)
		end
		S.say(u.model, "CIP CIP!", c, 0.7)
		-- ognuno canta la sua nota: cerchietto, poi la nota cade
		for i = 1, 5 do
			local st = birds[i]
			local G0 = S.ground(st.spot)
			G.after(0.35 + (i - 1) * 0.18, function()
				if u.alive then
					S.warn(G0, 1.8, 0.6, c)
				end
			end, "canarino avviso")
			G.after(0.95 + (i - 1) * 0.18, function()
				if not (u.alive and st.b.Parent) then
					return
				end
				S.anim(0.25, function(a)
					if st.b.Parent then
						st.b.Size = Vector3.new(0.9, 0.9, 0.9) * (1 + 0.6 * math.sin(a * math.pi))
					end
				end)
				S.show("label", st.spot + UP * 1.5, { tx = NOTES[i], c = c, size = 0.6 })
				S.show("glyphs", st.spot, { tx = "♪", c = c, n = 2 })
				S.hit(u, G0, 1.8, 3 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = w })
			end, "canarino nota")
		end
		-- il coro finale: avviso lungo il filo, poi CIIIIP
		G.after(1.65, function()
			if not u.alive then
				return
			end
			for i = 1, 5 do
				S.warn(S.ground(birds[i].spot), 1.8, 0.6, Color3.new(1, 1, 1))
			end
		end, "canarino coro")
		G.after(2.25, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * (H + 3), { tx = "CIIIIP!", c = c, size = 1.4 })
			S.show("ring", P + UP * H, { c = c, r = 8, dur = 0.5 })
			S.anim(0.4, function(a)
				if wire.Parent then
					wire.CFrame = S.face(P + UP * (H + math.sin(a * 30) * 0.3 * (1 - a)), d)
				end
			end)
			S.line(u, P - side * 5 + UP * 2.5, P + side * 5 + UP * 2.5, 1.8, 5 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = w })
			for i = 1, 5 do
				local st = birds[i]
				if st.b.Parent then
					S.fly(st.b, st.spot, st.spot + UP * 12 + side * (i - 3) * 3, 0.6, 2)
					S.fade(st.b, 0.6)
					S.remove(st.beak, 0.1)
				end
			end
			S.fade(wire, 0.5)
			S.fade(poles[1], 0.5)
			S.fade(poles[2], 0.5)
		end, "canarino finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			choir(ps, item, w)
		end,
	}
end
