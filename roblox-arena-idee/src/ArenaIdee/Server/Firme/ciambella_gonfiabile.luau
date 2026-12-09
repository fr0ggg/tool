-- CIAMBELLA GONFIABILE (stella G, cavalcatura): rimbalza e schiaccia come sempre. Ogni tanto gioca al
-- LANCIO DEGLI ANELLI: si alza girando su se stessa, vola ad arco sopra il nemico (il cerchio rosa segna
-- dove cadra') e gli si infila attorno alla vita: "CENTRO!", lui resta incastrato. Poi la ciambella si
-- gonfia ancora di piu' e fa "BOING! BOING!!": due rimbalzi che lo sparano sempre piu' in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 180)
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function toss(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		S.hold(me, 3.1)
		local from = me.pos
		local spot = S.ground(G.pos(t))
		local h0 = me.hover or 0
		S.say(model, "LANCIO DEGLI ANELLI!", c, 0.8)
		S.warn(spot, 4, 0.9, c)
		S.show("spot", spot, { c = c, r = 3, dur = 0.9 })
		S.seq({
			{ 0.15, function()
				if not me.alive then
					return
				end
				-- vola ad arco girando su se stessa
				S.anim(0.75, function(a)
					if not me.alive then
						return
					end
					me.pos = from:Lerp(spot, a)
					me.hover = h0 + 12 * 4 * a * (1 - a)
					local ang = a * math.pi * 6
					me.facing = Vector3.new(math.cos(ang), 0, math.sin(ang))
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.hover = h0
					S.show("label", spot + UP * 6, { tx = "CENTRO!", c = WHITE, size = 1.2 })
					S.show("confetti", spot + UP * 3, { c = c, c2 = WHITE, n = 10 })
					local _, list = S.hit(me, spot, 4, 6 * k, { knock = 2, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, me)
					end
					S.warn(spot, 4.5, 0.6, c)
				end)
			end },
		})
		-- due rimbalzi, il secondo piu' alto
		local bounces = { { 1.5, 4, 25, "BOING!" }, { 2.2, 7, 40, "BOING!!" } }
		for b = 1, 2 do
			local bb = bounces[b]
			G.after(bb[1], function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, bb[4], c, 0.5)
				S.fx("thud", { pos = spot, r = 4 })
				S.show("ring", spot, { c = c, r = 4.5, dur = 0.4 })
				S.hit(me, spot, 4.5, (b == 1 and 4 or 6) * k, { knock = 6, up = bb[3], fx = item.fx, bag = rec })
				if b == 1 then
					S.warn(spot, 4.5, 0.6, c)
				end
				S.anim(0.45, function(a)
					if me.alive then
						me.hover = h0 + bb[2] * 4 * a * (1 - a)
					end
				end)
			end, "ciambella boing")
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 26, pause = 3, fn = function(me, t)
				return toss(me, t, rec)
			end }
		end,
	}
end
