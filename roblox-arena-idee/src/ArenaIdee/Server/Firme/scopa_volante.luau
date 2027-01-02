-- SCOPA VOLANTE (stella C): la scopa fa un giro veloce attorno al nemico lasciando una scia di stelline,
-- e il suo giro resta disegnato per terra (l'avviso). Poi abbassa la saggina e SPAZZA a spirale verso
-- il centro: chi c'e' dentro viene ammucchiato come polvere ("ETCIU'!"). Infine compare una paletta
-- gigante che si ribalta e lancia via il mucchio: "VIA LA POLVERE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STAR = Color3.fromRGB(255, 230, 120)
	local DUST = Color3.fromRGB(190, 175, 150)
	local PAN = Color3.fromRGB(80, 140, 200)

	local function sweep(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors and item.colors[3]) or STAR)
		S.hold(me, 3.4)
		local center = S.ground(G.pos(t))
		local r = 7 * math.max(1, math.sqrt(item.size or 1))
		local a0 = math.atan2(me.pos.Z - center.Z, me.pos.X - center.X)
		local hover0 = me.hover
		S.say(model, "SWISH!", c, 0.6)
		S.warn(center, r, 1.1, c)
		-- 1) giro attorno con le stelline
		S.anim(1.1, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 2
			local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
			me.pos = S.ground(p)
			me.hover = 3
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			if math.random() < 0.3 then
				S.show("sparkle", p + UP * 3, { c = c, n = 4 })
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			-- 2) spazzata a spirale: chi e' dentro viene ammucchiato al centro
			S.say(model, "SPAZZA SPAZZA!", c, 0.8)
			local hitOnce = {}
			S.anim(0.8, function(a)
				if not me.alive then
					return
				end
				local ang = a0 + a * math.pi * 3
				local rr = r * (1 - a * 0.8)
				local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr
				me.pos = S.ground(p)
				me.hover = 1
				me.facing = G.flatDir(p, center)
				S.fx("poof", { pos = S.ground(p), r = 1.2, c = DUST })
				for _, e in ipairs(G.targets(me.team, center + UP * 1.5, r)) do
					local o = e.u
					local tp = G.pos(o)
					G.pull(o, Vector3.new(center.X - tp.X, 0, center.Z - tp.Z) * 0.25)
					if not hitOnce[o] then
						hitOnce[o] = true
						S.hitOne(me, o, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						S.say(tp + UP * 3, "ETCIU'!", DUST, 0.7)
					end
				end
			end, function()
				me.hover = hover0
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- 3) la paletta che si ribalta (avviso: il mucchio di polvere al centro, 0,6 s)
				S.show("smoke", center, { c = DUST, n = 10 })
				S.warn(center, 4, 0.6, PAN)
				local pan = S.part({ size = Vector3.new(5, 0.3, 4), color = PAN, life = 1.6 })
				local side = G.flatDir(me.pos, center)
				local hinge = center - side * 2.5
				S.anim(0.9, function(a)
					if pan.Parent then
						local tilt = (a < 0.65) and 0 or ((a - 0.65) / 0.35) * math.rad(-110)
						pan.CFrame = S.face(hinge + UP * 0.2, side) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, 0, -2)
					end
				end, function()
					S.fade(pan, 0.4)
					if not (me.alive and S.alive(rec)) then
						return
					end
					local list = G.targets(me.team, center + UP * 1.5, 4)
					S.hit(me, center + UP * 1.5, 4, 8 * k, { knock = 10, fx = item.fx, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, side * 60 + UP * 55)
					end
					S.show("label", center + UP * 4, { tx = "VIA LA POLVERE!", c = c })
					S.show("glyphs", center + UP * 2, { tx = "*", c = c, mode = "burst", n = 12 })
				end)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3.2,
				fn = function(me, t)
					return sweep(me, t, rec)
				end,
			}
		end,
	}
end
