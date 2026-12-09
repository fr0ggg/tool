-- PIRATA SPAZIALE (stella G, summon): il pirata spara laser come sempre, ma ogni tanto si ferma e apre
-- la MAPPA STELLARE: sopra la sua testa gira un ologramma e sotto il nemico si disegna una grande X
-- viola (l'avviso). "LA X SEGNA IL PUNTO!": dall'orbita piomba un forziere che lascia una scia di luce
-- e schiaccia chi e' sulla X. Poi il coperchio salta "BOTTINO!" in un'esplosione di monete d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 60, 255)
	local GOLD = Color3.fromRGB(255, 200, 40)
	local HULL = Color3.fromRGB(60, 55, 75)

	local function treasure(me, t, rec)
		if me.mapping or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
		me.mapping = true
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-110), 0, 0), 0.25)
		S.show("holo", me, { tx = "MAPPA STELLARE", c = c, dur = 1.2 })
		S.say(me.model, "LA X SEGNA IL PUNTO!", c, 1)
		-- la X a terra
		for i = 1, 2 do
			local ang = (i == 1) and 45 or -45
			S.part({ size = Vector3.new(1.2, 0.1, 9), color = c, neon = true, transp = 0.35, life = 1.25,
				cf = S.face(P + UP * (0.08 + i * 0.02), d) * CFrame.Angles(0, math.rad(ang), 0) })
		end
		S.warn(P, 4, 1.2, c)
		local chest = S.part({ size = Vector3.new(3.4, 2.4, 2.4), color = HULL, mat = "Metal", life = 3.4, cf = CFrame.new(P + UP * 80) })
		local trim = S.part({ size = Vector3.new(3.6, 0.4, 2.6), color = GOLD, mat = "Metal", life = 3.4, cf = CFrame.new(P + UP * 80) })
		local lid = S.lid(chest, { size = Vector3.new(3.5, 0.6, 2.5), pos = Vector3.new(0, 1.5, 0), hinge = Vector3.new(0, 0, 1.25), color = c, mat = "Metal" })
		local function putChest(y)
			if chest.Parent then
				chest.CFrame = S.face(P + UP * y, d)
				trim.CFrame = chest.CFrame * CFrame.new(0, 0.3, 0)
			end
		end
		S.seq({
			-- piomba dall'orbita
			{ 0.9, function()
				if not S.alive(rec) then
					return
				end
				S.fx("line", { big = true, c = c, from = P + UP * 80, to = P, w = 1 })
				S.anim(0.3, function(a)
					putChest(80 - 78.8 * a * a)
				end, function()
					S.show("label", P + UP * 6, { tx = "STONK!", c = GOLD, size = 1.2 })
					S.fx("crater", { pos = P, r = 4 })
					S.shake(P, 1)
					S.hit(me, P, 4, 9 * k, { knock = 30, stun = 0.5, fx = item.fx, bag = rec })
					S.warn(P, 5, 0.6, GOLD)
				end)
			end },
			{ 1.3, function()
				S.pose(me.model, "ArmR", CFrame.new(), 0.25)
				if chest.Parent then
					S.anim(0.5, function(a)
						putChest(1.2 + math.sin(a * 40) * 0.1 * (1 - a))
					end)
				end
			end },
			-- BOTTINO!
			{ 1.8, function()
				if not (S.alive(rec) and chest.Parent) then
					return
				end
				lid:open(0.15, 130)
				S.show("label", P + UP * 7, { tx = "BOTTINO!", c = GOLD, size = 1.3 })
				S.fx("coins", { pos = P + UP * 2 })
				S.show("props", P + UP * 2, { mode = "cyl", c = GOLD, n = 12, size = 0.5 })
				S.show("sparkle", P + UP * 2, { c = GOLD, n = 12 })
				S.hit(me, P, 5, 5 * k, { knock = 35, up = 30, fx = item.fx, bag = rec })
				S.say(me.model, "TUTTO MIO!", GOLD, 0.8)
			end },
			{ 2.6, function()
				S.fade(chest, 0.6)
				S.fade(trim, 0.6)
				me.mapping = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 38,
				pause = 1,
				next = G.now() + 0.5,
				fn = function(me, t)
					return treasure(me, t, rec)
				end,
			}
		end,
	}
end
