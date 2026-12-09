-- ELEMENTALE (stella H, summon): lo spirito d'energia lancia le sue scariche come sempre, ma ogni tanto si
-- divide in tre: attorno a lui girano una sfera di FUOCO, una di GHIACCIO e una di FULMINE ("TRE IN UNO!").
-- Le lancia una dopo l'altra sul nemico, ognuna col suo cerchio colorato: il fuoco scoppia e brucia, il
-- ghiaccio lo inchioda lento, il fulmine cade dal cielo e lo stordisce. Poi lo spirito torna intero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local KINDS = {
		{ c = Color3.fromRGB(255, 110, 40), tx = "FUOCO!" },
		{ c = Color3.fromRGB(140, 220, 255), tx = "GHIACCIO!" },
		{ c = Color3.fromRGB(255, 240, 90), tx = "FULMINE!" },
	}

	local function trio(me, t, rec)
		if me.trio or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		me.trio = true
		S.hold(me, 2.6)
		local H = S.height(me.model)
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.say(me.model, "TRE IN UNO!", item.colors[2] or KINDS[3].c, 0.9)
		S.show("sparkle", me, { c = item.colors[1] or KINDS[2].c, n = 14 })
		local orbs = {}
		for i = 1, 3 do
			orbs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = KINDS[i].c, neon = true, transp = 0.1, life = 3 })
		end
		local thrown = {}
		S.loop(function(dt, tt)
			if not (me.alive and S.alive(rec)) or tt > 1.9 then
				return false
			end
			local alive = false
			for i = 1, 3 do
				if not thrown[i] and orbs[i].Parent then
					alive = true
					local a = tt * 5 + i * math.pi * 2 / 3
					orbs[i].CFrame = CFrame.new(me.pos + UP * (H * 0.6) + Vector3.new(math.cos(a) * 3, math.sin(tt * 4 + i) * 0.6, math.sin(a) * 3))
				end
			end
			return alive
		end, 2)
		for i = 1, 3 do
			G.after(0.4 + (i - 1) * 0.45, function()
				local o = orbs[i]
				thrown[i] = true
				if not (S.alive(rec) and me.alive and t.alive and o.Parent) then
					S.remove(o)
					return
				end
				local kc = KINDS[i].c
				local P = S.ground(G.pos(t))
				S.warn(P, R, 0.6, kc)
				local from = o.Position
				local arc = (i == 3) and 10 or 5
				S.fly(o, from, P + UP * 0.8, 0.6, arc, function()
					S.remove(o)
					if not (S.alive(rec) and me.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = KINDS[i].tx, c = kc, size = 0.9 })
					if i == 1 then
						S.fx("blast", { c = kc, pos = P, r = R })
						S.hit(me, P, R, 5 * k, { knock = 15, burn = 2, fx = item.fx, bag = rec })
					elseif i == 2 then
						S.fx("spikes", { c = kc, pos = P, r = R })
						S.hit(me, P, R, 4 * k, { knock = 0, slow = 2, freeze = 0.6, fx = item.fx, bag = rec })
					else
						S.fx("bolt", { big = true, c = kc, from = P + UP * 30, to = P })
						S.shake(P, 3)
						S.hit(me, P, R + 1, 7 * k, { knock = 25, up = 10, stun = 0.6, fx = item.fx, bag = rec })
					end
				end)
			end, "elementale")
		end
		G.after(2.4, function()
			me.trio = nil
			if me.model and me.model.Parent then
				S.fx("pulse", { c = item.colors[1] or KINDS[2].c, pos = me.pos + UP * (H * 0.5), r = 3 })
			end
		end, "elementale")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 36,
				pause = 1.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return trio(me, t, rec)
				end,
			}
		end,
	}
end
