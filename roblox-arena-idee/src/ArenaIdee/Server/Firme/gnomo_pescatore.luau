-- GNOMO PESCATORE (stella N, summon): il nanetto del laghetto lancia la lenza e tiene fermo un nemico,
-- come sempre. Ogni tanto pero' sotto i piedi del nemico apre un LAGHETTO tondo, ci butta l'amo e
-- sussurra "ZITTI... ABBOCCA..." (cerchio azzurro). "SPLASH!": salta fuori un pescione arancione che fa
-- l'arco e lo sbalza in aria. Il nanetto tira cosi' forte che gli vola via il CAPPELLO A PUNTA, che
-- ricade in testa al nemico come un cono: "TOC!", stordito. "IL MIO CAPPELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 230)
	local FISH = Color3.fromRGB(255, 140, 40)
	local HAT = Color3.fromRGB(215, 40, 45)

	local function fish(me, t, rec)
		local model = me.model
		if rec.fishBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[2] or HAT
		local c = G.fxColor(item.fx, WATER)
		rec.fishBusy = true
		S.hold(me, 3)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = math.clamp(me.height or 2, 1.5, 5)
		local L = 3.4
		local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = WATER, mat = "Glass", transp = 0.15, life = L })
		local rod = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.2, 0.2), color = Color3.fromRGB(120, 85, 50), life = L })
		local line = S.part({ size = Vector3.new(0.06, 0.06, 1), color = Color3.fromRGB(240, 240, 240), life = L })
		local bob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 255, 255), life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.2, 4), color = FISH, life = L, transp = 1 })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.8, 1.4), color = FISH, life = L, transp = 1 })
		local hat = {}
		for i = 1, 3 do
			hat[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4 - i * 0.35, 1.4 - i * 0.35), color = cH, mat = "Fabric", life = L })
		end
		local st = { pond = 0, bobPos = nil, bobbing = false, fishA = -1, hatPos = nil, hatS = 0.5, hatSpin = 0, tug = 0 }
		S.loop(function(dt, tt)
			if not pond.Parent then
				return false
			end
			local D = 7 * st.pond
			pond.Size = Vector3.new(0.2, math.max(0.1, D), math.max(0.1, D))
			pond.CFrame = CFrame.new(T + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			local grip = me.pos + d * 0.6 + UP * (h * 0.3)
			local tipDir = (d + UP * (1.2 - st.tug)).Unit
			local tip = grip + tipDir * 4
			rod.CFrame = CFrame.lookAt(grip + tipDir * 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			local bp = st.bobPos or tip
			if st.bobbing then
				bp = T + UP * (0.3 + math.max(0, math.sin(tt * 9)) * 0.3)
			end
			bob.CFrame = CFrame.new(bp)
			local len = (bp - tip).Magnitude
			line.Size = Vector3.new(0.06, 0.06, math.max(0.1, len))
			line.CFrame = CFrame.lookAt((bp + tip) / 2, bp)
			if st.fishA >= 0 and st.fishA <= 1 then
				local a = st.fishA
				local fp = (T - d * 3):Lerp(T + d * 3, a) + UP * (1 + 8 * 4 * a * (1 - a))
				local fwd = d + UP * (1.6 * (1 - 2 * a))
				local cf = CFrame.lookAt(fp, fp + fwd)
				body.Transparency = 0
				tail.Transparency = 0
				body.CFrame = cf
				tail.CFrame = cf * CFrame.new(0, 0, 2.4) * CFrame.Angles(0, math.sin(tt * 30) * 0.4, 0)
			else
				body.Transparency = 1
				tail.Transparency = 1
			end
			local hp = st.hatPos or (me.pos + UP * (h * 0.55 + 0.3))
			local s = st.hatS
			for i = 1, 3 do
				local hs = (1.4 - i * 0.35) * s
				hat[i].Size = Vector3.new(0.6 * s, hs, hs)
				hat[i].CFrame = CFrame.new(hp + UP * ((i - 1) * 0.55 * s)) * CFrame.Angles(0, st.hatSpin, math.pi / 2)
			end
			return me.alive and S.alive(rec)
		end, L)
		S.say(model, "ZITTI... ABBOCCA...", WATER, 1)
		S.anim(0.3, function(a)
			st.pond = S.ease.back(a)
		end)
		S.warn(T, 3.8, 1.0, c)
		G.after(0.05, function()
			local from = me.pos + d * 0.6 + UP * (h * 0.3) + (d + UP * 1.2).Unit * 4
			S.anim(0.4, function(a)
				st.bobPos = from:Lerp(T + UP * 0.3, a) + UP * (4 * 4 * a * (1 - a))
			end, function()
				st.bobbing = true
			end)
		end, "gnomo lancio")
		S.seq({
			{ 1.0, function()
				st.bobbing = false
				st.bobPos = T + UP * 0.3
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.tug = 1
				S.pose(model, "ArmR", CFrame.Angles(-2.2, 0, 0), 0.15)
				S.show("label", T + UP * 6, { tx = "SPLASH!", c = FISH, size = 1.2 })
				S.fx("geyser", { c = WATER, pos = T, r = 3 })
				S.hit(me, T, 3.8, 5 * k, { knock = 4, up = 34, fx = item.fx, bag = rec })
				S.anim(0.8, function(a)
					st.fishA = a
				end, function()
					st.fishA = -1
					S.fx("pop", { c = WATER, pos = T + d * 3, r = 2 })
				end)
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local T2 = S.ground(t.alive and G.pos(t) or T)
				st.T2 = T2
				S.say(model, "IL MIO CAPPELLO!", cH, 0.9)
				S.warn(T2, 3, 0.9, cH)
				local from = me.pos + UP * (h * 0.55 + 0.3)
				S.anim(0.9, function(a)
					st.hatPos = from:Lerp(T2 + UP * 0.2, a) + UP * (9 * 4 * a * (1 - a))
					st.hatS = 0.5 + 2.4 * a
					st.hatSpin = a * 14
				end)
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local T2 = st.T2 or T
				S.show("label", T2 + UP * 6, { tx = "TOC!", c = cH, size = 1.3 })
				S.show("glyphs", T2 + UP * 5, { tx = "*", c = Color3.fromRGB(255, 230, 80), mode = "spin", n = 5 })
				S.hit(me, T2, 3, 7 * k, { knock = 0, stun = 1, slow = 1.5, fx = item.fx, bag = rec })
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end },
			{ 2.9, function()
				S.fade(pond, 0.4)
				S.fade(rod, 0.4)
				S.fade(line, 0.3)
				S.fade(bob, 0.3)
				for i = 1, 3 do
					S.fade(hat[i], 0.4)
				end
			end },
			{ 3.2, function()
				rec.fishBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.8, next = G.now() + 0.6, fn = function(me, t)
				return fish(me, t, rec)
			end }
		end,
	}
end
