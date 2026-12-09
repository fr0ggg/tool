-- IPPOGRIFO (stella E, cavalcatura): carica e vola come sempre. La sua mossa e' l'INCHINO: sale in aria,
-- si ferma sopra il nemico e si inchina con le ali aperte (fumetto "..."). La sua ombra scura cresce a
-- terra (l'avviso) e dalle ali cadono piume che girano attorno al punto. Poi scende a artigli tesi e
-- all'atterraggio graffia tre solchi nel terreno e solleva una ventata di piume che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRONZE = Color3.fromRGB(190, 130, 60)
	local FEATHER = Color3.fromRGB(235, 230, 215)
	local SHADOW = Color3.fromRGB(40, 40, 50)

	local function bow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors or {})[3] or BRONZE)
		S.hold(me, 2.8)
		local hover0 = me.hover or 0
		local from = me.pos
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(from, tp)
		-- 1) sale sopra il nemico
		S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(60)), 0.3)
		S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-60)), 0.3)
		S.anim(0.6, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(tp - dir * 2, a))
				me.hover = hover0 + (14 - hover0) * S.ease.out(a)
				me.facing = dir
			end
		end)
		-- l'ombra che cresce (avviso) e le piume che girano attorno
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = SHADOW, transp = 0.4, life = 2 })
		S.warn(tp, 6, 1.5, c)
		local feathers = {}
		for i = 1, 6 do
			feathers[i] = S.part({ size = Vector3.new(0.2, 0.05, 1), color = FEATHER, life = 2.4 })
		end
		S.anim(1.5, function(a)
			if shadow.Parent then
				local r = 1 + 9 * a
				shadow.Size = Vector3.new(0.1, r, r)
				shadow.CFrame = CFrame.new(tp + UP * 0.08) * CFrame.Angles(0, 0, math.rad(90))
			end
			for i = 1, 6 do
				local f = feathers[i]
				if f.Parent then
					local ang = i * math.pi / 3 + a * 6
					local p = tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (5.5 - a * 1.5) + UP * (12 * (1 - a) + 0.5)
					f.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(ang * 3) * 0.6, ang, 0)
				end
			end
		end)
		-- 2) l'inchino
		G.after(0.6, function()
			if me.alive and model.Parent then
				S.pose(model, "Head", CFrame.Angles(math.rad(45), 0, 0), 0.3)
				S.say(model, "...", FEATHER, 0.7)
			end
		end, "inchino")
		-- 3) picchiata e atterraggio
		G.after(1.5, function()
			S.remove(shadow)
			if not (me.alive and S.alive(rec)) then
				return
			end
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.15)
				S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-20)), 0.15)
				S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(20)), 0.15)
			end
			local h0 = me.hover
			S.anim(0.25, function(a)
				if me.alive then
					me.pos = S.ground((tp - dir * 2):Lerp(tp, a))
					me.hover = h0 * (1 - a * a)
				end
			end, function()
				me.hover = hover0
				for i = 1, 6 do
					S.remove(feathers[i])
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.hit(me, tp, 3, 9 * k, { knock = 20, up = 15, fx = item.fx, bag = rec })
				S.hit(me, tp, 6, 4 * k, { knock = 70, fx = item.fx, bag = rec })
				-- tre solchi degli artigli
				local side = Vector3.new(-dir.Z, 0, dir.X)
				for i = -1, 1 do
					local mark = S.part({ size = Vector3.new(0.4, 0.1, 5), color = SHADOW, life = 2.5 })
					mark.CFrame = S.face(tp + side * (i * 1.2) + dir * 1.5 + UP * 0.06, dir)
					S.fade(mark, 2.4)
				end
				S.show("props", tp + UP * 2, { mode = "wedge", c = FEATHER, c2 = c, n = 14, r = 7, size = 0.5 })
				S.show("ring", tp, { c = FEATHER, r = 7 })
				S.show("label", tp + UP * 5, { tx = "FRUSSH!", c = c })
				S.shake(tp, 1.5)
			end)
		end, "picchiata")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return bow(me, t, rec)
				end,
			}
		end,
	}
end
