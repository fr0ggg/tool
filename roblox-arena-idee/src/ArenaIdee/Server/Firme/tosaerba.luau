-- TOSAERBA (stella E, cavalcatura): carica come le altre cavalcature, ma ogni tanto romba "BRRRUM!"
-- tra sbuffi di fumo mentre la corsia davanti si accende. Poi parte dritto e dietro di se' lascia una
-- striscia d'erba rasata chiarissima: chi viene travolto vola in aria in una nuvola di fili verdi.
-- Alla fine il cesto dietro si alza e svuota un mucchio d'erba sul nemico piu' vicino: lento e "BLEAH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(90, 200, 70)
	local CUT = Color3.fromRGB(170, 230, 120)
	local SMOKE = Color3.fromRGB(120, 120, 120)

	local function mow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GRASS)
		S.hold(me, 3)
		local A = me.pos
		local dir = G.flatDir(A, G.pos(t))
		me.facing = dir
		local len = math.clamp((G.pos(t) - A).Magnitude + 8, 14, 28)
		local B = S.ground(A + dir * len)
		-- il cesto dietro (si alzera' alla fine)
		local basket = S.part({ size = Vector3.new(2.4, 1.6, 1.6), color = Color3.fromRGB(60, 60, 60), mat = "DiamondPlate", life = 3.4 })
		local tilt = 0
		S.loop(function()
			if not (basket.Parent and me.alive) then
				S.remove(basket)
				return false
			end
			local back = G.pos(me) - me.facing * 3 + UP * 1.5
			basket.CFrame = S.face(back, me.facing) * CFrame.Angles(math.rad(tilt), 0, 0)
			return true
		end, 3.4)
		-- 1) il motore che romba e la corsia
		S.say(model, "BRRRUM!", c, 0.9)
		for i = 0, 3 do
			G.after(i * 0.2, function()
				if me.alive then
					S.fx("poof", { pos = G.pos(me) - me.facing * 2 + UP * 2, r = 1, c = SMOKE })
				end
			end, "fumo")
		end
		S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 3 })
		for i = 1, 3 do
			S.warn(S.ground(A:Lerp(B, i / 3)), 3, 0.9, c)
		end
		-- 2) la corsa con la striscia rasata
		G.after(0.9, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local strip = S.part({ size = Vector3.new(3, 0.06, 0.1), color = CUT, mat = "Grass", life = 3 })
			local seen, last = {}, A + UP * 1.5
			S.anim(0.6, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(A:Lerp(B, a))
				me.facing = dir
				local d = math.max(0.1, len * a)
				strip.Size = Vector3.new(3, 0.06, d)
				strip.CFrame = S.face(A + dir * (d / 2) + UP * 0.04, dir)
				local p = me.pos + UP * 1.5
				local hits = S.sweep(me, last, p, 2.8, 8 * k, { knock = 20, up = 35, fx = item.fx, bag = rec }, seen)
				for j = 1, #hits do
					S.show("props", hits[j], { mode = "wedge", c = GRASS, c2 = CUT, n = 10, r = 4, size = 0.3 })
					S.show("label", hits[j], { tx = "ZZZAC!", c = c })
				end
				last = p
			end, function()
				S.fade(strip, 1.5)
			end)
		end, "corsa")
		-- 3) il cesto si svuota sul nemico piu' vicino
		G.after(1.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local o = G.nearestEnemy(me.team, G.pos(me), 20)
			if not o then
				return
			end
			local spot = S.ground(G.pos(o))
			S.warn(spot, 3, 0.7, CUT)
			S.anim(0.4, function(a)
				tilt = -110 * a
			end)
			G.after(0.25, function()
				if not basket.Parent then
					return
				end
				local pile = S.part({ shape = "Ball", size = Vector3.new(2.5, 1.5, 2.5), color = GRASS, mat = "Grass", life = 2.5 })
				S.fly(pile, basket.Position, spot + UP * 0.6, 0.45, 5, function()
					local _, list = S.hit(me, spot, 3, 5 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.show("label", list[j].u, { tx = "BLEAH!", c = GRASS })
					end
					S.show("glyphs", spot + UP, { tx = "/|\\", c = CUT, n = 8, mode = "burst" })
					S.fade(pile, 1.5)
				end)
			end, "cesto")
		end, "cesto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return mow(me, t, rec)
				end,
			}
		end,
	}
end
