-- DOMATORE (stella J, melee): gli schiocchi di frusta restano (solo in aria, si capisce!). Al primo colpo e
-- poi ogni quinto entra in pista il tuo LEONE di peluche, simpaticissimo: si siede sul suo sgabello a
-- strisce, davanti al nemico si alza il cerchio da circo e tu fischi: "FIII!". Il leone scodinzola, prende
-- la rincorsa, salta dentro il cerchio ("HOP!") e atterra a quattro zampe sul nemico (cerchio d'avviso).
-- Poi scuote la criniera e fa il suo ruggito buffo, "ROAAAR!", che spinge via tutti. Applausi e inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MANE = Color3.fromRGB(190, 110, 40)
	local FUR = Color3.fromRGB(240, 190, 90)
	local RED = Color3.fromRGB(220, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function show(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[2] or RED
		local c = G.fxColor(item.fx, FUR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = d:Cross(UP)
		local Q = S.ground(G.pos(u) + side * 4)
		local dl = G.flatDir(Q, P)
		local L = 3.4
		-- sgabello a strisce e leone sopra
		local stool = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = c1, life = L,
			cf = CFrame.new(Q + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
		local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.3, 2.3), color = WHITE, life = L,
			cf = CFrame.new(Q + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
		local lion = S.prop("quad", "lion", { FUR, MANE }, 3)
		local seat = Q + UP * 1.6
		S.place(lion, S.face(seat, dl))
		S.fx("spawn", { c = FUR, pos = Q, r = 3 })
		S.pose(lion, "Tail", CFrame.Angles(0.8, 0, 0), 0.3)
		-- il cerchio da circo a meta' strada, sulla traiettoria del salto
		local arc = 3
		local mid = (seat + P) / 2 + UP * (arc + 1.2)
		local hoop = {}
		for i = 1, 10 do
			local ang = i * math.pi / 5
			local off = side * math.cos(ang) * 2.4 + UP * math.sin(ang) * 2.4
			local p = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = (i % 2 == 0) and c1 or WHITE, life = L })
			hoop[i] = { p = p, off = off }
		end
		local pole = S.part({ size = Vector3.new(0.3, 1, 0.3), color = WHITE, life = L })
		S.anim(0.3, function(a)
			local lift = (1 - S.ease.out(a)) * -6
			for i = 1, #hoop do
				if hoop[i].p.Parent then
					hoop[i].p.Position = mid + hoop[i].off + UP * lift
				end
			end
			local h = math.max(0.5, mid.Y - 2.4 + lift - P.Y)
			pole.Size = Vector3.new(0.3, h, 0.3)
			pole.Position = Vector3.new(mid.X, P.Y + h / 2, mid.Z)
		end)
		S.seq({
			{ 0.45, function()
				S.say(u.model, "FIII!", WHITE, 0.6)
				S.warn(P, 4, 0.95, c)
			end },
			{ 0.9, function()
				if not (lion.Parent and u.alive) then
					return
				end
				S.fly(lion, seat, P, 0.5, arc)
			end },
			{ 1.15, function()
				S.show("label", mid + UP * 3, { tx = "HOP!", c = c1, size = 1 })
				S.show("sparkle", mid, { c = FUR, n = 8, r = 2 })
			end },
			{ 1.4, function()
				if not (u.alive and lion.Parent) then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4, 7 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = w })
				S.warn(P, 6, 0.75, MANE)
				S.pose(lion, "Tail", CFrame.Angles(-0.6, 0, 0), 0.2)
			end },
			{ 2.15, function()
				if not (u.alive and lion.Parent) then
					return
				end
				S.say(lion, "ROAAAR!", MANE, 0.8)
				S.show("ring", P + UP * 2, { c = FUR, r = 6, n = 2 })
				S.fx("pulse", { c = MANE, pos = P + UP, r = 6 })
				S.hit(u, P, 6, 5 * k, { knock = 45, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.show("confetti", P + UP * 3, { c = c1, c2 = FUR, n = 14 })
				for i = 1, #hoop do
					S.fade(hoop[i].p, 0.3)
				end
				S.fade(pole, 0.3)
				S.fade(stool, 0.3)
				S.fade(stripe, 0.3)
			end },
			{ 3.0, function()
				if lion.Parent then
					S.fx("poof", { c = FUR, pos = S.cf(lion).Position, r = 3 })
					S.remove(lion)
				end
			end },
		})
		S.remove(lion, L)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.leoT or -10) < 3.5 then
				return
			end
			w.leoT = G.now()
			show(ps, item, w)
		end,
	}
end
