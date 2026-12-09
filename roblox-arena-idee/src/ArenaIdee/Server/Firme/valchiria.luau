-- VALCHIRIA (stella H, summon): la guerriera alata vola e piomba con la lancia come sempre, ma ogni tanto
-- si ferma in aria e suona il corno ("UUUOOOH!"). Sopra di lei compaiono tre lance di luce dorata a
-- ventaglio; per terra si accendono tre cerchi in fila che camminano verso il nemico, e le lance cadono
-- una dopo l'altra come una scala: "TUNG! TUNG! TUNNNG!". L'ultima, piu' grande, lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)
	local HORN = Color3.fromRGB(235, 225, 200)

	local function volley(me, t, rec)
		if me.horn or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		me.horn = true
		S.hold(me, 2.6)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		me.facing = d
		local H = S.height(me.model)
		-- il corno da guerra in mano
		local horn = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.9, 2), color = HORN, life = 1.2, cf = S.face(A + UP * (H * 0.8) + d * 0.8, -d) })
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.2)
		S.say(me.model, "UUUOOOH!", c, 0.9)
		S.show("ring", me, { c = c, r = 6, n = 3 })
		S.fade(horn, 1.1)
		-- tre lance sospese a ventaglio
		local spears, spots = {}, {}
		local side = Vector3.new(-d.Z, 0, d.X)
		for i = 1, 3 do
			local big = (i == 3)
			local w = big and 0.9 or 0.55
			local L = big and 9 or 7
			spears[i] = S.part({ size = Vector3.new(w, w, L), color = c, neon = true, transp = 0.15, life = 2.6 })
			spots[i] = S.ground(P - d * (8 - i * 4))
			local hang = A + UP * (H + 5) + side * ((i - 2) * 3)
			spears[i].CFrame = CFrame.lookAt(hang, hang + UP)
			S.warn(spots[i], big and 5 or 3.5, 0.6 + i * 0.35, c)
		end
		S.seq({ { 0.3, function()
			S.pose(me.model, "ArmR", CFrame.new(), 0.3)
		end } })
		local words = { "TUNG!", "TUNG!", "TUNNNG!" }
		for i = 1, 3 do
			local sp, at, big = spears[i], spots[i], (i == 3)
			G.after(0.3 + i * 0.35, function()
				if not (S.alive(rec) and me.alive and sp.Parent) then
					S.remove(sp)
					return
				end
				local from = sp.Position
				local L = sp.Size.Z
				S.anim(0.25, function(a)
					if sp.Parent then
						local p = from:Lerp(at + UP * (L / 2 - 1), S.ease.inOut(a))
						sp.CFrame = CFrame.lookAt(p, p - UP)
					end
				end, function()
					S.fx("crater", { pos = at, r = big and 4 or 2.5 })
					S.show("label", at + UP * 6, { tx = words[i], c = c, size = big and 1.2 or 0.8 })
					S.hit(me, at, big and 5 or 3.5, (big and 9 or 5) * k, { knock = big and 25 or 10, up = big and 30 or 0, fx = item.fx, bag = rec })
					S.fade(sp, 0.6)
				end)
			end, "valchiria")
		end
		G.after(2.4, function()
			me.horn = nil
		end, "valchiria")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 1.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return volley(me, t, rec)
				end,
			}
		end,
	}
end
