-- GNOMO PESCATORE (stella N, summon): il nanetto del laghetto lancia la lenza e tiene fermo un nemico,
-- come sempre. Ogni tanto pero' sotto i piedi del nemico apre un LAGHETTO tondo, sussurra "ZITTI...
-- ABBOCCA..." e "SPLASH!": salta fuori un pescione arancione che lo sbalza in aria. Poi, da vero pescatore,
-- racconta la pesca allargando le braccia: "ERA COSI'... NO, COSI'! COSIIII'!!", e il pesce trasparente
-- del racconto cresce a ogni bugia, finche' nuota fino al nemico e gli molla una codata: "SCIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 230)
	local FISH = Color3.fromRGB(255, 140, 40)
	local RED = Color3.fromRGB(215, 40, 45)

	local function fish(me, t, rec)
		local model = me.model
		if rec.fishBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cH = item.colors[2] or RED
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
		-- il pesce "del racconto": trasparente, cresce a ogni bugia
		local tBody = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cH, life = L, transp = 1 })
		local tTail = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 1), color = cH, life = L, transp = 1 })
		local st = { pond = 0, bobPos = nil, bobbing = false, fishA = -1, tale = 0, talePos = nil, tug = 0, wag = 0 }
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
			local s = st.tale
			if s > 0.05 then
				local tp = st.talePos or (me.pos + d * (1.2 + s * 0.6) + UP * (h * 0.4 + s * 0.3))
				local side = Vector3.new(-d.Z, 0, d.X)
				local cf = CFrame.lookAt(tp, tp + side) * CFrame.Angles(0, 0, math.sin(tt * 6) * 0.1)
				tBody.Transparency = 0.45
				tTail.Transparency = 0.45
				tBody.Size = Vector3.new(0.8 * s, 1.1 * s, 2 * s)
				tBody.CFrame = cf
				tTail.Size = Vector3.new(0.2 * s, 1 * s, 0.8 * s)
				tTail.CFrame = cf * CFrame.new(0, 0, 1.3 * s) * CFrame.Angles(0, math.sin(tt * 12) * 0.3 + st.wag, 0)
			else
				tBody.Transparency = 1
				tTail.Transparency = 1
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
				-- il racconto del pescatore: il pesce diventa sempre piu' grosso
				st.T2 = S.ground(t.alive and G.pos(t) or T)
				S.pose(model, "ArmR", CFrame.Angles(0, 0, -1.2), 0.2)
				S.pose(model, "ArmL", CFrame.Angles(0, 0, 1.2), 0.2)
				S.say(model, "ERA COSI'...", cH, 0.4)
				S.anim(0.2, function(a)
					st.tale = S.ease.back(a)
				end)
			end },
			{ 1.45, function()
				if me.alive and S.alive(rec) then
					S.warn(st.T2 or T, 3.6, 1.0, cH)
				end
			end },
			{ 1.55, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "NO, COSI'!", cH, 0.4)
				S.anim(0.2, function(a)
					st.tale = 1 + 0.9 * S.ease.back(a)
				end)
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "COSIIII'!!", cH, 0.5)
				S.show("glyphs", me.pos + UP * (h + 2), { tx = "!", c = cH, n = 3, mode = "burst" })
				S.anim(0.25, function(a)
					st.tale = 1.9 + 1.4 * S.ease.back(a)
				end)
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- il pescione del racconto nuota fino al nemico e gli molla una codata
				local T2 = st.T2 or T
				local from = me.pos + d * 3 + UP * (h * 0.4 + 1)
				local side = Vector3.new(-d.Z, 0, d.X)
				S.anim(0.25, function(a)
					st.talePos = from:Lerp(T2 - side * 2 + UP * 2, a)
				end, function()
					S.anim(0.15, function(a)
						st.wag = -1.4 * math.sin(a * math.pi)
					end)
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T2 + UP * 6, { tx = "SCIAF!", c = cH, size = 1.3 })
					S.show("props", T2 + UP * 2, { mode = "ball", c = WATER, n = 8, size = 0.3 })
					S.hit(me, T2, 3.6, 8 * k, { knock = 18, stun = 0.8, fx = item.fx, bag = rec })
				end)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.pose(model, "ArmL", CFrame.new(), 0.3)
			end },
			{ 2.9, function()
				S.fade(pond, 0.4)
				S.fade(rod, 0.4)
				S.fade(line, 0.3)
				S.fade(bob, 0.3)
				S.fade(tBody, 0.3)
				S.fade(tTail, 0.3)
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
