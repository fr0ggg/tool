-- MEGANEURA (stella I, evocazione): le libellule giganti sparano dardi come sempre. Ogni tanto pero'
-- cacciano come le vere libellule: non inseguono, CALCOLANO DOVE ANDRAI. Gli occhioni a mosaico si
-- accendono, davanti al nemico si disegna una scia di puntini fino a una grossa X (la' dove arrivera',
-- con il cerchio d'avviso) e la libellula ci piomba sopra dritta come una freccia: "INTERCETTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(80, 230, 200)

	local function intercept(me, t, rec)
		if me.rotta or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or EYE)
		me.rotta = true
		S.hold(me, 2.6)
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, neon = true, transp = 0.3, life = 2.6 }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, neon = true, transp = 0.3, life = 2.6 }),
		}
		S.loop(function(dt, tt)
			if not (me.alive and me.model and me.model.Parent and eyes[1].Parent) then
				return false
			end
			local cf = S.cf(me.model)
			local fw = me.facing or cf.LookVector
			local side = Vector3.new(-fw.Z, 0, fw.X)
			local head = cf.Position + fw * 1.5 + UP * 0.8
			eyes[1].Position = head + side * 0.7
			eyes[2].Position = head - side * 0.7
			eyes[1].Transparency = 0.2 + 0.2 * math.sin(tt * 20)
			eyes[2].Transparency = eyes[1].Transparency
			return true
		end, 2.6)
		S.say(me.model, "CALCOLO LA ROTTA...", c, 0.8)
		S.show("glyphs", G.pos(t) + UP * 5, { tx = "+", mode = "spin", n = 6, c = c })
		-- guarda come si muove il nemico per tre decimi di secondo
		local p0 = G.pos(t)
		S.seq({
			{ 0.3, function()
				if not (S.alive(rec) and me.alive and t.alive) then
					me.rotta = nil
					return
				end
				local p1 = G.pos(t)
				local v = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z) / 0.3
				local ahead = v * 0.9
				if ahead.Magnitude > 10 then
					ahead = ahead.Unit * 10
				end
				local X = S.ground(p1 + ahead)
				local from = S.ground(p1)
				-- la scia di puntini e la X
				for i = 1, 4 do
					S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 1, cf = CFrame.new(from:Lerp(X, i / 5) + UP * 0.3) })
				end
				for j = -1, 1, 2 do
					S.part({ size = Vector3.new(0.4, 0.08, 5), color = c, neon = true, transp = 0.2, life = 1,
						cf = CFrame.new(X + UP * 0.07) * CFrame.Angles(0, math.rad(45 * j), 0) })
				end
				S.warn(X, 4, 0.75, c)
				me.megaX = X
				me.facing = G.flatDir(me.pos, X)
				S.say(me.model, "TI ASPETTO LI'!", c, 0.6)
			end },
			-- la picchiata dritta sulla X
			{ 1.05, function()
				local X = me.megaX
				if not (X and S.alive(rec) and me.alive) then
					return
				end
				local A = me.pos
				local h0 = me.hover or 6
				local seen = {}
				S.anim(0.22, function(a)
					if not me.alive then
						return
					end
					local prev = me.pos + UP * (me.hover or 0)
					me.pos = A:Lerp(X, a)
					me.hover = h0 * (1 - a) + 1
					S.sweep(me, prev, me.pos + UP * me.hover, 2, 5 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
				end, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					local got = S.hit(me, X, 4, 4 * k, { knock = 18, up = 6, fx = item.fx, bag = rec, skip = seen })
					local hitAny = got > 0
					for _ in pairs(seen) do
						hitAny = true
					end
					S.show("label", X + UP * 5, { tx = hitAny and "INTERCETTATO!" or "MANCATO DI UN SOFFIO!", c = c, size = 1 })
					S.fx("pop", { pos = X + UP, r = 2.5, c = c })
					S.anim(0.5, function(a)
						if me.alive then
							me.hover = 1 + (h0 - 1) * a
						end
					end)
				end)
			end },
			{ 2.0, function()
				if me.model and me.model.Parent then
					S.say(me.model, "VRRRR!", c, 0.5)
				end
			end },
			{ 2.6, function()
				me.rotta = nil
				me.megaX = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.megaN = (rec.megaN or 0) + 1
			u.special = {
				every = 8,
				range = 45,
				next = G.now() + 0.4 + (rec.megaN - 1) * 3,
				fn = function(me, t)
					return intercept(me, t, rec)
				end,
			}
		end,
	}
end
