-- COMETA (stella E, cavalcatura): la cometa ti carica sul dorso ("SALI A BORDO!") e sfreccia a mezz'aria
-- girando attorno al nemico: sotto di lei restano chiazze di ghiaccio che brillano e rallentano chi ci
-- passa sopra. Poi ti lascia giu' ("TIENITI!"... "GIU'!"): sul punto mirato si accende un cerchio
-- azzurro (l'avviso), la cometa sale in alto e si schianta li' in mezzo con una pioggia di schegge gelate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local CORE = Color3.fromRGB(255, 250, 220)

	local function bez(a, b, c, t)
		return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
	end

	local function streak(me, t, rec)
		if me.busy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local owner = S.owner(rec)
		me.busy = true
		me.dash = nil
		S.hold(me, 2.6)
		if not rec.cometRode and owner and owner.alive and (G.pos(owner) - me.pos).Magnitude < 30 then
			rec.cometRode = true
			S.ride(owner, me.model, 1.1)
			S.say(owner.model, "SALI A BORDO!", c, 0.8)
		end
		S.say(me.model, "FIIUUUU!", CORE, 0.8)
		-- il giro attorno al nemico, lasciando chiazze di ghiaccio
		local A = me.pos
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(A, tp)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local B = tp + side * 7
		local C = tp + dir * 6 - side * 3
		local patches, lastDrop = {}, 0
		S.anim(1.1, function(a)
			if not me.alive then
				return
			end
			me.pos = S.ground(bez(A, B, C, a))
			me.hover = 5 + math.sin(a * math.pi) * 2
			local d = bez(A, B, C, math.min(1, a + 0.05)) - bez(A, B, C, a)
			if d.Magnitude > 0.01 then
				me.facing = Vector3.new(d.X, 0, d.Z).Unit
			end
			if a - lastDrop > 0.15 and #patches < 7 then
				lastDrop = a
				patches[#patches + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4, 4), color = c, mat = "Ice", transp = 0.25,
					cf = CFrame.new(me.pos + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = 4 })
			end
		end)
		-- le chiazze rallentano (senza danni)
		local tick = 0
		S.loop(function(dt, time)
			if not S.alive(rec) or time > 4 then
				return false
			end
			tick = tick + dt
			if tick > 0.25 then
				tick = 0
				for i = 1, #patches do
					if patches[i].Parent then
						S.hit(me, patches[i].Position, 2, 0, { knock = 0, slow = 1, bag = rec })
					end
				end
			end
			return true
		end, 4.5)
		-- dove si schianta: il punto mirato da chi l'ha creata (o il nemico), fissato con l'avviso
		local crash
		S.seq({
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local aim = rec.ps and rec.ps.aim and rec.ps.aim.pos
				crash = S.ground((aim and (aim - me.pos).Magnitude < 50) and aim or G.pos(t))
				if owner then
					S.unride(owner)
					S.say(owner.model, "GIU'!", c, 0.7)
				end
				S.warn(crash, 5, 0.85, c)
				S.say(me.model, "TIENITI!", CORE, 0.6)
			end },
			{ 1.1, function()
				if not (me.alive and crash) then
					return
				end
				local from, h0 = me.pos, me.hover
				S.anim(0.65, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(crash, S.ease.inOut(a)))
						me.hover = h0 + math.sin(a * math.pi) * 10 * (1 - a) + (0 - h0) * a
					end
				end)
			end },
			{ 1.75, function()
				if not (me.alive and crash and S.alive(rec)) then
					return
				end
				S.boom(me, crash, 5, 12 * k, { knock = 50, up = 15, slow = 1.5, fx = item.fx, c = c, bag = rec })
				S.fx("spikes", { pos = crash, r = 5, c = c })
				S.fx("crater", { pos = crash, r = 4 })
				S.shake(crash, 1)
				S.show("label", crash + UP * 5, { tx = "SCHIANTO!", c = c })
			end },
			{ 2.4, function()
				me.busy = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 60, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return streak(me, target, rec)
			end }
		end,
	}
end
