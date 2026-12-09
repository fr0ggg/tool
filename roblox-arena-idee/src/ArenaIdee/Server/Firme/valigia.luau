-- VALIGIA (stella E, cavalcatura): la valigia carica come sempre, ma ogni tanto le spuntano sotto quattro
-- rotelle e la maniglia telescopica si allunga ("CLAC-CLAC!"): parte come un trolley impazzito a zig-zag
-- verso il nemico, portandoti sopra se sei vicino. Il cerchio a terra dice dove frenera': "SKRIII!",
-- il coperchio si spalanca di botto e spara calzini, magliette e un costume da bagno a ventaglio su chi
-- c'e' davanti ("BAGAGLIO IN ECCESSO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHEEL = Color3.fromRGB(30, 30, 35)
	local CLOTHES = {
		Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 200, 255),
		Color3.fromRGB(255, 220, 60), Color3.fromRGB(120, 230, 120),
	}

	local function trolley(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(50, 90, 200))
		local h = math.clamp(me.height or 3, 2, 8)
		S.hold(me, 3)
		S.say(model, "CLAC-CLAC!", c, 0.7)
		local from = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(from, tp)
		local side = Vector3.new(-d.Z, 0, d.X)
		local stop = S.ground(tp - d * 4)
		local blast = S.ground(stop + d * 5)
		-- rotelle e maniglia
		local bits = {}
		for i = 1, 4 do
			bits[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHEEL, life = 3 })
		end
		bits[5] = S.part({ size = Vector3.new(0.2, 1, 0.2), color = Color3.fromRGB(170, 170, 180), mat = "Metal", life = 3 })
		local function stick(handle)
			local cf = S.face(me.pos, me.facing or d)
			for i = 1, 4 do
				local x = (i <= 2) and -0.35 or 0.35
				local z = (i % 2 == 0) and -0.25 or 0.25
				if bits[i].Parent then
					bits[i].CFrame = cf * CFrame.new(x * h, 0.3, z * h)
				end
			end
			if bits[5].Parent then
				bits[5].Size = Vector3.new(0.2, handle, 0.2)
				bits[5].CFrame = cf * CFrame.new(0, h + handle / 2, 0.15 * h)
			end
		end
		local u = S.owner(rec)
		if u and u.alive and (G.pos(u) - from).Magnitude < 25 then
			S.ride(u, model, 1.6)
		end
		S.anim(1.4, function(a)
			if not me.alive then
				return
			end
			me.pos = S.ground(from:Lerp(stop, S.ease.inOut(a)) + side * math.sin(a * math.pi * 4) * 2.5)
			me.facing = (d + side * math.cos(a * math.pi * 4) * 0.6).Unit
			stick(0.3 + math.min(1, a * 3) * h * 0.6)
			if math.random() < 0.25 then
				S.fx("poof", { pos = me.pos, r = 1, c = Color3.fromRGB(200, 200, 200) })
			end
		end)
		S.seq({
			{ 0.9, function()
				if me.alive then
					S.warn(blast, 6, 0.7, c)
				end
			end },
			-- SKRIII: frena, il coperchio si apre e i vestiti partono
			{ 1.6, function()
				for i = 1, 5 do
					S.remove(bits[i], 0.4)
				end
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				me.facing = d
				S.say(model, "SKRIII!", c, 0.6)
				local lid = S.part({ size = Vector3.new(h * 0.8, 0.3, h * 0.4), color = item.colors[2] or c, life = 1.5 })
				local hinge = S.face(me.pos, d) * CFrame.new(0, h, h * 0.2)
				S.anim(0.25, function(a)
					if lid.Parent then
						lid.CFrame = hinge * CFrame.Angles(math.rad(110) * a, 0, 0) * CFrame.new(0, 0, -h * 0.2)
					end
				end)
				S.fade(lid, 1.4)
				S.show("label", me.pos + UP * (h + 3), { tx = "BAGAGLIO IN ECCESSO!", c = c })
				for i = 1, 6 do
					local cloth = S.part({ size = (i == 6) and Vector3.new(1.6, 0.9, 0.2) or Vector3.new(0.6, 1.2, 0.2), color = CLOTHES[(i % 5) + 1], mat = "Fabric", life = 1.5 })
					local goal = blast + side * ((i - 3.5) * 1.6) + d * math.random(-2, 2)
					S.fly(cloth, me.pos + UP * h, goal + UP * 0.5, 0.35, 2, function()
						S.fade(cloth, 0.8)
					end, 3)
				end
				S.hit(me, blast, 6, 10 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 28, pause = 3, fn = function(me, t)
				return trolley(me, t, rec)
			end }
		end,
	}
end
