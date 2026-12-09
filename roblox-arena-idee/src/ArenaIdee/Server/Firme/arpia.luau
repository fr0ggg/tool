-- ARPIA (stella F, summon): le due arpie strillano e sollevano come sempre, ma ogni tanto fanno la
-- FORBICE. Si chiamano "SKRA-SKRA!", si mettono ai due lati del nemico e a terra si disegna una X rossa
-- che passa sotto di lui. Poi picchiano insieme lungo le due righe e si incrociano proprio sopra di lui:
-- chi e' sulle righe viene tagliato e sbalzato, e nel punto d'incrocio esplode un vortice di piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SCREAM = Color3.fromRGB(200, 80, 60)
	local FEATHER = Color3.fromRGB(150, 110, 80)

	local function partnerOf(me, rec)
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and not o.busy and o.model and o.model.Parent then
				return o
			end
		end
		return nil
	end

	local function wings(model, deg)
		if model and model.Parent then
			S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-deg)), 0.15)
			S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(deg)), 0.15)
		end
	end

	local function scissor(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SCREAM)
		local P = S.ground(G.pos(t))
		local d1 = G.flatDir(G.pos(me), P)
		local d2 = Vector3.new(-d1.Z, 0, d1.X)
		d2 = (d1 + d2 * 1.4).Unit
		local birds = { me }
		local mate = partnerOf(me, rec)
		if mate then
			birds[2] = mate
		end
		local paths = { d1, d2 }
		local R = 12
		local strips = {}
		for i = 1, #birds do
			local b = birds[i]
			b.busy = true
			S.hold(b, 2.4)
			local d = paths[i]
			strips[i] = S.part({ size = Vector3.new(2.6, 0.1, R * 2), color = c, neon = true, transp = 0.45, life = 1.4,
				cf = S.face(P + UP * (0.08 + i * 0.02), d) })
			local from = b.pos
			local start = S.ground(P - d * R)
			local h0 = b.hover or 6
			S.anim(0.5, function(a)
				if b.alive then
					b.pos = S.ground(from:Lerp(start, S.ease.out(a)))
					b.hover = h0 + (7 - h0) * a
					b.facing = d
				end
			end)
			wings(b.model, 50)
			S.say(b.model, (i == 1) and "SKRA-SKRA!" or "SKRAAA!", c, 0.9)
		end
		S.warn(P, 3.5, 1.3, c)
		-- picchiata a forbice
		G.after(1.3, function()
			for i = 1, #strips do
				S.remove(strips[i])
			end
			if not S.alive(rec) then
				return
			end
			for i = 1, #birds do
				local b = birds[i]
				local d = paths[i]
				local a0 = S.ground(P - d * R)
				local a1 = S.ground(P + d * R)
				local seen = {}
				local last = a0
				wings(b.model, -30)
				S.anim(0.4, function(a)
					if not b.alive then
						return
					end
					local p = a0:Lerp(a1, a)
					b.pos = p
					b.hover = 1.5 + 5.5 * math.abs(a - 0.5) * 2
					b.facing = d
					S.sweep(b, last + UP * 2, p + UP * 2, 2.2, 6 * k, { knock = 30, up = 18, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					wings(b.model, 0)
				end)
			end
		end, "arpia")
		-- vortice di piume nel punto d'incrocio
		G.after(1.5, function()
			if not S.alive(rec) then
				return
			end
			S.show("label", P + UP * 6, { tx = "FRUUUSH!", c = FEATHER, size = 1.1 })
			S.show("props", P + UP * 2, { mode = "wedge", c = item.colors[2] or FEATHER, n = 10, size = 0.5 })
			S.fx("vortex", { pos = P, r = 4, c = FEATHER, time = 0.8 })
			S.hit(me, P, 4, 4 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
		end, "arpia")
		G.after(2.1, function()
			for i = 1, #birds do
				birds[i].busy = nil
			end
		end, "arpia")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 0.8,
				next = G.now() + 0.6,
				fn = function(me, t)
					return scissor(me, t, rec)
				end,
			}
		end,
	}
end
