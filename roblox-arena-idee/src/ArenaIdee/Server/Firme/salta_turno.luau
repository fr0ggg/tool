-- SALTA IL TURNO (stella O, aura): tutti i nemici attorno saltano il turno e restano fermi, come sempre.
-- In piu' sul nemico compare il cartello "FERMO UN GIRO"... e il giro lo fa il tabellone! Otto caselle
-- colorate gli girano attorno come una giostra, con una pedina sopra che lo saluta passando: "CIAO!",
-- "CI VEDIAMO AL PROSSIMO GIRO!". Quando il giro e' completo le caselle si illuminano (il cerchio avvisa)
-- e si stringono tutte insieme su di lui: "GIRO FINITO!", e il turno gli torna... con un bel ruzzolone.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(255, 200, 60), Color3.fromRGB(90, 200, 120), Color3.fromRGB(90, 160, 255) }
	local GOLD = Color3.fromRGB(255, 205, 90)

	local function spinRound(ps, item)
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
		local cP = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local L = 2.6
		local tiles = {}
		for i = 1, 8 do
			tiles[i] = S.part({ size = Vector3.new(2, 0.3, 2), color = COLS[(i - 1) % 4 + 1], life = L })
		end
		local body = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1, 1), color = cP, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cP, life = L })
		local st = { r = 0.5, ang = 0, on = true, y = 0 }
		S.loop(function(dt)
			if not (st.on and tiles[1].Parent) then
				return false
			end
			st.ang = st.ang + dt * math.pi * 2 / 1.3
			for i = 1, 8 do
				local an = st.ang + (i - 1) * math.pi / 4
				local p = P + Vector3.new(math.cos(an) * st.r, 0.15 + st.y, math.sin(an) * st.r)
				tiles[i].CFrame = CFrame.lookAt(p, Vector3.new(P.X, p.Y, P.Z))
				if i == 1 then
					local hop = math.abs(math.sin(st.ang * 4)) * 0.6
					body.CFrame = CFrame.new(p + UP * (0.85 + hop)) * CFrame.Angles(0, 0, math.pi / 2)
					head.CFrame = CFrame.new(p + UP * (1.9 + hop))
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.r = 0.5 + 5 * S.ease.back(a)
		end)
		S.show("label", P + UP * 7, { tx = "FERMO UN GIRO", c = cP, size = 0.8 })
		S.say(head, "CIAO!", cP, 0.5)
		G.after(0.6, function()
			S.say(head, "CI VEDIAMO AL PROSSIMO GIRO!", cP, 0.6)
		end, "turno saluto")
		local lock
		G.after(1.0, function()
			if not u.alive then
				return
			end
			lock = P
			S.warn(P, 3, 0.65, c)
			for i = 1, 8 do
				tiles[i].Material = Enum.Material.Neon
			end
		end, "turno avviso")
		G.after(1.65, function()
			if not (u.alive and lock) then
				return
			end
			local r0 = st.r
			S.anim(0.15, function(a)
				st.r = r0 + (1.3 - r0) * a
				st.y = 1.2 * a
			end, function()
				S.show("label", P + UP * 6, { tx = "GIRO FINITO!", c = GOLD, size = 1.2 })
				S.show("props", P + UP * 2, { mode = "cube", c = COLS[1], c2 = COLS[4], n = 10, size = 0.5 })
				S.fx("pulse", { pos = P, r = 3, c = c })
				S.hit(u, P, 3, 9 * k, { knock = 30, up = 12, fx = item.fx, bag = bag })
				st.on = false
				for i = 1, 8 do
					S.fade(tiles[i], 0.4)
				end
				S.fade(body, 0.4)
				S.fade(head, 0.4)
			end)
		end, "turno stretta")
		G.after(L, function()
			st.on = false
		end, "turno stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spinRound(ps, item)
		end,
	}
end
