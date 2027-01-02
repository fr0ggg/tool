-- TACCHINO (stella F, evocazione): il tacchino carica come sempre. Ogni tanto punta un nemico e gli corre
-- tutto attorno gloglottando "GLU GLU GLU!", piantando a terra una piuma a ogni passo: il recinto di piume
-- (e il cerchio viola) e' l'avviso. Chiuso il giro gonfia il petto, "GLUUUUU!": le piume schizzano tutte
-- insieme verso il centro e chi e' rimasto nel recinto gira su se stesso confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 40)
	local BRONZE = Color3.fromRGB(150, 95, 45)
	local N = 8

	local function fence(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 110, 255))
		local center = S.ground(G.pos(t))
		local R = math.clamp(6 * (item.size or 1), 5, 9)
		local start = me.pos
		local a0 = math.atan2(start.Z - center.Z, start.X - center.X)
		S.hold(me, 2.4)
		S.say(model, "GLU GLU GLU!", RED, 1.1)
		S.warn(center, R, 1.35, c)
		S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.15)
		local feathers = {}
		-- il giro di corsa attorno al nemico, una piuma ogni ottavo di giro
		S.anim(1.1, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 2
			local p = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
			me.pos = p
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			if a * N >= #feathers + 1 and #feathers < N then
				local col = (#feathers % 2 == 0) and (item.colors[1] or BRONZE) or (item.colors[2] or RED)
				local look = CFrame.lookAt(p + UP * 1.2, center + UP * 1.2)
				feathers[#feathers + 1] = S.part({ size = Vector3.new(0.25, 2.4, 0.9), cf = look * CFrame.Angles(math.rad(-20), 0, 0), color = col, mat = "Fabric", life = 2.6 })
			end
		end)
		S.seq({
			{ 1.15, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.12)
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-50)), 0.12)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(50)), 0.12)
				end
			end },
			{ 1.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", center + UP * 6, { tx = "GLUUUUU!", c = RED, size = 1.4 })
				for i = 1, #feathers do
					local f = feathers[i]
					if f.Parent then
						S.fly(f, f.Position, center + UP * 1.5, 0.25, 1, function()
							S.fade(f, 0.3)
						end, 1)
					end
				end
				G.after(0.25, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("poof", { pos = center + UP, r = R * 0.6, c = item.colors[1] or BRONZE })
					local n, list = S.hit(me, center, R, 9 * k, { knock = 8, up = 10, fx = item.fx, bag = rec })
					for i = 1, math.min(#list, 4) do
						local o = list[i].u
						S.status(o, "confuse", 1.6, 1, me)
						S.show("glyphs", o, { tx = "?", c = c, n = 4, mode = "swirl", dur = 1.6 })
					end
					if n == 0 then
						S.say(model, "GLU?", RED, 0.8)
					end
				end, "tacchino piume")
			end },
			{ 1.9, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
					S.pose(model, "WingL", CFrame.new(), 0.2)
					S.pose(model, "WingR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return fence(me, t, rec)
				end,
			}
		end,
	}
end
