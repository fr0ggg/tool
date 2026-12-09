-- CARTA DI RISO (stella T, move): il foglio trasparente che ti fa planare leggero resta. In piu' davanti al
-- nemico si apre un PARAVENTO di carta di riso con una lucina dietro, e sulla carta compare un'ombra
-- enorme con gli artigli che trema e cresce: "GRRR!" (il cerchio e' l'avviso) e il nemico si spaventa.
-- Poi il paravento si richiude a fisarmonica... e dietro c'e' solo un GATTINO piccolo piccolo! "MIAO!":
-- prende la rincorsa e gli salta addosso con una zampata che lo manda a gambe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local SHADOW = Color3.fromRGB(30, 30, 40)
	local KITTY = Color3.fromRGB(250, 200, 140)
	local LAMP = Color3.fromRGB(255, 230, 150)

	local function go(ps, item)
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
		local cP = item.colors[1] or PAPER
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, LAMP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Sc = P - d * 4
		local L = 3.2
		local panels = {}
		for i = 1, 3 do
			panels[i] = S.part({ size = Vector3.new(2.3, 4.6, 0.15), color = cP, transp = 0.25, mat = "SmoothPlastic", life = L })
		end
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = LAMP, neon = true, life = L, cf = CFrame.new(Sc + d * 1.2 + UP * 1.5) })
		local claw = {}
		claw[1] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.1), color = SHADOW, transp = 1, life = L })
		for i = 2, 4 do
			claw[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1, 0.4), color = SHADOW, transp = 1, life = L })
		end
		local kit = {
			body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 1.3), color = KITTY, life = L, transp = 1 }),
			head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = KITTY, life = L, transp = 1 }),
			earL = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.35, 0.3), color = KITTY, life = L, transp = 1 }),
			earR = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.35, 0.3), color = KITTY, life = L, transp = 1 }),
			tail = S.part({ size = Vector3.new(0.15, 0.15, 1), color = KITTY, life = L, transp = 1 }),
		}
		-- open = paravento aperto (0..1), sh = misura dell'ombra, kpos = gattino
		local st = { open = 0, fold = 0, sh = 0, kpos = Sc, kv = 0 }
		local face = CFrame.lookAt(Sc, Sc - d)
		S.loop(function(dt, t)
			if not lamp.Parent then
				return false
			end
			local H = 4.6 * st.open
			for i = 1, 3 do
				local off = (i - 2) * 2.15 * (1 - st.fold * 0.85)
				local ang = ((i % 2 == 0) and 0.35 or -0.35) * (1 + st.fold * 3)
				panels[i].Size = Vector3.new(2.3, math.max(0.1, H * (1 - st.fold * 0.7)), 0.15)
				panels[i].CFrame = face * CFrame.new(off, H / 2, 0) * CFrame.Angles(0, ang, 0)
			end
			-- l'ombra sulla carta, dal lato tuo
			local s = st.sh
			local j = math.sin(t * 30) * 0.06 * s
			local sc = face * CFrame.new(j, 2.2 + s * 0.4, -0.12)
			claw[1].Size = Vector3.new(2 * s + 0.05, 1.6 * s + 0.05, 0.1)
			claw[1].CFrame = sc
			for i = 2, 4 do
				claw[i].Size = Vector3.new(0.1, 1.4 * s + 0.05, 0.5 * s + 0.05)
				claw[i].CFrame = sc * CFrame.new((i - 3) * 0.7 * s, 1.3 * s, 0) * CFrame.Angles(0, math.pi / 2, (i - 3) * 0.3)
			end
			local kcf = CFrame.lookAt(st.kpos + UP * 0.5, st.kpos + UP * 0.5 + d)
			kit.body.CFrame = kcf
			kit.head.CFrame = kcf * CFrame.new(0, 0.45, -0.7)
			kit.earL.CFrame = kcf * CFrame.new(-0.22, 0.95, -0.7)
			kit.earR.CFrame = kcf * CFrame.new(0.22, 0.95, -0.7)
			kit.tail.CFrame = kcf * CFrame.new(0, 0.5, 0.9) * CFrame.Angles(0.8 + math.sin(t * 8) * 0.3, 0, 0)
			for _, p in pairs(kit) do
				p.Transparency = 1 - st.kv
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				for i = 1, 4 do
					claw[i].Transparency = 0.25
				end
				S.warn(P, 4.2, 0.7, c)
				S.anim(0.7, function(a)
					st.sh = 0.3 + a * 1.4
				end)
				S.say(Sc + UP * 6, "GRRR!", SHADOW, 0.7)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 4, { tx = "!", c = Color3.fromRGB(255, 80, 80), n = 3, mode = "burst" })
				S.hit(u, P, 4.2, 3 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				-- il paravento si chiude: dietro c'e' solo un gattino
				for i = 1, 4 do
					S.fade(claw[i], 0.2)
				end
				S.anim(0.3, function(a)
					st.fold = a
					st.kv = a
				end)
				S.say(Sc + UP * 2.5, "MIAO!", KITTY, 0.6)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.6, 0.6, KITTY)
				for i = 1, 3 do
					S.fade(panels[i], 0.4)
				end
				S.fade(lamp, 0.4)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				local from = st.kpos
				S.anim(0.25, function(a)
					st.kpos = from:Lerp(P - d * 0.5, a) + UP * (4 * 4 * a * (1 - a))
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "ZAMPATA!", c = KITTY, size = 1.3 })
					S.show("glyphs", P + UP * 3, { tx = "♥", c = Color3.fromRGB(255, 120, 160), n = 4, mode = "burst" })
					S.hit(u, P, 3.6, 8 * k, { knock = 18, up = 12, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.kv = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "carta_di_riso")
		end,
	}
end
