-- MEGALODONTE (stella B): il megalodonte affonda nel prato. Attorno al nemico il terreno ondeggia come
-- il mare (anelli d'onda e cerchio d'avviso) e dal suolo spunta un cerchio di denti enormi: e' la sua
-- bocca vista da sotto! I denti si chiudono verso l'alto e lui sale in verticale a fauci spalancate,
-- ingoiando tutto il gruppo ("GULP!"). Poi ricade e risputa tutti in giro, coperti di alghe che li
-- rallentano ("BLEAH!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(50, 120, 200)
	local TOOTH = Color3.fromRGB(250, 250, 240)
	local WEED = Color3.fromRGB(60, 150, 60)

	-- alghe appiccicate a chi viene risputato
	local function seaweed(o, time)
		local a = S.part({ size = Vector3.new(0.4, 2.6, 0.15), color = WEED, mat = "Grass", life = time + 0.2 })
		local b = S.part({ size = Vector3.new(0.35, 2, 0.15), color = Color3.fromRGB(40, 120, 50), mat = "Grass", life = time + 0.2 })
		S.anim(time, function(x)
			if o.alive and a.Parent then
				local p = G.pos(o)
				a.CFrame = CFrame.new(p + Vector3.new(0.5, 1.5, 0)) * CFrame.Angles(0, x * 4, math.sin(x * 20) * 0.4)
				b.CFrame = CFrame.new(p + Vector3.new(-0.4, 1.2, 0.3)) * CFrame.Angles(0, -x * 3, -0.5 + math.sin(x * 17) * 0.3)
			end
		end, function()
			S.remove(a)
			S.remove(b)
		end)
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 8, 4, 20)
		local c = G.fxColor(item.fx, SEA)
		me.busy = true
		me.dash = nil
		S.hold(me, 4.8)
		local parts = {}
		local function keep(p)
			parts[#parts + 1] = p
			return p
		end
		local function done()
			for i = 1, #parts do
				S.remove(parts[i])
			end
			me.untargetable = nil
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "Jaw", CFrame.new(), 0.3)
				S.pose(model, "Head", CFrame.new(), 0.3)
			end
		end
		-- 1) affonda
		S.say(model, "GLUB...", c, 0.7)
		S.fx("vortex", { pos = me.pos, r = h * 0.5, c = c, time = 0.5 })
		local h0 = me.hover or 0
		S.anim(0.4, function(a)
			if me.alive then
				me.hover = h0 - h * 1.4 * a
			end
		end)
		me.untargetable = true
		local R = math.clamp(4 + h * 0.2, 5, 9)
		local center
		S.seq({
			-- 2) il terreno ondeggia come il mare attorno al nemico (avviso)
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				center = S.ground(t.alive and G.pos(t) or me.pos)
				me.pos = center
				S.warn(center, R, 1, c)
				for i = 0, 2 do
					local ring = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = c, transp = 0.4, mat = "Glass", life = 2 }))
					G.after(i * 0.3, function()
						S.anim(0.9, function(a)
							if ring.Parent then
								local r = R * 2.6 * a
								ring.Size = Vector3.new(0.3, r, r)
								ring.CFrame = CFrame.new(center + UP * (0.1 + math.sin(a * math.pi) * 0.6)) * CFrame.Angles(0, 0, math.pi / 2)
								ring.Transparency = 0.4 + 0.6 * a
							end
						end)
					end, "onde")
				end
				S.show("shake", center, { r = R + 10, size = 0.4 })
			end },
			-- 3) il cerchio di denti spunta dal suolo
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				local teeth = {}
				for i = 1, 10 do
					local ang = i * math.pi / 5
					local foot = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
					teeth[i] = { foot = foot, p = keep(S.part({ shape = "Wedge", size = Vector3.new(0.8, 3, 1.6), color = TOOTH, life = 3 })) }
				end
				me.teeth = teeth
				S.anim(0.3, function(a)
					for i = 1, #teeth do
						local tt = teeth[i]
						if tt.p.Parent then
							local p = tt.foot + UP * (3 * a - 1.5)
							tt.p.CFrame = CFrame.lookAt(p, Vector3.new(center.X, p.Y, center.Z))
						end
					end
				end)
				S.say(center + UP * 3, "!!!", TOOTH, 0.5)
			end },
			-- 4) CHOMP: sale in verticale e ingoia
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				me.untargetable = nil
				local teeth = me.teeth or {}
				me.teeth = nil
				S.anim(0.25, function(a)
					for i = 1, #teeth do
						local tt = teeth[i]
						if tt.p.Parent then
							local p = tt.foot:Lerp(center, a * 0.7) + UP * (1.5 + a * 6)
							tt.p.CFrame = CFrame.lookAt(p, center + UP * (8 + a * 4)) * CFrame.Angles(math.rad(-90 * a), 0, 0)
						end
					end
				end, function()
					for i = 1, #teeth do
						S.remove(teeth[i].p)
					end
				end)
				S.pose(model, "Jaw", CFrame.Angles(math.rad(45), 0, 0), 0.1)
				S.pose(model, "Head", CFrame.Angles(math.rad(-60), 0, 0), 0.1)
				S.fx("geyser", { pos = center, r = R, c = c })
				S.shake(center, 2)
				S.anim(0.7, function(a)
					if me.alive then
						me.hover = -h * 1.4 + (h * 2) * math.sin(a * math.pi * 0.5)
					end
				end)
				local _, list = S.hit(me, center, R, 12 * k, { knock = 0, fx = item.fx, bag = rec })
				local eaten = {}
				for i = 1, #list do
					local o = list[i].u
					eaten[#eaten + 1] = o
					S.status(o, "grab", 1.2, 1, me)
					G.knock(o, UP * 60)
				end
				me.eaten = eaten
				S.show("label", center + UP * (h + 2), { tx = #eaten > 0 and "GULP!" or "CHOMP!", c = TOOTH })
			end },
			-- 5) ricade e risputa tutti, coperti di alghe
			{ 2.4, function()
				if not me.alive then
					done()
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.3)
				S.anim(0.4, function(a)
					if me.alive then
						me.hover = h * 0.6 * (1 - a)
					end
				end)
				S.fx("geyser", { pos = center, r = R * 0.8, c = c })
				local eaten = me.eaten or {}
				me.eaten = nil
				for i = 1, #eaten do
					local o = eaten[i]
					if o.alive then
						local away = G.flatDir(center, G.pos(o))
						if away.Magnitude < 0.1 or (G.pos(o) - center).Magnitude < 0.5 then
							local ang = i * 2.3
							away = Vector3.new(math.cos(ang), 0, math.sin(ang))
						end
						S.hitOne(me, o, 5 * k, { knock = 0, slow = 2.5, bag = rec })
						G.knock(o, away * 70 + UP * 40)
						if i <= 2 then
							seaweed(o, 2.5)
						end
						S.say(G.pos(o) + UP * 3, "BLEAH! ALGHE!", WEED, 1)
					end
				end
				if #eaten > 0 then
					S.say(model, "PTOOO!", c, 0.8)
				end
			end },
			{ 3.2, done },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 34,
				pause = 4.5,
				next = G.now() + 1.2,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
