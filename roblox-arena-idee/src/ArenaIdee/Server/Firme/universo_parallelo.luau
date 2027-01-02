-- UNIVERSO PARALLELO (stella L, transform): diventi un'ombra che i colpi attraversano, come sempre. In piu'
-- accanto a te si apre uno specchio lilla e dietro al nemico uno specchio ciano montato a testa in giu'.
-- Il tuo doppio trasparente si tuffa nel primo ("VADO DI LA'!") ed esce dal secondo capovolto: "QUI E'
-- TUTTO AL CONTRARIO!". Cade di testa sul nemico (cerchio d'avviso): "BONK ROVESCIO!". Poi lo specchio si
-- raddrizza con un'onda e il doppio torna a casa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 160, 255)
	local CYAN = Color3.fromRGB(90, 230, 255)
	local FRAME = Color3.fromRGB(70, 60, 110)

	-- specchio: vetro + due montanti + traversa (la traversa in basso se e' capovolto)
	local function mirror(pos, look, c, flip)
		local cf = CFrame.lookAt(pos, pos + look)
		local bar = flip and -3.3 or 3.3
		return {
			S.part({ size = Vector3.new(3.6, 6, 0.15), cf = cf, color = c, neon = true, transp = 0.45, life = 3.2 }),
			S.part({ size = Vector3.new(0.4, 6.8, 0.4), cf = cf * CFrame.new(-2, 0, 0), color = FRAME, life = 3.2 }),
			S.part({ size = Vector3.new(0.4, 6.8, 0.4), cf = cf * CFrame.new(2, 0, 0), color = FRAME, life = 3.2 }),
			S.part({ size = Vector3.new(4.4, 0.6, 0.5), cf = cf * CFrame.new(0, bar, 0), color = c, neon = true, life = 3.2 }),
		}
	end

	local function swap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or LILAC
		local c2 = G.fxColor(item.fx, item.colors[2] or CYAN)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = O + side * 4 + UP * 3.2
		local B = P + d * 4.5 + UP * 3.4
		local mA = mirror(A, d, c1, false)
		local mB = mirror(B, -d, c2, true)
		-- il doppio: busto, testa, braccia e gambe trasparenti
		local ghost = {
			S.part({ size = Vector3.new(1.8, 2, 1), color = c1, neon = true, transp = 0.5, life = 3.2 }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c1, neon = true, transp = 0.5, life = 3.2 }),
			S.part({ size = Vector3.new(0.6, 1.8, 0.6), color = c1, neon = true, transp = 0.5, life = 3.2 }),
			S.part({ size = Vector3.new(0.6, 1.8, 0.6), color = c1, neon = true, transp = 0.5, life = 3.2 }),
			S.part({ size = Vector3.new(1.6, 1.8, 0.8), color = c1, neon = true, transp = 0.5, life = 3.2 }),
		}
		local st = { pos = G.pos(u) + UP * 0.5, look = d, roll = 0, show = true }
		local OFF = { CFrame.new(0, 0, 0), CFrame.new(0, 1.7, 0), CFrame.new(-1.2, 0.1, 0), CFrame.new(1.2, 0.1, 0), CFrame.new(0, -1.9, 0) }
		S.loop(function(dt, t)
			if not ghost[1].Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.look) * CFrame.Angles(0, 0, st.roll)
			for i = 1, #ghost do
				local wave = (i == 3 or i == 4) and CFrame.Angles(math.sin(t * 9 + i) * 0.5, 0, 0) or CFrame.new()
				ghost[i].CFrame = cf * OFF[i] * wave
				ghost[i].Transparency = st.show and 0.5 or 1
			end
			return true
		end, 3.2)
		S.say(ghost[2], "VADO DI LA'!", c1, 0.7)
		S.show("glitch", mA[1], { c = c1, c2 = c2, dur = 0.8 })
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(A, S.ease.inOut(a))
		end, function()
			st.show = false
		end)
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.warn(P, 4, 1.0, c2)
				S.show("glitch", mB[1], { c = c2, c2 = c1, dur = 1 })
				S.show("glyphs", P + UP * 5, { tx = "?!", c = c2, n = 4 })
			end },
			{ 0.85, function()
				st.pos = B
				st.look = -d
				st.roll = math.pi
				st.show = true
				S.anim(0.35, function(a)
					st.pos = B:Lerp(P + UP * 8, S.ease.out(a))
				end)
				S.say(ghost[2], "QUI E' TUTTO AL CONTRARIO!", c2, 0.9)
			end },
			{ 1.3, function()
				S.anim(0.2, function(a)
					st.pos = (P + UP * 8):Lerp(P + UP * 2.5, a * a)
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				S.show("label", P + UP * 6, { tx = "BONK ROVESCIO!", c = c2, size = 1.3 })
				S.show("props", P + UP * 2, { c = c1, c2 = c2, n = 8, mode = "cube" })
				local _, list = S.hit(u, P, 4, 9 * k, { knock = 14, up = 12, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("tint", list[i].u, { c = c2, dur = 0.8 })
				end
				S.warn(P, 5.5, 0.6, c1)
			end },
			-- lo specchio si raddrizza: un'onda di vetro che spinge via
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.spin(mB[1], 0.5, 0.3, "z")
				S.fx("pulse", { c = c2, pos = P + UP, r = 5.5 })
				S.hit(u, P, 5.5, 3 * k, { knock = 16, slow = 1.2, fx = item.fx, bag = bag })
				st.roll = 0
				S.say(ghost[2], "CASA DOLCE CASA!", c1, 0.7)
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0:Lerp(A, S.ease.inOut(a))
				end, function()
					st.show = false
				end)
			end },
			{ 2.6, function()
				for i = 1, 4 do
					S.fade(mA[i], 0.4)
					S.fade(mB[i], 0.4)
				end
				S.fx("poof", { c = c1, pos = A, r = 3 })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				swap(ps, item)
			end, "universo parallelo")
		end,
	}
end
