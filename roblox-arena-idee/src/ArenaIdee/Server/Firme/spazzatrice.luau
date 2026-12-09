-- SPAZZATRICE (stella I, cavalcatura): corre e lascia la strada saponata come sempre. Ogni tanto frena,
-- "STRADA SPORCA!", e le due spazzole rotonde si staccano dai fianchi: rotolano girando come trottole
-- su due curve, una a destra e una a sinistra, e si chiudono a TENAGLIA sul nemico (cerchio azzurro =
-- avviso). "SCRUB-SCRUB!": lo strofinano e lo fanno girare frastornato, poi lo spruzzo d'acqua lo lava via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRISTLE = Color3.fromRGB(255, 190, 60)
	local WATER = Color3.fromRGB(120, 200, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function bez(a, b, c, t)
		local s = 1 - t
		return a * (s * s) + c * (2 * s * t) + b * (t * t)
	end

	local function scrub(me, t, rec)
		local model = me.model
		if me.scrubbing or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		me.scrubbing = true
		S.hold(me, 2.8)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = math.max(6, Vector3.new(P.X - O.X, 0, P.Z - O.Z).Magnitude)
		me.facing = d
		local r = 1.5 * math.clamp(item.size or 1, 0.8, 1.6)
		S.say(model, "STRADA SPORCA!", Color3.new(1, 1, 1), 0.9)
		S.warn(P, 3.6, 1.3, c)
		local brushes = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local start = O + side * (s * 2.6) + d * 1.5
			local ctrl = O + d * (D * 0.5) + side * (s * D * 0.7)
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 2 * r, 2 * r), color = item.colors[2] or BRISTLE,
				mat = "Fabric", life = 3, cf = CFrame.new(start + UP * 0.4) * FLAT })
			local hub = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = item.colors[1] or Color3.new(1, 1, 1),
				life = 3, cf = CFrame.new(start + UP * 0.7) })
			brushes[i] = { disc = disc, hub = hub, start = start, ctrl = ctrl, s = s }
		end
		local function put(b, pos, spin)
			if b.disc.Parent then
				b.disc.CFrame = CFrame.new(pos + UP * 0.4) * CFrame.Angles(0, spin, 0) * FLAT
				b.hub.CFrame = CFrame.new(pos + UP * 0.75)
			end
		end
		-- le spazzole partono a tenaglia
		G.after(0.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("ring", O + UP * 0.3, { c = c, r = 3, dur = 0.4 })
			S.anim(1.1, function(a)
				local e = S.ease.inOut(a)
				for i = 1, 2 do
					local b = brushes[i]
					local pos = S.ground(bez(b.start, P + side * (b.s * 1.2), b.ctrl, e))
					put(b, pos, a * 30 * b.s)
					if math.floor(a * 8) ~= math.floor((a - 0.03) * 8) then
						S.show("smoke", pos, { c = c, n = 1 })
					end
				end
			end)
		end, "spazzatrice tenaglia")
		-- SCRUB: le spazzole girano attorno al nemico
		G.after(1.55, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 5, { tx = "SCRUB-SCRUB!", c = item.colors[2] or BRISTLE, size = 1.1 })
			S.show("glyphs", P + UP * 2, { tx = "o O o", c = WATER, n = 8, mode = "swirl", r = 2.5 })
			local _, list = S.hit(me, P, 3.6, 8 * k, { knock = 0, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.3, 1, me)
			end
			S.warn(P, 3.4, 0.6, WATER)
			S.anim(0.6, function(a)
				for i = 1, 2 do
					local b = brushes[i]
					local ang = a * math.pi * 3 + (i - 1) * math.pi
					put(b, P + CFrame.Angles(0, ang, 0):VectorToWorldSpace(side) * 1.4, a * 25)
				end
			end)
		end, "spazzatrice scrub")
		-- spruzzo finale: lavato via
		G.after(2.2, function()
			if not (me.alive and S.alive(rec)) then
				me.scrubbing = nil
				return
			end
			S.say(model, "SPLAAASH!", WATER, 0.7)
			S.fx("line", { c = WATER, from = O + UP * 2.5 + d * 2, to = P + UP * 1.5, w = 1.2 })
			S.fx("geyser", { c = WATER, pos = P, r = 3 })
			S.hit(me, P, 3.4, 5 * k, { knock = 45, up = 10, slow = 1.5, fx = item.fx, bag = rec })
			for i = 1, 2 do
				local b = brushes[i]
				if b.disc.Parent then
					S.fly(b.disc, b.disc.Position, S.ground(O + side * (b.s * 2.6)) + UP * 0.4, 0.4, 3)
					S.fade(b.disc, 0.6)
					S.fade(b.hub, 0.4)
				end
			end
			me.scrubbing = nil
		end, "spazzatrice spruzzo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return scrub(me, t, rec)
				end,
			}
		end,
	}
end
