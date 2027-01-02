-- MONOPATTINO (stella D): carica come le altre cavalcature, ma prima una gamba spinge tre volte
-- "ZUM! ZUM! ZUM!" (una nuvoletta a ogni spinta) mentre il campanello trilla "DRIIN DRIIN!" e la corsia
-- davanti si accende (l'avviso). Poi sfreccia dritto: chi non si e' scansato viene travolto e resta a
-- girare su se stesso, con le stelline attorno alla testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELL = Color3.fromRGB(255, 230, 80)
	local LIME = Color3.fromRGB(170, 255, 60)

	local function zoom(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local c = G.fxColor(item.fx, cols[3] or LIME)
		S.hold(me, 2.4)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- la gamba che spinge
		local leg = S.part({ size = Vector3.new(0.5, 2.4, 0.5), color = cols[2] or Color3.fromRGB(40, 40, 50), life = 1.4 })
		S.anim(1.05, function(a)
			if leg.Parent and me.alive then
				local swing = math.sin(a * math.pi * 6) * 0.9
				local hip = me.pos + side * 0.9 + UP * 2.6
				leg.CFrame = CFrame.lookAt(hip, hip + dir) * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -1.2, 0)
			end
		end, function()
			S.remove(leg)
		end)
		for i = 0, 2 do
			G.after(i * 0.35, function()
				if me.alive then
					me.pos = S.ground(me.pos + dir * 1.2)
					S.fx("poof", { pos = me.pos - dir * 1.5, r = 1.2, c = Color3.fromRGB(230, 230, 230) })
					S.show("label", me.pos + UP * 4, { tx = "ZUM!", c = c, size = 0.6 })
				end
			end, "spinta")
		end
		-- corsia accesa e campanello
		local A = me.pos
		local len = math.clamp((G.pos(t) - A).Magnitude + 8, 14, 30)
		local B = S.ground(A + dir * len)
		S.say(model, "DRIIN DRIIN!", BELL, 1)
		S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 2.5 })
		for i = 1, 3 do
			S.warn(S.ground(A:Lerp(B, i / 3)), 2.6, 1.05, c)
		end
		G.after(1.1, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen = {}
			local last = A + UP * 1.5
			S.fx("dash", { model = model, c = c })
			S.anim(0.45, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(A:Lerp(B, a))
				me.facing = dir
				local p = me.pos + UP * 1.5
				local hits = S.sweep(me, last, p, 2.6, 8 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
				for j = 1, #hits do
					S.status(hits[j], "confuse", 1.5, 1, me)
					S.show("glyphs", hits[j], { tx = "*", c = BELL, n = 5, mode = "spin" })
				end
				last = p
			end, function()
				if me.alive and model.Parent then
					S.say(model, "DRIIN!", BELL, 0.6)
				end
			end)
		end, "corsa")
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.say(me.model, "DRIIN DRIIN!", BELL, 1)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.2,
				next = G.now() + 1,
				fn = function(me, t)
					return zoom(me, t, rec)
				end,
			}
		end,
	}
end
