-- CANE DEL VICINO (stella Q, summon): il cagnone salta la siepe e scorrazza per il giardino come sempre. Ogni
-- tanto pero' gli prende la CORSA DELLA FELICITA': "BAU BAU BAU!", corre in tondo attorno al nemico sempre
-- piu' veloce e sempre piu' stretto, alzando un anello di polvere e foglie (l'anello e' l'avviso) che alla
-- fine si chiude e lo spintona. Poi si ferma di colpo, la coda che va a mille, e gli salta addosso per fargli
-- le feste: "FESTA!", e lo butta a gambe all'aria. Si siede tutto contento, lingua di fuori: "ANCORA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(205, 185, 150)
	local LEAF = Color3.fromRGB(110, 170, 70)
	local HEART = Color3.fromRGB(255, 120, 160)

	local function wag(me, n, dt)
		for i = 0, n - 1 do
			G.after(i * dt, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.Angles(0, (i % 2 == 0) and 0.8 or -0.8, 0), dt * 0.8)
				end
			end, "cane_vicino coda")
		end
	end

	local function zoom(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DUST)
		local P = S.ground(G.pos(t))
		local start = S.ground(me.pos)
		local off = Vector3.new(start.X - P.X, 0, start.Z - P.Z)
		local a0 = (off.Magnitude > 0.1) and math.atan2(off.Z, off.X) or 0
		S.hold(me, 3)
		S.say(me.model, "BAU BAU BAU!", Color3.new(1, 1, 1), 0.7)
		S.warn(P, 7.5, 1.4, c)
		S.show("ring", P + UP * 0.5, { c = c, r = 7.5, n = 1 })
		local puffs = 0
		local ang = a0
		S.anim(1.4, function(a, dt)
			if not me.alive then
				return
			end
			local r = 7 - 3.5 * a
			ang = ang + (dt or 0.03) * (4 + 8 * a)
			local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
			me.pos = S.ground(P + out * r)
			me.facing = Vector3.new(-out.Z, 0, out.X)
			local want = math.floor(a * 10)
			while puffs < want do
				puffs = puffs + 1
				S.show("smoke", me.pos, { c = (puffs % 3 == 0) and LEAF or DUST, n = 2 })
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("ring", P + UP * 0.5, { c = c, r = 4, n = 2 })
			S.hit(me, P, 4, 3 * k, { knock = 6, slow = 0.8, fx = item.fx, bag = rec })
		end)
		S.seq({
			{ 1.5, function()
				if not (me.alive and t.alive) then
					return
				end
				me.facing = G.flatDir(me.pos, P)
				S.show("label", G.pos(me) + UP * 4, { tx = "!", c = HEART, size = 1.2 })
				S.warn(P, 3.2, 0.6, HEART)
				wag(me, 6, 0.1)
			end },
			{ 2.1, function()
				if not me.alive then
					return
				end
				local from = me.pos
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.hover = math.sin(a * math.pi) * 4
					end
				end, function()
					me.hover = 0
					if not me.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "FESTA!", c = HEART, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = HEART, c2 = LEAF, n = 10 })
					S.hit(me, P, 3.2, 8 * k, { knock = 12, up = 14, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.7, function()
				if me.alive then
					S.say(me.model, "ANCORA?", HEART, 0.7)
					wag(me, 3, 0.15)
				end
			end },
			{ 3.0, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.new(), 0.2)
				end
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
				pause = 3,
				fn = function(me, t)
					return zoom(me, t, rec)
				end,
			}
		end,
	}
end
