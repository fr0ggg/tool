-- MATRIOSKA (stella E, evocazione): arriva una bambolina di legno dipinta, grande e tonda. "TOC!": la sua
-- meta' di sopra salta via girando e ne esce una piu' piccola, che a sua volta si apre... fino a cinque.
-- Ognuna parte appena esce, e piu' e' piccola piu' corre veloce. L'ultima e' minuscola: arriva ai piedi
-- del nemico, un cerchietto avvisa e lei gli morde le caviglie ("GNAM!") rallentandolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 50, 50)
	local GOLD = Color3.fromRGB(240, 190, 70)
	local SCALE = { 1.5, 1.15, 0.85, 0.6, 0.4 }
	local SPEED = { 11, 15, 20, 26, 32 }
	local SAY = { "TOC!", "ECCOMI!", "ANCORA UNA!", "E POI IO!", "MINI!" }

	local function nibble(me, t, rec)
		local item = rec.item
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local tp = S.ground(G.pos(t))
		S.hold(me, 0.9)
		S.warn(tp, 2.6, 0.55, c)
		S.say(me.model, "GRRR...", c, 0.5)
		S.seq({ { 0.55, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			me.pos = S.ground(me.pos:Lerp(tp, 0.6))
			S.show("label", tp + UP * 3, { tx = "GNAM!", c = c })
			local _, list = S.hit(me, tp, 2.6, 5 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				S.say(G.pos(list[i].u) + UP * 3, "AHI, LA CAVIGLIA!", Color3.new(1, 1, 1), 0.8)
			end
		end } })
		return true
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 12
			rec.expires = G.now() + 12
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local paint = item.colors[1] or RED
			local hp = (item.p and item.p.hp) or 50
			local dolls = {}
			local function pop(i, at)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local d = S.summon(u, item, { pos = at, scale = SCALE[i], hp = hp * (1.2 - i * 0.15), speed = SPEED[i], atk = "bite", life = 11, rec = rec })
				if not d then
					return
				end
				dolls[i] = d
				S.hold(d, 0.45)
				if d.model then
					S.say(d.model, SAY[i], paint, 0.7)
					S.grow(d.model, SCALE[i] * 0.4, SCALE[i], 0.3)
				end
				if i == #SCALE then
					d.special = { every = 1.8, range = 6, pause = 0.9, fn = function(me, t)
						return nibble(me, t, rec)
					end }
				end
			end
			local function open(i)
				local d = dolls[i]
				if not (d and d.alive and d.model and S.alive(rec)) then
					return
				end
				-- la meta' di sopra salta via girando
				local h = d.height or 3
				local top = d.pos + UP * h * 0.75
				local cap = S.part({ shape = "Ball", size = Vector3.new(h * 0.55, h * 0.45, h * 0.55), color = paint, mat = "Wood", life = 1.6 })
				local side = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1))
				S.fly(cap, top, S.ground(d.pos + side * (h + 1.5)) + UP * 0.3, 0.6, h + 2, function()
					S.fade(cap, 0.4)
				end, 2)
				S.fx("pop", { pos = top, r = 1.5, c = GOLD })
				S.hold(d, 0.4)
				pop(i + 1, S.ground(d.pos + (d.facing or dir) * 1.5))
			end
			pop(1, S.ground(spot))
			S.fx("spawn", { pos = S.ground(spot), r = 3, c = paint })
			S.seq({
				{ 0.5, function() open(1) end },
				{ 0.85, function() open(2) end },
				{ 1.2, function() open(3) end },
				{ 1.55, function() open(4) end },
			})
		end,
	}
end
