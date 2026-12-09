-- SOLDATINO DI STAGNO (stella G, summon): il soldatino spara come sempre, ma ogni tanto si mette
-- sull'attenti ("SALDO!") e sotto di lui si piega da sola una BARCHETTA DI CARTA. Da terra sgorga un
-- ruscello azzurro che passa sotto il nemico (l'avviso). Il soldatino, dritto e immobile sulla sua
-- gamba sola, scivola sull'acqua col fucile in avanti e travolge chi trova; in fondo "SPLASH!": l'onda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 240)
	local PAPER = Color3.fromRGB(245, 242, 230)

	local function paperBoat(me, t, rec)
		if me.sailing or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		me.sailing = true
		S.hold(me, 2.6)
		local A = S.ground(G.pos(me))
		local T = S.ground(G.pos(t))
		local d = G.flatDir(A, T)
		local LEN = math.min(36, (Vector3.new(T.X - A.X, 0, T.Z - A.Z)).Magnitude + 8)
		local B = A + d * LEN
		me.facing = d
		S.say(me.model, "SALDO!", item.colors[2] or Color3.fromRGB(220, 40, 40), 0.8)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		-- la barchetta: due fianchi a cuneo e la vela di carta
		local hullL = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.2, 4.4), color = PAPER, life = 2.8 })
		local hullR = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.2, 4.4), color = PAPER, life = 2.8 })
		local bottom = S.part({ size = Vector3.new(1.8, 0.2, 3.4), color = PAPER, life = 2.8 })
		local st = { pos = A, fold = 0 }
		local function putBoat()
			if not bottom.Parent then
				return
			end
			local cf = S.face(st.pos + UP * 0.25, d)
			bottom.CFrame = cf
			hullL.CFrame = cf * CFrame.new(-1, 0.5, 0) * CFrame.Angles(0, 0, math.rad(-25 * st.fold))
			hullR.CFrame = cf * CFrame.new(1, 0.5, 0) * CFrame.Angles(0, math.rad(180), math.rad(25 * st.fold))
		end
		S.anim(0.4, function(a)
			st.fold = S.ease.back(a)
			putBoat()
		end)
		-- il ruscello si allunga fino in fondo
		local stream = S.part({ size = Vector3.new(3.2, 0.12, 0.1), color = c, mat = "Glass", transp = 0.25, life = 2.6 })
		S.anim(0.5, function(a)
			local len = LEN * a
			if stream.Parent and len > 0.1 then
				stream.Size = Vector3.new(3.2, 0.12, len)
				stream.CFrame = S.face(A + d * (len / 2) + UP * 0.08, d)
			end
		end)
		S.show("smoke", A + UP, { c = WATER, n = 3 })
		-- si parte: dritto e immobile sulla barchetta
		G.after(0.9, function()
			if not (S.alive(rec) and me.alive and bottom.Parent) then
				return
			end
			S.say(me.model, "AVANTI!", WATER, 0.6)
			local seen, last = {}, A
			S.anim(0.6, function(a)
				if not me.alive then
					return
				end
				local p = A:Lerp(B, a)
				me.pos = p
				st.pos = p
				putBoat()
				S.sweep(me, last + UP * 2, p + UP * 2, 2.2, 8 * k, { knock = 35, up = 12, fx = item.fx, bag = rec }, seen)
				last = p
			end, function()
				S.show("label", B + UP * 5, { tx = "SPLASH!", c = WATER, size = 1.2 })
				S.fx("geyser", { pos = B, r = 3, c = WATER })
				S.warn(B, 6, 0.55, WATER)
				S.fade(stream, 0.6)
			end)
		end, "soldatino")
		-- l'onda in fondo al ruscello
		G.after(2.05, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "ArmR", CFrame.new(), 0.2)
			end
			S.fade(hullL, 0.4)
			S.fade(hullR, 0.4)
			S.fade(bottom, 0.4)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("ring", B, { c = WATER, r = 6 })
			S.hit(me, B, 6, 4 * k, { knock = 40, slow = 1.2, fx = item.fx, bag = rec })
			S.say(me.model, "FERMO E SALDO.", PAPER, 0.8)
		end, "soldatino")
		G.after(2.5, function()
			me.sailing = nil
		end, "soldatino")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 1,
				next = G.now() + 0.5,
				fn = function(me, t)
					return paperBoat(me, t, rec)
				end,
			}
		end,
	}
end
