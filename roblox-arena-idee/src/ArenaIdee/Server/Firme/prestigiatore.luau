-- PRESTIGIATORE (stella E, evocazione): davanti a te cade un cilindro gigante a testa in giu' con una
-- bacchetta che ci picchietta sopra: "SIGNORE E SIGNORI...". I conigli bianchi saltano fuori proprio dal
-- cappello, poi esce un mazzo di carte che vola a ventaglio sul nemico (cerchio d'avviso) e lo taglia.
-- Ultimo trucco: un fazzoletto rosso gli plana addosso e lo copre tutto... "TA-DA!": il fazzoletto
-- vola via e il nemico ricompare due metri piu' in la', stordito e confuso ("?!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 50)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local CARD = Color3.fromRGB(250, 250, 245)

	local function move(t, p)
		if t.isNpc then
			t.pos = S.ground(p)
		elseif t.root then
			t.root.CFrame = CFrame.new(S.ground(p) + UP * 3)
		end
	end

	local function show(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 150, 200))
		local dir = S.dir(u, rec.ps.aim)
		local spot = S.ground(G.pos(u) + dir * 5)
		local hat = S.prop("hat", "top", { BLACK, RED }, 2.4)
		S.remove(hat, 4)
		S.place(hat, S.face(spot + UP * 2.4, dir) * CFrame.Angles(math.pi, 0, 0))
		local wand = S.part({ size = Vector3.new(0.2, 0.2, 2.2), color = BLACK, life = 1.2 })
		S.anim(1, function(a)
			if wand.Parent then
				local tip = spot + UP * (3 + math.abs(math.sin(a * 12)) * 0.8)
				wand.CFrame = CFrame.lookAt(tip + dir * 1.2 + UP, tip)
			end
		end)
		S.say(hat, "SIGNORE E SIGNORI...", c, 1)
		-- i conigli saltano fuori dal cappello
		for i = 1, #rec.units do
			local r = rec.units[i]
			if r.isNpc and r.alive then
				r.pos = spot
			end
		end
		S.show("confetti", spot + UP * 2, { c = CARD, c2 = c, n = 16 })
		local e, aimP
		S.seq({
			-- il mazzo di carte: bersaglio scelto e bloccato, cerchio prima che arrivino
			{ 0.3, function()
				e = S.enemy(u, 60)
				if not (e and S.alive(rec)) then
					return
				end
				aimP = S.ground(G.pos(e))
				S.warn(aimP, 4, 0.8, c)
				for i = 1, 6 do
					local card = S.part({ size = Vector3.new(0.9, 0.05, 1.3), color = CARD, life = 1.2 })
					local off = G.flatDir(spot, aimP):Cross(UP) * (i - 3.5) * 0.8
					S.fly(card, spot + UP * 3, aimP + UP * 1.5 + off, 0.75, 4, function()
						S.remove(card)
					end, 3)
				end
			end },
			{ 1.1, function()
				if aimP and u.alive and S.alive(rec) then
					S.hit(u, aimP, 4, 6 * k, { knock = 20, slow = 1, fx = item.fx, bag = rec })
					S.show("props", aimP + UP, { mode = "cube", c = CARD, c2 = RED, n = 10, size = 0.4 })
				end
			end },
			-- il fazzoletto: plana sul nemico (cerchio) e lo copre
			{ 1.5, function()
				if not (e and e.alive and S.alive(rec)) then
					return
				end
				local p0 = S.ground(G.pos(e))
				S.warn(p0, 3.5, 1, RED)
				local cloth = S.part({ size = Vector3.new(4.5, 0.15, 4.5), color = RED, mat = "Fabric", life = 2.4 })
				S.anim(1, function(a)
					if cloth.Parent then
						local p = (e.alive and S.ground(G.pos(e)) or p0) + UP * (9 - 5 * S.ease.out(a))
						cloth.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 9) * 0.25, a * 3, math.cos(a * 7) * 0.2)
					end
				end, function()
					if not (cloth.Parent and u.alive and S.alive(rec)) then
						return
					end
					S.say(cloth, "TA-DA!", c, 0.9)
					local from = cloth.Position
					S.fly(cloth, from, from + UP * 10 + dir * 3, 0.5, 2, function()
						S.remove(cloth)
					end, 2)
					if e.alive and (S.ground(G.pos(e)) - S.ground(p0)).Magnitude < 4.5 then
						local away = G.flatDir(G.pos(u), G.pos(e)):Cross(UP)
						local dest = G.pos(e) + away * 6.5
						S.fx("poof", { pos = G.pos(e), r = 3, c = CARD })
						move(e, dest)
						S.fx("poof", { pos = dest, r = 3, c = c })
						S.hitOne(u, e, 7 * k, { knock = 5, stun = 0.6, fx = item.fx, bag = rec })
						S.status(e, "confuse", 1.5, 1, u)
						S.show("glyphs", e, { tx = "?!", c = c, n = 5, mode = "orbit" })
					end
				end)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			show(rec)
		end,
	}
end
