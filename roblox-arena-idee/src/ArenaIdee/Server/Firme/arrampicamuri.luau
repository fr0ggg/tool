-- ARRAMPICAMURI (stella K, move): ti appiccichi e ti tiri su come sempre. In piu' dietro al nemico spunta
-- da terra un MURO di mattoni e una grossa mano adesiva ci si arrampica sopra, una manata dopo l'altra:
-- "CIAC! CIAC! CIAC!", lasciando le impronte verdi. Arrivata in cima grida "DALL'ALTO!" (il cerchio
-- avvisa) e si butta di piatto sul nemico: "SPIACCIC!", lui resta incollato per terra... finche' la mano
-- si stacca con uno "STAC!" che lo fa saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(170, 85, 60)
	local GOO = Color3.fromRGB(120, 230, 90)

	local function climb(ps, item)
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
		local cG = G.fxColor(item.fx, GOO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local Wp = P + d * 4.5
		local HW = 12
		local wall = S.part({ size = Vector3.new(7, 0.2, 1.2), color = BRICK, mat = "Brick", life = 3.6 })
		S.anim(0.3, function(a)
			if wall.Parent then
				local h = 0.2 + (HW - 0.2) * S.ease.out(a)
				wall.Size = Vector3.new(7, h, 1.2)
				wall.CFrame = S.face(Wp + UP * (h / 2), d)
			end
		end)
		S.fx("uproot", { pos = Wp, r = 4 })
		local hand = S.model(item, { height = 2.6 })
		S.remove(hand, 3.4)
		local st = { pos = Wp - d * 1 + UP * 1, tilt = 0 }
		S.loop(function()
			if not (hand and hand.Parent) then
				return false
			end
			S.place(hand, S.face(st.pos, -d) * CFrame.Angles(st.tilt, 0, 0))
			return true
		end, 3.4)
		S.say(u.model, "ATTACCATI!", cG, 0.6)
		-- le manate sul muro
		for i = 1, 4 do
			S.seq({ { 0.25 + i * 0.22, function()
				if not (u.alive and wall.Parent) then
					return
				end
				local side = (i % 2 == 0) and 1.3 or -1.3
				local p = Wp - d * 0.65 + right * side + UP * (i * 2.6)
				st.pos = p - d * 0.6
				S.part({ size = Vector3.new(1.6, 1.8, 0.1), color = cG, neon = true, transp = 0.2, life = 2.6, cf = S.face(p, -d) })
				if i < 4 then
					S.show("label", p - d * 1.5 + UP, { tx = "CIAC!", c = cG, size = 0.6 })
				end
			end } })
		end
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				P = S.ground(e.alive and G.pos(e) or P)
				S.say(hand, "DALL'ALTO!", cG, 0.7)
				S.warn(P, 4, 0.75, cG)
			end },
			{ 1.45, function()
				if not (u.alive and hand.Parent) then
					return
				end
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P + UP * 0.6, a) + UP * (5 * math.sin(math.pi * a))
					st.tilt = -math.pi / 2 * a
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPIACCIC!", c = cG, size = 1.2 })
				S.fx("pop", { c = cG, pos = P, r = 4 })
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 7, 7), color = cG, transp = 0.35, life = 1.3, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
				local _, list = S.hit(u, P, 4, 8 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2, 1, u)
				end
				S.warn(P, 4, 0.6, cG)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 4, "STAC!", cG, 0.6)
				S.hit(u, P, 4, 4 * k, { knock = 10, up = 28, fx = item.fx, bag = bag })
				if hand.Parent then
					local p0 = st.pos
					S.anim(0.4, function(a)
						st.pos = p0 + UP * (6 * a)
						st.tilt = -math.pi / 2 + a * 3
					end, function()
						S.fade(hand, 0.3)
					end)
				end
				if wall.Parent then
					S.show("props", Wp + UP * 4, { mode = "cube", c = BRICK, n = 8, size = 0.7 })
					S.fade(wall, 0.5)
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
			G.after(0.1, function()
				climb(ps, item)
			end, "arrampicamuri")
		end,
	}
end
