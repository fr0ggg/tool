-- WRESTLING (stella G, mischia): le prese normali restano. Al primo colpo e poi ogni quarto alzi la mano:
-- "DAMMI IL CAMBIO!". Accanto al nemico, in una nuvola di fumo colorato, spunta il tuo compagno di squadra
-- mascherato e dall'altra parte un paletto da ring: tra i due si tendono due corde che brillano (cerchio
-- d'avviso). Il compagno corre di lato trascinando le corde, che falciano il nemico ("DOPPIA CORDA!"):
-- resta appiccicato e lento. Finale: il compagno salta da te, "CINQUE!", e sparisce tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local BLUE = Color3.fromRGB(40, 90, 220)

	local function tag(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or GOLD
		local c3 = G.fxColor(item.fx, item.colors[3] or BLUE)
		local foe = S.enemy(u, 30)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 10, ps.aim)
		local fwd = G.flatDir(G.pos(u), P)
		if fwd.Magnitude < 0.5 then
			fwd = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		S.say(u.model, "DAMMI IL CAMBIO!", c2, 0.8)
		local W = 6
		local A0 = S.ground(P + side * W + fwd * 4)
		local post = S.ground(P + side * W - fwd * 4)
		S.show("smoke", A0 + UP * 2, { c = c1, n = 6 })
		local mate = S.prop("biped", "wrestler", { c1, c2, c3 }, 5)
		S.place(mate, S.face(A0, -side))
		S.remove(mate, 3.2)
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = c3, mat = "Metal", life = 2.6, cf = CFrame.new(post + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
		local ropes = {}
		for i = 1, 2 do
			ropes[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = (i == 1) and c1 or c3, neon = true, life = 2.2 })
		end
		local shift = 0
		local seen = {}
		S.loop(function(dt, t)
			if not (mate.Parent and pole.Parent) then
				return false
			end
			local off = -side * (2 * W) * shift
			local a = A0 + off
			local b = post + off
			if shift > 0 and shift < 1 then
				S.place(mate, S.face(a, -side) * CFrame.new(0, math.abs(math.sin(t * 18)) * 0.5, 0))
			end
			pole.CFrame = CFrame.new(b + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local pa, pb = a + UP * (1.5 + i), b + UP * (1.5 + i)
				if ropes[i].Parent then
					ropes[i].Size = Vector3.new(0.25, 0.25, (pb - pa).Magnitude)
					ropes[i].CFrame = CFrame.lookAt((pa + pb) / 2, pb)
				end
			end
			if shift > 0 and u.alive then
				local hits = S.sweep(u, a + UP * 2, b + UP * 2, 1.5, 11 * k, { knock = 20, slow = 2, fx = item.fx, bag = w }, seen)
				for i = 1, #hits do
					S.status(hits[i], "sticky", 2, 1, u)
					S.show("label", G.pos(hits[i]) + UP * 5, { tx = "DOPPIA CORDA!", c = c2 })
				end
			end
			return t < 2.2
		end, 2.4)
		S.seq({
			{ 0.2, function()
				S.warn(P, W, 0.75, c2)
				S.say(mate, "PRONTO!", c1, 0.6)
			end },
			{ 0.95, function()
				S.anim(0.45, function(a)
					shift = S.ease.inOut(a)
				end)
			end },
			{ 1.6, function()
				for i = 1, 2 do
					S.fade(ropes[i], 0.2)
				end
				S.fade(pole, 0.3)
				if not (u.alive and u.root and mate.Parent) then
					return
				end
				local from = S.cf(mate).Position
				local to = u.root.Position + side * 2
				S.fly(mate, from, to, 0.5, 6)
			end },
			{ 2.15, function()
				if u.alive and u.root then
					S.say(u.model, "CINQUE!", c2, 0.7)
					S.show("confetti", u.root.Position + UP * 3, { c = c1, c2 = c2, n = 18 })
				end
				S.show("smoke", S.cf(mate).Position, { c = c3, n = 4 })
				S.fade(mate, 0.4)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return tag(ps, item, w)
		end,
	}
end
