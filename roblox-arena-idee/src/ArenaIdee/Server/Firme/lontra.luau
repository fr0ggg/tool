-- LONTRA (stella E, creature): le due lontre mordono come sempre. Ogni tanto una si ferma, si gira a
-- pancia all'aria (zampette in su) e batte un sasso sulla pancia: "TOC TOC!". Sotto il nemico si
-- accende il cerchio e il sasso parte ad arco: "SPLASH!". Se la sua compagna e' stata ferita (o non
-- c'e' piu'), la lontra si arrabbia ("GRRR!", tutta rossa) e tira DUE sassi invece di uno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 130, 140)
	local ANGRY = Color3.fromRGB(255, 70, 50)
	local LEGS = { "LegFL", "LegFR", "LegBL", "LegBR" }

	local function legs(me, ang)
		for i = 1, 4 do
			S.pose(me.model, LEGS[i], CFrame.Angles(ang, 0, 0), 0.2)
		end
	end

	local function throw(me, rec, t, k, c, delay, off)
		G.after(delay, function()
			if not (me.alive and S.alive(rec) and t.alive) then
				return
			end
			local to = S.ground(G.pos(t) + off)
			S.warn(to, 2.5, 0.6, c)
			local belly = me.pos + UP * (S.height(me.model) + 0.6)
			local stone = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.9), cf = CFrame.new(belly), color = STONE, mat = "Slate", life = 1.6 })
			-- TOC TOC sulla pancia, poi il lancio (dopo l'avviso)
			S.anim(0.6, function(a)
				if stone.Parent and me.alive then
					stone.CFrame = CFrame.new(me.pos + UP * (S.height(me.model) + 0.6 + math.abs(math.sin(a * math.pi * 3)) * 0.8))
				end
			end, function()
				if not (stone.Parent and me.alive) then
					S.remove(stone)
					return
				end
				S.fly(stone, stone.Position, to + UP * 0.5, 0.35, 4, function()
					S.remove(stone)
					if me.alive and S.alive(rec) then
						S.show("label", to + UP * 3, { tx = "SPLASH!", c = c, size = 0.8 })
						S.fx("pop", { pos = to + UP, r = 2, c = Color3.fromRGB(120, 190, 255) })
						S.hit(me, to, 2.5, 5 * k, { knock = 18, fx = rec.item.fx, bag = rec })
					end
				end, 2)
			end)
		end, "lontra")
	end

	local function partnerHurt(me, rec)
		local list = rec.otters or {}
		for i = 1, #list do
			local o = list[i]
			if o ~= me then
				if not o.alive then
					return true
				end
				local hp, max = G.getHp(o)
				if hp < max * 0.95 then
					return true
				end
			end
		end
		return false
	end

	local function belly(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local angry = partnerHurt(me, rec)
		local c = angry and ANGRY or G.fxColor(item.fx, Color3.fromRGB(120, 190, 255))
		S.hold(me, 1.8)
		legs(me, -1.3)
		S.say(me.model, angry and "GRRR! TOC TOC!" or "TOC TOC!", c, 1)
		if angry then
			S.show("tint", me.model, { c = ANGRY, dur = 1.6 })
		end
		throw(me, rec, t, k, c, 0, Vector3.new())
		if angry then
			throw(me, rec, t, k, c, 0.5, Vector3.new(math.random(-2, 2), 0, math.random(-2, 2)))
		end
		G.after(1.6, function()
			if me.alive and me.model then
				legs(me, 0)
			end
		end, "lontra")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.otters = rec.otters or {}
			rec.otters[#rec.otters + 1] = u
			u.special = {
				every = 4.5,
				range = 26,
				pause = 1.8,
				fn = function(me, t)
					return belly(me, t, rec)
				end,
			}
		end,
	}
end
