-- GATTO SPAZIALE (stella G, summon): il micio astronauta balza come sempre, ma ogni tanto vede un PALLINO
-- ROSSO che corre a zig-zag per terra e si ferma sotto il nemico (cerchio rosso). Il gatto si acquatta e
-- scodinzola ("...!"), poi fa un balzo lento a gravita' zero lasciando una scia di stelline e atterra sul
-- pallino: "PRESO!", il nemico salta in aria confuso. Ma il pallino non c'e' piu': "???".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LASER = Color3.fromRGB(255, 30, 40)
	local STAR = Color3.fromRGB(200, 120, 255)

	local function pounce(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or STAR)
		local P = S.ground(G.pos(t))
		local A = me.pos
		me.busy = true
		S.hold(me, 2.3)
		me.facing = G.flatDir(A, P)
		-- il pallino rosso corre a zig-zag e si ferma sul nemico
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = LASER, neon = true, life = 2 })
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		S.anim(0.5, function(a)
			if dot.Parent then
				local wig = math.sin(a * 18) * 3 * (1 - a)
				dot.CFrame = CFrame.new(S.ground(A:Lerp(P, a) + side * wig) + UP * 0.35)
			end
		end)
		S.warn(P, 4, 1.4, LASER)
		S.say(me.model, "...!", LASER, 0.6)
		-- scodinzola, pronto al balzo
		for i = 0, 3 do
			G.after(i * 0.2, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.Angles(0, math.rad((i % 2 == 0) and 40 or -40), 0), 0.15)
				end
			end, "coda")
		end
		local h0 = me.hover or 0
		-- balzo lento a gravita' zero
		G.after(0.8, function()
			if not (me.alive and S.alive(rec)) then
				me.busy = nil
				return
			end
			S.say(me.model, "MRRRAU!", c, 0.5)
			S.anim(0.6, function(a)
				if me.alive then
					me.pos = S.ground(A:Lerp(P, a))
					me.hover = h0 + 8 * math.sin(a * math.pi)
					me.facing = G.flatDir(A, P)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = h0
				S.show("label", P + UP * 5, { tx = "PRESO!", c = c, size = 1.1 })
				S.show("ring", P + UP * 0.3, { c = c, r = 4, dur = 0.5 })
				S.fx("nova", { pos = P, r = 4, c = c })
				local _, list = S.hit(me, P, 4, 9 * k, { knock = 12, up = 22, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, me)
				end
				S.remove(dot)
				G.after(0.4, function()
					if me.model and me.model.Parent then
						S.say(me.model, "???", Color3.new(1, 1, 1), 0.7)
						S.pose(me.model, "Tail", CFrame.new(), 0.2)
					end
				end, "gatto")
			end)
			for i = 1, 3 do
				G.after(i * 0.15, function()
					if me.alive then
						S.show("sparkle", G.pos(me), { c = STAR, n = 6, r = 1.5 })
					end
				end, "stelle")
			end
		end, "gatto")
		G.after(2, function()
			me.busy = nil
		end, "gatto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 1.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return pounce(me, t, rec)
				end,
			}
		end,
	}
end
