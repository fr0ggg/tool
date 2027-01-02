-- MACCHINISTA (stella R, mount): "Tutti a bordo!" e la locomotiva a vapore travolge tutto come sempre. Ogni
-- tanto pero' il macchinista frena per il RIFORNIMENTO: accanto al nemico spunta la vecchia torre
-- dell'acqua sulle sue quattro gambe, il macchinista tira la catenella e il beccuccio si abbassa sopra di
-- lui (il cerchio e' l'avviso): "SCROSCIO!", una cascata che lo inzuppa e lo rallenta. L'ultima goccia
-- gigante si stacca, "PLOF!", e il macchinista guarda l'orologio da taschino: "PARTENZA IN ORARIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(140, 90, 55)
	local WATER = Color3.fromRGB(80, 170, 240)
	local IRON = Color3.fromRGB(70, 70, 75)
	local GOLD = Color3.fromRGB(230, 190, 70)

	local function refill(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = S.ground(P + side * 5)
		local L = 3
		local legs = {}
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			legs[i] = S.part({ size = Vector3.new(0.5, 8, 0.5), color = WOOD, mat = "Wood", life = L })
			legs[i].CFrame = CFrame.new(T + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.8 + UP * 4)
		end
		local tank = S.part({ shape = "Cylinder", size = Vector3.new(4, 5, 5), color = item.colors[2] or WOOD, mat = "Wood", life = L })
		tank.CFrame = CFrame.new(T + UP * 10) * CFrame.Angles(0, 0, math.pi / 2)
		local cap = S.part({ shape = "Ball", size = Vector3.new(5.4, 2, 5.4), color = item.colors[1] or IRON, life = L })
		cap.CFrame = CFrame.new(T + UP * 12.2)
		local spout = S.part({ size = Vector3.new(0.9, 0.9, 5), color = IRON, mat = "Metal", life = L })
		local st = { ang = 1.2, rise = 0 }
		S.loop(function()
			if not spout.Parent then
				return false
			end
			local hinge = CFrame.lookAt(T + UP * 9, T - side * 5 + UP * 9) * CFrame.Angles(st.ang, 0, 0)
			spout.CFrame = hinge * CFrame.new(0, 0, -2.5)
			return true
		end, L)
		S.say(model, "RIFORNIMENTO!", GOLD, 0.7)
		S.anim(0.5, function(a)
			st.ang = 1.2 - 1.5 * S.ease.out(a)
		end)
		S.warn(P, 3.4, 0.9, c)
		local col
		G.after(0.9, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(P + UP * 9, "SCROSCIO!", WATER, 0.6)
			col = S.part({ shape = "Cylinder", size = Vector3.new(7, 2.4, 2.4), color = WATER, transp = 0.3, life = 1 })
			col.CFrame = CFrame.new(P + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2)
			S.fx("geyser", { c = WATER, pos = P, r = 3 })
			S.hit(me, P, 3.4, 7 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = rec })
		end, "macchinista scroscio")
		G.after(1.5, function()
			if col then
				S.fade(col, 0.2)
			end
			S.anim(0.2, function(a)
				st.ang = -0.3 + 0.25 * a
			end)
			S.warn(P, 2.5, 0.6, c)
			local drop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.8, 1.4), color = WATER, transp = 0.15, life = 1 })
			S.anim(0.6, function(a)
				local s = 1 + a
				drop.Size = Vector3.new(1.4 * s, 1.8 * s, 1.4 * s)
				drop.CFrame = CFrame.new(P + UP * (7.5 - a * a * 6))
			end, function()
				if S.alive(rec) and me.alive then
					S.show("label", P + UP * 5, { tx = "PLOF!", c = WATER, size = 1.1 })
					S.hit(me, P, 2.5, 4 * k, { knock = 8, up = 8, fx = item.fx, bag = rec })
				end
				S.fade(drop, 0.15)
			end)
		end, "macchinista goccia")
		G.after(2.3, function()
			if not (model.Parent and me.alive) then
				return
			end
			local watch = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = GOLD, mat = "Metal", life = 0.8 })
			watch.CFrame = S.face(me.pos + UP * 7, d) * CFrame.Angles(0, math.pi / 2, 0)
			S.say(model, "PARTENZA IN ORARIO!", GOLD, 0.7)
			for i = 1, 4 do
				S.fade(legs[i], 0.4)
			end
			S.fade(tank, 0.4)
			S.fade(cap, 0.4)
			S.fade(spout, 0.4)
		end, "macchinista orologio")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 3,
				next = G.now() + 0.3,
				fn = function(me, t)
					return refill(me, t, rec)
				end,
			}
		end,
	}
end
