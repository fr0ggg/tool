-- GO KART (stella C): il kart gira attorno al nemico in una derapata lunghissima, disegnando per terra un
-- cerchio di segni di gomma; le scintille sotto le ruote cambiano colore a ogni mezzo giro (la barra
-- "TURBO" si riempie). Quando e' carico, la corsia si accende (l'avviso) e "TURBO!": una fiammata blu
-- dietro e il kart sfreccia dritto attraverso il cerchio travolgendo chi c'e' dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TYRE = Color3.fromRGB(30, 30, 30)
	local BLUE = Color3.fromRGB(60, 140, 255)

	local function drift(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local sparks = { cols[3] or Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 130, 40), Color3.fromRGB(200, 80, 255) }
		local c = G.fxColor(item.fx, BLUE)
		S.hold(me, 3.2)
		local center = S.ground(G.pos(t))
		local r = 8
		local a0 = math.atan2(me.pos.Z - center.Z, me.pos.X - center.X)
		S.say(model, "SKRRRR!", sparks[1], 0.7)
		S.show("meter", model, { tx = "TURBO", c = sparks[3], dur = 1.4 })
		local marks = 0
		local nextMark = 0
		local endP, endAng
		S.anim(1.4, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 2.5
			local p = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r)
			local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			me.pos = p
			-- di traverso: il muso guarda un po' verso il centro
			me.facing = (tang + G.flatDir(p, center) * 0.7).Unit
			endP, endAng = p, ang
			if a >= nextMark and marks < 10 then
				nextMark = a + 0.1
				marks = marks + 1
				local m = S.part({ size = Vector3.new(0.6, 0.06, 2.4), cf = CFrame.lookAt(p + UP * 0.04, p + UP * 0.04 + tang), color = TYRE, transp = 0.2, life = 3.2 })
				S.fade(m, 3)
				local lvl = math.min(3, 1 + math.floor(a * 3))
				S.show("sparkle", p + UP * 0.5, { c = sparks[lvl], n = 6 })
			end
		end, function()
			if not (me.alive and S.alive(rec) and endP) then
				return
			end
			-- turbo: dritto attraverso il centro
			local dir = G.flatDir(endP, center)
			local from = endP
			local goal = S.ground(center + dir * r)
			for i = 1, 4 do
				S.warn(S.ground(from:Lerp(goal, i / 4)), 2.5, 0.5, c)
			end
			S.say(model, "TURBO!", c, 0.7)
			local flame = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 2.6), color = c, neon = true, transp = 0.2, life = 1.2 })
			me.facing = dir
			S.anim(0.5, function(a)
				if flame.Parent and me.alive then
					local s = 1 + math.sin(a * 30) * 0.3
					flame.Size = Vector3.new(1.4 * s, 1.4 * s, 2.6 * s)
					flame.CFrame = CFrame.lookAt(me.pos + UP * 0.8 - dir * 2.2, me.pos + UP * 0.8 - dir * 3)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					S.remove(flame)
					return
				end
				S.fx("dash", { model = model, c = c })
				local seen = {}
				local prev = from
				S.anim(0.35, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from:Lerp(goal, a))
					me.pos = p
					me.facing = dir
					if flame.Parent then
						flame.CFrame = CFrame.lookAt(p + UP * 0.8 - dir * 2.2, p + UP * 0.8 - dir * 3)
					end
					local got = S.sweep(me, prev + UP, p + UP, 2.4, 10 * k, { knock = 60, up = 25, fx = item.fx, bag = rec }, seen)
					for i = 1, #got do
						S.show("label", got[i], { tx = "SORPASSO!", c = c })
					end
					prev = p
				end, function()
					S.fade(flame, 0.3)
				end)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 3,
				fn = function(me, t)
					return drift(me, t, rec)
				end,
			}
		end,
	}
end
