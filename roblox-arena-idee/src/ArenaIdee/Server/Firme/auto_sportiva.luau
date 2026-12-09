-- AUTO SPORTIVA (stella D, cavalcatura): l'auto carica e travolge come sempre. Ogni tanto inchioda di
-- traverso accanto al nemico ("SCREEECH!", segni di gomma a terra) e le portiere si alzano ad ali di
-- gabbiano. Il motore romba "VROOOM!" (cerchio attorno all'auto: l'avviso) e l'auto gira su se stessa
-- come una trottola: le portiere aperte spazzano via tutto intorno. Poi si richiudono con un "CLAC".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIRE = Color3.fromRGB(25, 25, 25)

	local function gullwing(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 40, 40))
		local h = S.height(model)
		local ext = Vector3.new(h * 1.2, h, h * 2.4)
		local okE, size = pcall(function()
			return model:GetExtentsSize()
		end)
		if okE and typeof(size) == "Vector3" then
			ext = size
		end
		local W, L = math.max(ext.X, 2), math.max(ext.Z, 3)
		S.hold(me, 2.6)
		-- 1) inchiodata di traverso accanto al nemico
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local stop = S.ground(tp - dir * (W * 0.5 + 3))
		local from = me.pos
		local f0 = me.facing or dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.say(model, "SCREEECH!", Color3.new(1, 1, 1), 0.7)
		S.anim(0.4, function(a)
			if me.alive then
				me.pos = from:Lerp(stop, S.ease.out(a))
				local f = f0:Lerp(side, a)
				if f.Magnitude > 0.01 then
					me.facing = f.Unit
				end
			end
		end)
		for i = -1, 1, 2 do
			local mark = S.part({ size = Vector3.new(0.6, 0.06, 4), cf = CFrame.lookAt(stop - dir * 2 + side * (i * W * 0.3) + UP * 0.04, stop + side * (i * W * 0.3) + UP * 0.04), color = TIRE, life = 3 })
			S.fade(mark, 2.9)
		end
		-- 2) portiere ad ali di gabbiano
		local doors = {}
		for i = 1, 2 do
			local sx = (i == 1) and -1 or 1
			local size = Vector3.new(0.25, h * 0.45, L * 0.4)
			doors[i] = S.lid(model, { size = size, pos = Vector3.new(sx * (W * 0.5 + 0.1), h * 0.55, -L * 0.05), hinge = Vector3.new(-sx * 0.1, size.Y / 2, 0), axis = "z", color = c })
		end
		local spinR = math.max(W, L) * 0.5 + 4
		S.seq({
			{ 0.45, function()
				for i = 1, 2 do
					doors[i]:open(0.3, (i == 1) and 100 or -100)
				end
				S.say(model, "VROOOM!", c, 0.8)
				S.warn(stop, spinR, 0.7, c)
			end },
			-- 3) trottola con le portiere aperte
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local base = me.facing or side
				local yaw0 = math.atan2(base.X, base.Z)
				S.fx("dash", { model = model, c = c })
				S.anim(0.7, function(a)
					if me.alive then
						local yaw = yaw0 + a * math.pi * 2
						me.facing = Vector3.new(math.sin(yaw), 0, math.cos(yaw))
					end
				end)
				S.hit(me, stop, spinR, 10 * k, { knock = 70, up = 25, fx = item.fx, bag = rec })
				S.show("ring", stop, { c = c, r = spinR, n = 2 })
				S.show("smoke", stop, { c = Color3.fromRGB(200, 200, 200), n = 6 })
			end },
			{ 1.95, function()
				for i = 1, 2 do
					doors[i]:close(0.2)
				end
				S.say(model, "CLAC", Color3.new(1, 1, 1), 0.5)
			end },
			{ 2.4, function()
				for i = 1, 2 do
					S.remove(doors[i].part)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 22,
				pause = 2.6,
				fn = function(me, t)
					return gullwing(me, t, rec)
				end,
			}
		end,
	}
end
