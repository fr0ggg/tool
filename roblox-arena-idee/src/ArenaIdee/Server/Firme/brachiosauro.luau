-- BRACHIOSAURO (stella E, cavalcatura): il gigante buono porta tutti in groppa come sempre. In piu'
-- ogni tanto fa la GRU: "HUUUM...", piega la testa e il collo si allunga a snodi verso il nemico, con
-- un'ombra che si allarga a terra (avviso). Le fauci si chiudono: "GNAM!". Lo solleva in alto, fa una
-- giravolta col collo intorno a se' ("UNO... DUE...") e lo lancia lontano: "VOLA!". Se manca: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(30, 40, 30)
	local WHITE = Color3.new(1, 1, 1)
	local N = 6

	local function headPos(model)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Motor6D") and d.Name == "Head" and d.Part1 then
				return d.Part1.Position
			end
		end
		return S.cf(model).Position + UP * S.height(model) * 0.9
	end

	local function crane(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(110, 160, 90)
		local tp = S.ground(G.pos(t))
		local away = G.flatDir(me.pos, tp)
		me.facing = away
		S.hold(me, 3.4)
		S.say(model, "HUUUM...", WHITE, 0.9)
		S.pose(model, "Head", CFrame.Angles(math.rad(45), 0, 0), 0.5)
		local h0 = headPos(model)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * (1.1 - i * 0.06), color = c, life = 3.6 })
		end
		local jawU = S.part({ size = Vector3.new(1, 0.4, 1.6), color = c, life = 3.6 })
		local jawD = S.part({ size = Vector3.new(0.9, 0.3, 1.4), color = item.colors[2] or c, life = 3.6 })
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = SHADOW, transp = 0.5, life = 1.2 })
		local tip, open = h0, 0
		local function draw()
			local base = headPos(model)
			local ctrl = (base + tip) / 2 + UP * 5
			for i = 1, N do
				local s = i / N
				local p = base:Lerp(ctrl, s):Lerp(ctrl:Lerp(tip, s), s)
				segs[i].CFrame = CFrame.new(p)
			end
			local look = G.flatDir(base, tip)
			local cf = CFrame.lookAt(tip, tip + look)
			jawU.CFrame = cf * CFrame.Angles(open, 0, 0) * CFrame.new(0, 0.3, -0.6)
			jawD.CFrame = cf * CFrame.Angles(-open, 0, 0) * CFrame.new(0, -0.3, -0.5)
		end
		-- 1) il collo scende come una gru, l'ombra si allarga
		S.warn(tp, 3.5, 0.9, SHADOW)
		S.anim(0.9, function(a)
			if not segs[1].Parent then
				return
			end
			tip = h0:Lerp(tp + UP * 2.5, S.ease.inOut(a))
			open = 0.6 * a
			shadow.CFrame = CFrame.new(tp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			shadow.Size = Vector3.new(0.1, 7 * a, 7 * a)
			draw()
		end, function()
			if not (me.alive and segs[1].Parent and S.alive(rec)) then
				return
			end
			open = 0
			draw()
			local list = S.targets(me.team, tp, 3.5)
			local g = list[1] and list[1].u
			if not g then
				S.say(tp + UP * 3, "CLAC!", WHITE, 0.6)
			else
				S.show("label", tp + UP * 5, { tx = "GNAM!", c = c, size = 1.2 })
				S.hitOne(me, g, 5 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
				S.status(g, "lift", 1.4, 1, me)
				S.say(model, "UNO... DUE...", WHITE, 1.2)
			end
			-- 2) solleva, giravolta del collo e lancio
			local hold = tip
			S.anim(1.3, function(a)
				if not (segs[1].Parent and me.alive) then
					return
				end
				local base = headPos(model)
				local ang = S.ease.inOut(a) * math.pi * 2
				local r = (Vector3.new(hold.X, base.Y, hold.Z) - base).Magnitude * (1 - 0.4 * math.min(1, a * 3))
				local d = away * math.cos(ang) + Vector3.new(-away.Z, 0, away.X) * math.sin(ang)
				tip = base + d * r + UP * (3 * math.min(1, a * 3))
				draw()
			end, function()
				if g and g.alive and me.alive and S.alive(rec) then
					S.show("label", G.pos(g) + UP * 4, { tx = "VOLA!", c = WHITE, size = 1.3 })
					S.hitOne(me, g, 9 * k, { knock = 120, up = 60, fx = item.fx, bag = rec })
					S.fx("swing", { model = model, arc = 120, c = c, reach = 8, n = 1 })
				end
				S.pose(model, "Head", CFrame.new(), 0.4)
				for i = 1, N do
					S.fade(segs[i], 0.3)
				end
				S.fade(jawU, 0.3)
				S.fade(jawD, 0.3)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 16,
				pause = 3.4,
				fn = function(me, t)
					return crane(me, t, rec)
				end,
			}
		end,
	}
end
