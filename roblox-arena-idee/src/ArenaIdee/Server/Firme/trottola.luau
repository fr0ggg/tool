-- TROTTOLA (stella E, evocazione): la trottola combatte come sempre. Ogni tanto fischia "VRRRRR!" e fa
-- il FLIPPER: rimbalza tre volte tra i nemici (ogni punto di rimbalzo si accende prima per terra) e a
-- ogni colpo "DING!" disegna una spirale luminosa: chi ci sta dentro gira su se stesso confuso. Poi
-- rallenta, barcolla ("BLUB... BLUB...") e cade su un fianco "TONF!" schiacciando chi e' accanto;
-- dopo un attimo si rimette in piedi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function spiral(pos, c)
		for i = 1, 7 do
			local a = i * 1.1
			local r = 0.6 + i * 0.45
			S.part({ size = Vector3.new(0.9, 0.12, 0.5), cf = CFrame.new(pos + Vector3.new(math.cos(a) * r, 0.15, math.sin(a) * r)) * CFrame.Angles(0, -a, 0), color = c, neon = true, transp = 0.2, life = 1.3 })
		end
	end

	local function flipper(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 220, 60))
		S.hold(me, 4)
		S.say(model, "VRRRRR!", c, 0.8)
		-- i tre punti di rimbalzo: bloccati e segnati in anticipo
		local p1 = S.ground(G.pos(t))
		local side = G.flatDir(me.pos, p1):Cross(UP)
		local pts = { p1, S.ground(p1 + side * 7), S.ground(p1 - side * 6 + G.flatDir(me.pos, p1) * 4) }
		local fall = S.ground(pts[3] + side * 2.5)
		-- gira come una pazza (la direzione del modello ruota)
		local spinning = true
		local speed = 25
		S.loop(function(dt)
			if not (me.alive and spinning) then
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local a = speed * dt
			me.facing = Vector3.new(f.X * math.cos(a) - f.Z * math.sin(a), 0, f.X * math.sin(a) + f.Z * math.cos(a))
			return true
		end, 4)
		local steps = {}
		for i = 1, 3 do
			steps[#steps + 1] = { (i - 1) * 0.5, function()
				S.warn(pts[i], 3.5, 0.6 + (i - 1) * 0.1, c)
			end }
			steps[#steps + 1] = { 0.6 + (i - 1) * 0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from, to = me.pos, pts[i]
				S.anim(0.18, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
					end
				end)
				local n, list = S.hit(me, to, 3.5, 5 * k, { knock = 25, fx = item.fx, bag = rec })
				spiral(to, c)
				S.show("label", to + UP * 4, { tx = "DING!", c = c, size = 0.7 })
				for j = 1, #list do
					local o = list[j].u
					S.status(o, "confuse", 1.4, 1, me)
					S.show("glyphs", o, { tx = "@", c = c, n = 4, mode = "swirl" })
				end
			end }
		end
		-- rallenta, barcolla e cade su un fianco
		steps[#steps + 1] = { 2.1, function()
			if me.alive then
				speed = 6
				S.say(model, "BLUB... BLUB...", c, 0.8)
				S.warn(fall, 3.5, 0.7, c)
			end
		end }
		steps[#steps + 1] = { 2.8, function()
			spinning = false
			if not (me.alive and model.Parent and S.alive(rec)) then
				return
			end
			-- un doppione che si inclina al posto del modello vero (che resta nascosto un attimo)
			local saved = {}
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") and d.Transparency < 1 then
					saved[#saved + 1] = { d, d.Transparency }
					d.Transparency = 1
				end
			end
			local twin = S.model(item, { height = S.height(model) })
			S.remove(twin, 1.4)
			local base = S.face(me.pos, side)
			S.anim(0.3, function(a)
				if twin.Parent then
					S.place(twin, base * CFrame.Angles(0, 0, -S.ease.bounce(a) * 1.45))
				end
			end)
			S.hit(me, fall, 3.5, 7 * k, { knock = 35, stun = 0.5, fx = item.fx, bag = rec })
			S.show("label", fall + UP * 3, { tx = "TONF!", c = c })
			S.shake(fall, 0.8)
			G.after(1.2, function()
				for i = 1, #saved do
					if saved[i][1].Parent then
						saved[i][1].Transparency = saved[i][2]
					end
				end
				S.remove(twin)
				if model.Parent then
					S.fx("poof", { pos = me.pos + UP, r = 2, c = c })
				end
			end, "trottola in piedi")
		end }
		S.seq(steps)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 4, fn = function(me, target)
				return flipper(me, target, rec)
			end }
		end,
	}
end
