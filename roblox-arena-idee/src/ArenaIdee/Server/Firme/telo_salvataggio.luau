-- TELO DI SALVATAGGIO (stella Q, buff): tu e i tuoi cadete piano come piume, come sempre. In piu' accanto al
-- nemico spuntano una casetta con la finestra e il telo giallo e rosso tutto molleggiato. Alla finestra c'e'
-- un orsetto di pezza: "AIUTO! SALTO!". Si butta, rimbalza sul telo come su un trampolino, "BOING!", e
-- atterra sulla testa del nemico (cerchio d'avviso). Ci prende gusto: "ANCORA!", torna sul telo e fa un
-- triplo salto mortale che finisce di nuovo sul nemico, "PATAPUF!". Poi fa l'inchino: "SALVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 210, 50)
	local RED = Color3.fromRGB(225, 55, 50)
	local WALL = Color3.fromRGB(240, 220, 190)
	local BEAR = Color3.fromRGB(190, 130, 80)

	local function net(ps, item)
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
		local cY = item.colors[1] or YEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		if math.random() < 0.5 then
			side = -side
		end
		local T = S.ground(P + side * 6)
		local H = S.ground(T + side * 4.5)
		local L = 3.6
		local st = { rise = 0, sag = 0 }
		local wall = S.part({ size = Vector3.new(3.4, 10, 3.4), color = WALL, life = L })
		local roof = S.part({ shape = "Wedge", size = Vector3.new(3.6, 1.8, 3.6), color = cR, life = L })
		local win = S.part({ size = Vector3.new(0.2, 2, 1.8), color = Color3.fromRGB(90, 160, 230), neon = true, life = L })
		local tramp = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.5, 5.5), color = cY, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 6.2, 6.2), color = cR, life = L })
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.3, 1.4, 0.3), color = Color3.fromRGB(80, 80, 90), mat = "Metal", life = L })
		end
		-- orsetto: pancia, testa, due orecchie
		local bear = {
			S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = BEAR, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = BEAR, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BEAR, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BEAR, life = L }),
		}
		local boffs = { CFrame.new(0, 0, 0), CFrame.new(0, 1.3, 0), CFrame.new(-0.5, 1.9, 0), CFrame.new(0.5, 1.9, 0) }
		local winPos = H - side * 1.9 + UP * 7.5
		local bs = { pos = winPos, spin = 0 }
		S.loop(function(dt, t)
			if not wall.Parent then
				return false
			end
			local y = -11 * (1 - st.rise)
			wall.CFrame = S.face(H + UP * (5 + y), -side)
			roof.CFrame = S.face(H + UP * (10.9 + y), -side)
			win.CFrame = S.face(H - side * 1.72 + UP * (7.5 + y), -side)
			local ty = 1.4 - st.sag + (st.rise - 1) * 3
			tramp.CFrame = CFrame.new(T + UP * ty) * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = CFrame.new(T + UP * (1.4 + (st.rise - 1) * 3)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local a = i * math.pi / 2 + math.pi / 4
				legs[i].CFrame = CFrame.new(T + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6 + UP * (0.7 + (st.rise - 1) * 3))
			end
			local F = S.face(bs.pos, -side) * CFrame.Angles(bs.spin, 0, 0)
			for i = 1, 4 do
				bear[i].CFrame = F * boffs[i]
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
			bs.pos = winPos + UP * (-11 * (1 - st.rise))
		end)
		S.say(winPos + UP * 3, "AIUTO! SALTO!", cY, 0.8)
		-- un salto dell'orsetto da a a b con arco h; al tocco del telo il telo si abbassa
		local function hop(a0, b0, h, time, turns, done)
			S.anim(time, function(a)
				bs.pos = a0:Lerp(b0, a) + UP * math.sin(a * math.pi) * h
				bs.spin = a * math.pi * 2 * turns
			end, done)
		end
		local function boing()
			S.show("label", T + UP * 5, { tx = "BOING!", c = cY, size = 1.1 })
			S.anim(0.3, function(a)
				st.sag = math.sin(a * math.pi) * 1.1
			end)
		end
		local onNet = T + UP * 2.2
		local onHead = P + UP * 5
		S.seq({
			{ 0.45, function()
				hop(winPos, onNet, 2, 0.45, 0)
			end },
			{ 0.6, function()
				S.warn(P, 3.5, 0.85, c)
			end },
			{ 0.9, function()
				boing()
				hop(onNet, onHead, 6, 0.55, 1)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PATAPUF!", c = cR, size = 1.2 })
				S.hit(u, P, 3.5, 4 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
				S.say(bs.pos + UP * 3, "ANCORA!", cY, 0.6)
				S.warn(P, 4, 1.05, c)
				hop(onHead, onNet, 5, 0.45, 0)
			end },
			{ 1.9, function()
				boing()
				S.say(T + UP * 7, "TRIPLO SALTO!", cR, 0.6)
				hop(onNet, onHead, 10, 0.6, 3)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SUPER PATAPUF!", c = cR, size = 1.4 })
				S.show("confetti", P + UP * 4, { c = cY, c2 = cR, n = 12 })
				S.hit(u, P, 4, 6 * k, { knock = 8, up = 22, fx = item.fx, bag = bag })
				hop(onHead, onNet, 4, 0.4, 0)
			end },
			{ 2.95, function()
				S.say(bs.pos + UP * 3, "SALVO!", cY, 0.6)
				S.anim(0.25, function(a)
					bs.spin = -0.5 * math.sin(a * math.pi)
				end)
			end },
			{ 3.2, function()
				S.fade(wall, 0.35)
				S.fade(roof, 0.35)
				S.fade(win, 0.35)
				S.fade(tramp, 0.35)
				S.fade(rim, 0.35)
				for i = 1, 4 do
					S.fade(legs[i], 0.35)
					S.fade(bear[i], 0.35)
				end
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
				net(ps, item)
			end, "telo_salvataggio")
		end,
	}
end
