-- CENTAURO (stella D): i tiri normali restano. Ogni tanto parte la CAROSELLA: galoppa in cerchio
-- attorno al nemico (le zampe si alternano) scoccando tre frecce, ognuna con il suo cerchio a terra.
-- Finito il giro si ferma davanti a lui, si impenna con le zampe anteriori alte ("FATTI IN LA'!",
-- cerchio davanti) e scalcia: chi e' davanti vola lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ARROW = Color3.fromRGB(210, 180, 120)
	local DUST = Color3.fromRGB(190, 160, 120)

	local function carousel(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ARROW)
		S.hold(me, 3.6)
		local center = S.ground(G.pos(t))
		local R = 10
		local off = me.pos - center
		local a0 = math.atan2(off.Z, off.X)
		S.say(model, "AL GALOPPO!", c, 0.9)
		-- giro di galoppo (3/4 di cerchio), zampe che si alternano
		local step = 0
		S.anim(1.8, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 1.5
			local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			me.pos = S.ground(p)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			local s = math.floor(a * 12)
			if s ~= step then
				step = s
				local f = (s % 2 == 0) and 1 or -1
				S.pose(model, "LegFL", CFrame.Angles(math.rad(35 * f), 0, 0), 0.12)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-35 * f), 0, 0), 0.12)
				S.pose(model, "LegBL", CFrame.Angles(math.rad(-30 * f), 0, 0), 0.12)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(30 * f), 0, 0), 0.12)
				if s % 3 == 0 then
					S.fx("poof", { pos = me.pos, r = 1.5, c = DUST })
				end
			end
		end)
		-- tre frecce durante il giro, ognuna con il suo cerchio
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.5, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				local at = S.ground(G.pos(t))
				S.warn(at, 3, 0.6, c)
				local arrow = S.part({ size = Vector3.new(0.15, 0.15, 2.4), color = c, life = 0.8 })
				local from = me.pos + UP * ((me.height or 5) * 0.75)
				S.fly(arrow, from, at + UP * 0.5, 0.6, 3, function()
					S.remove(arrow)
					if me.alive and S.alive(rec) then
						S.hit(me, at, 3, 5 * k, { knock = 12, fx = item.fx, bag = rec })
					end
				end)
			end, "freccia")
		end
		S.seq({
			-- si impenna davanti al nemico
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local fwd = G.flatDir(me.pos, t.alive and G.pos(t) or center)
				me.facing = fwd
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.pose(model, "LegBL", CFrame.new(), 0.2)
				S.pose(model, "LegBR", CFrame.new(), 0.2)
				S.say(model, "FATTI IN LA'!", c, 0.9)
				S.warn(S.ground(me.pos + fwd * 5), 5, 0.7, c)
			end },
			-- scalcia
			{ 2.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "LegFL", CFrame.Angles(math.rad(25), 0, 0), 0.1)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(25), 0, 0), 0.1)
				local g = S.ground(me.pos + me.facing * 5)
				S.fx("quake", { pos = g, r = 6 })
				S.show("label", g + UP * 4, { tx = "PATAPUM!", c = c })
				S.hit(me, g, 5, 9 * k, { knock = 85, up = 30, fx = item.fx, bag = rec })
			end },
			{ 3.0, function()
				if model.Parent then
					S.pose(model, "LegFL", CFrame.new(), 0.3)
					S.pose(model, "LegFR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.4,
				fn = function(me, t)
					return carousel(me, t, rec)
				end,
			}
		end,
	}
end
