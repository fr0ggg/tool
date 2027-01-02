-- ASINO (stella D, cavalcatura): carica come sempre, ma ogni tanto fa il testardo: "IIH-OOH!", gira
-- le spalle al nemico, indietreggia fino a lui e si pianta pestando gli zoccoli ("NO!"). A terra,
-- dietro di lui, si accende il cerchio: poi scalcia con entrambe le zampe di dietro e spedisce
-- lontanissimo chi c'e' ("SBANG!"). Per due secondi resta piantato: chi prova ad avvicinarsi
-- (cerchio di mezzo secondo) si prende un'altra doppia zoccolata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(200, 170, 120)
	local WHITE = Color3.new(1, 1, 1)

	local function buck(me, rec, spot, away, dmg)
		local model = me.model
		if not (me.alive and model and model.Parent and S.alive(rec)) then
			return
		end
		me.facing = away
		S.pose(model, "LegBL", CFrame.Angles(math.rad(-80), 0, 0), 0.08)
		S.pose(model, "LegBR", CFrame.Angles(math.rad(-80), 0, 0), 0.08)
		local _, list = S.hit(me, spot, 5, dmg, { knock = 0, fx = rec.item.fx, bag = rec })
		for i = 1, #list do
			local o = list[i].u
			G.knock(o, -away * 110 + UP * 55)
			S.show("label", G.pos(o) + UP * 3, { tx = "SBANG!", c = WHITE })
			S.show("glyphs", o, { tx = "*", c = DUST, n = 4, mode = "burst" })
		end
		S.fx("blast", { pos = spot, r = 5, c = DUST })
		S.shake(spot, 2)
		S.seq({ { 0.35, function()
			if model.Parent then
				S.pose(model, "LegBL", CFrame.new(), 0.25)
				S.pose(model, "LegBR", CFrame.new(), 0.25)
			end
		end } })
	end

	local function stubborn(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		S.hold(me, 3.4)
		S.say(model, "IIH-OOH!", WHITE, 1)
		local tp = G.pos(t)
		local away = G.flatDir(tp, me.pos)
		local from = me.pos
		local gap = Vector3.new(tp.X - from.X, 0, tp.Z - from.Z).Magnitude
		local to = S.ground(from - away * math.max(0, gap - 5))
		local spot = S.ground(to - away * 3.5)
		-- indietreggia verso il nemico, di spalle
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(to, a))
				me.facing = away
			end
		end)
		S.warn(spot, 5, 1.1, DUST)
		local counter = false
		S.seq({
			{ 0.6, function()
				if me.alive and model.Parent then
					S.pose(model, "LegFL", CFrame.Angles(math.rad(25), 0, 0), 0.1)
					S.pose(model, "LegFR", CFrame.Angles(math.rad(-25), 0, 0), 0.1)
					S.fx("thud", { pos = me.pos, r = 2 })
					S.say(model, "NO!", WHITE, 0.6)
				end
			end },
			{ 1.1, function()
				if model.Parent then
					S.pose(model, "LegFL", CFrame.new(), 0.2)
					S.pose(model, "LegFR", CFrame.new(), 0.2)
				end
				buck(me, rec, spot, away, 12 * k)
			end },
		})
		-- resta piantato: di spalle, e chi si avvicina prende un'altra zoccolata
		S.loop(function(dt, tt)
			if not (me.alive and S.alive(rec)) or tt > 3.3 then
				return false
			end
			me.facing = away
			if tt > 1.5 and not counter then
				local near = S.targets(me.team, me.pos, 6)
				if near[1] then
					counter = true
					local back = S.ground(me.pos - away * 3.5)
					S.warn(back, 5, 0.5, DUST)
					S.say(model, "IIH!", WHITE, 0.5)
					S.seq({ { 0.5, function()
						buck(me, rec, back, away, 8 * k)
					end } })
				end
			end
			return true
		end, 3.5)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 22,
				pause = 3.4,
				fn = function(me, t)
					return stubborn(me, t, rec)
				end,
			}
		end,
	}
end
