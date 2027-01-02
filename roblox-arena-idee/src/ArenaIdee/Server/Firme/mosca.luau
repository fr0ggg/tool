-- MOSCA (stella F, evocazione): lo sciame ronza come sempre, ma ogni tanto le mosche giocano a MOSCA
-- CIECA: si mettono in fila, volano dal nemico e gli girano attorno alla testa all'altezza degli occhi,
-- sempre piu' strette, mentre a terra si chiude un cerchio (l'avviso). "MOSCA CIECA!": diventano una
-- benda nera ronzante sugli occhi, lui barcolla confuso e intanto le mosche lo pizzicano "ZZT! ZZT! ZZT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 25)
	local WING = Color3.fromRGB(200, 230, 255)
	local N = 8

	local function blindfold(me, t, rec)
		if not (me.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(70, 140, 60))
		S.hold(me, 3.2)
		S.say(me.model, "BZZZ?", WING, 0.8)
		local dots = {}
		for i = 1, N do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = i % 2 == 0 and BLACK or c, life = 3.4 })
		end
		local tight = 0 -- 0 = cerchio largo che gira, 1 = benda sugli occhi
		local start = me.pos + UP * 2
		local t0 = G.now()
		S.loop(function(dt, tt)
			if tt > 3.2 or not (t.alive and S.alive(rec)) then
				for i = 1, N do
					S.remove(dots[i])
				end
				return false
			end
			local eye = G.pos(t) + UP * ((t.height or 5) * 0.35 + 0.6)
			local r = 5 - 3.6 * tight
			for i = 1, N do
				if dots[i].Parent then
					local ang = i * math.pi * 2 / N + tt * (6 + tight * 10)
					local ring = eye + Vector3.new(math.cos(ang) * r, math.sin(tt * 20 + i) * 0.25 * (1 - tight), math.sin(ang) * r)
					-- prima volano in fila dal capo mosca fino agli occhi del nemico
					local a = math.clamp(tt * 2.2 - i * 0.06, 0, 1)
					dots[i].Position = start:Lerp(ring, S.ease.out(a))
				end
			end
			return true
		end, 3.4)
		local lock
		S.seq({
			{ 0.5, function()
				if t.alive and S.alive(rec) then
					lock = S.ground(G.pos(t))
					S.warn(lock, 3.5, 0.7, c)
					S.anim(0.7, function(a)
						tight = a * a
					end)
				end
			end },
			{ 1.2, function()
				if not (lock and S.alive(rec)) then
					return
				end
				S.show("label", lock + UP * 6, { tx = "MOSCA CIECA!", c = WING })
				local _, list = S.hit(me, lock, 3.5, 4 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "confuse", 2.2, 1, me)
					S.show("tint", o, { c = BLACK, dur = 0.6 })
					for j = 1, 3 do
						G.after(0.4 + j * 0.45, function()
							if o.alive and S.alive(rec) then
								S.show("label", G.pos(o) + UP * (3 + j), { tx = "ZZT!", c = c, size = 0.7 })
								S.hitOne(me, o, 3 * k, { knock = 6, fx = item.fx, bag = rec })
							end
						end, "mosca")
					end
				end
			end },
			{ 2.9, function()
				for i = 1, N do
					if dots[i].Parent then
						S.fly(dots[i], dots[i].Position, dots[i].Position + Vector3.new(math.random(-6, 6), 6, math.random(-6, 6)), 0.4, 1)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la mossa la fa solo la prima mosca dello sciame (le altre ronzano come sempre)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 24,
				pause = 3.2,
				fn = function(me, t)
					return blindfold(me, t, rec)
				end,
			}
		end,
	}
end
