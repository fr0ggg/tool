-- ELFO DI NATALE (stella D): gli elfi normali restano. Ogni tanto un elfo si ferma fischiettando
-- ("FIU FIU FIUU") e srotola la carta regalo: attorno al nemico si alzano quattro pareti a righe
-- (sono l'avviso), poi cade il coperchio col fiocco e lui resta impacchettato. L'elfo tira il nastro
-- ("E ORA... TIRO!"), il pacco scoppia in coriandoli e le pareti volano via: "BUON NATALE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local GREEN = Color3.fromRGB(40, 150, 70)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function wrap(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c1 = G.fxColor(item.fx, item.colors[2] or RED)
		S.hold(me, 3.2)
		S.say(me.model, "FIU FIU FIUU", GOLD, 1)
		S.show("glyphs", me, { tx = "♪", c = GOLD, n = 5, mode = "up", dur = 1 })
		local P = S.ground(G.pos(t))
		local r = 2.6
		S.warn(P, r + 0.5, 0.8, c1)
		S.fx("line", { from = me.pos + UP * 2, to = P + UP * 2, c = c1, w = 0.3 })
		-- quattro pareti che si alzano attorno al nemico
		local walls = {}
		for i = 1, 4 do
			local ang = (i - 1) * math.pi / 2
			local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
			walls[i] = { d = d, p = S.part({ size = Vector3.new(r * 2, 0.3, 0.4), color = (i % 2 == 0) and GREEN or c1, life = 3.4 }) }
		end
		local H = 5
		S.anim(0.8, function(a)
			for i = 1, 4 do
				local wl = walls[i]
				local h = H * S.ease.out(a)
				wl.p.Size = Vector3.new(r * 2, math.max(0.3, h), 0.4)
				wl.p.CFrame = CFrame.lookAt(P + wl.d * r + UP * (h / 2), P + UP * (h / 2))
			end
		end)
		local lid, bowL, bowR
		G.after(0.8, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			lid = S.part({ size = Vector3.new(r * 2 + 0.6, 0.5, r * 2 + 0.6), color = c1, cf = CFrame.new(P + UP * (H + 3)), life = 2.6 })
			bowL = S.part({ size = Vector3.new(1.2, 0.9, 0.5), color = GOLD, life = 2.6 })
			bowR = S.part({ size = Vector3.new(1.2, 0.9, 0.5), color = GOLD, life = 2.6 })
			S.anim(0.2, function(a)
				local y = P.Y + H + 3 - 3 * a
				lid.CFrame = CFrame.new(P.X, y, P.Z)
				bowL.CFrame = CFrame.new(P.X - 0.6, y + 0.6, P.Z) * CFrame.Angles(0, 0, 0.5)
				bowR.CFrame = CFrame.new(P.X + 0.6, y + 0.6, P.Z) * CFrame.Angles(0, 0, -0.5)
			end)
			local _, list = S.hit(me, P, r + 0.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "glue", 1.4, 1, me)
			end
			if list[1] then
				S.show("label", P + UP * (H + 2), { tx = "IMPACCHETTATO!", c = GOLD, size = 0.8 })
			end
			S.warn(P, 5, 1.1, GOLD)
		end, "coperchio")
		G.after(1.3, function()
			if S.alive(rec) and me.alive then
				S.say(me.model, "E ORA... TIRO!", GOLD, 0.8)
				S.pose(me.model, "ArmR", CFrame.Angles(-1.6, 0, 0), 0.2)
			end
		end, "nastro")
		G.after(1.9, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.pose(me.model, "ArmR", CFrame.new(), 0.3)
			S.fx("line", { from = me.pos + UP * 2, to = P + UP * (H + 0.5), c = GOLD, w = 0.2 })
			S.show("confetti", P + UP * 3, { n = 40 })
			S.show("label", P + UP * 6, { tx = "BUON NATALE!", c = GOLD })
			S.hit(me, P, 5, 7 * k, { knock = 45, fx = item.fx, bag = rec })
			for i = 1, 4 do
				local wl = walls[i]
				if wl.p.Parent then
					S.fly(wl.p, wl.p.Position, S.ground(P + wl.d * 9) + UP * 0.3, 0.5, 4, function()
						S.fade(wl.p, 0.3)
					end, 1)
				end
			end
			if lid and lid.Parent then
				S.fly(lid, lid.Position, lid.Position + UP * 8, 0.5, 0, function()
					S.fade(lid, 0.3)
				end, 2)
				S.remove(bowL)
				S.remove(bowR)
			end
		end, "scoppio")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.wrapUntil and G.now() < rec.wrapUntil) then
						return false
					end
					rec.wrapUntil = G.now() + 6
					wrap(me, t, rec)
					return true
				end,
			}
		end,
	}
end
