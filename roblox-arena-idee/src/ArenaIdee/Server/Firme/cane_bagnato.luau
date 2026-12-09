-- CANE BAGNATO (stella N, summon): il cagnolino appena lavato corre dai nemici come sempre. Ogni tanto dal
-- cielo scende un ASCIUGAMANO per asciugarlo: "UN ASCIUGAMANO?! NOOO!". Lui scappa e parte con i giri
-- matti del dopo-bagno, due giri di corsa attorno al nemico schizzando acqua ("SPLISH!"), mentre
-- l'asciugamano cade a vuoto. Poi si pianta accanto a lui: "SCROLLA SCROLLA!" e si scrolla tutto in una
-- doccia di gocce con un arcobaleno: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 250)
	local TOWEL = Color3.fromRGB(255, 150, 190)

	local function zoomies(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cT = item.colors[3] or TOWEL
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(t))
		local start = S.ground(G.pos(me))
		local R = 5
		S.hold(me, 2.8)
		-- l'asciugamano scende dove il cane era
		local towel = S.part({ size = Vector3.new(3.4, 0.2, 2.4), color = cT, mat = "Fabric", life = 1.6 })
		S.fly(towel, start + UP * 9, start + UP * 0.2, 0.6, 0, function()
			S.show("label", start + UP * 3, { tx = "FLOP!", c = cT, size = 0.8 })
			S.fade(towel, 0.6)
		end)
		S.say(me.model, "UN ASCIUGAMANO?! NOOO!", cT, 0.8)
		local a0 = math.atan2(start.Z - P.Z, start.X - P.X)
		S.seq({
			{ 0.3, function()
				S.warn(P, R + 0.5, 0.8, c)
				local from = start
				S.anim(1.25, function(a)
					if not me.alive then
						return
					end
					local ang = a0 + a * math.pi * 4
					local ring = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
					local f = math.min(1, a * 8)
					me.pos = S.ground(from:Lerp(ring, f))
					if math.random() < 0.25 then
						S.show("props", me.pos + UP, { c = c, n = 1, mode = "ball" })
					end
				end)
			end },
			{ 0.95, function()
				S.warn(P, R + 0.5, 0.65, c)
			end },
			{ 1.1, function()
				if me.alive then
					S.show("label", P + UP * 4, { tx = "SPLISH!", c = c, size = 0.9 })
					S.hit(me, P, R + 0.5, 3 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec })
				end
			end },
			{ 1.6, function()
				if not me.alive then
					return
				end
				S.hit(me, P, R + 0.5, 3 * k, { knock = 3, slow = 1, fx = item.fx, bag = rec })
				local side = G.flatDir(P, me.pos)
				if side.Magnitude < 0.1 then
					side = Vector3.new(1, 0, 0)
				end
				me.pos = S.ground(P + side * 2.5)
				S.say(me.model, "SCROLLA SCROLLA!", c, 0.7)
				S.warn(P, 6.5, 0.7, c)
				local base = me.pos
				S.anim(0.7, function()
					if me.alive then
						me.pos = base + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.6
					end
				end, function()
					if me.alive then
						me.pos = base
					end
				end)
			end },
			{ 2.3, function()
				if not me.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.3 })
				S.show("props", P + UP * 3, { c = c, n = 14, mode = "ball" })
				S.show("rainbow", P + UP * 2, { c = Color3.fromRGB(255, 90, 90), c2 = Color3.fromRGB(90, 140, 255), r = 6 })
				S.fx("pulse", { c = c, pos = P, r = 6.5 })
				S.hit(me, P, 6.5, 8 * k, { knock = 22, slow = 2, fx = item.fx, bag = rec })
				S.say(me.model, "WOOF!", c, 0.5)
			end },
			{ 2.7, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return zoomies(me, t, rec)
				end,
			}
		end,
	}
end
