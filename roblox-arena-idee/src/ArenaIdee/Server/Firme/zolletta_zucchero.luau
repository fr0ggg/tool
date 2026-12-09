-- ZOLLETTA DI ZUCCHERO (stella J, mount): il cavallo bianco arriva al galoppo e carica come sempre. Ogni
-- tanto pero' per terra spunta una FILA DI ZOLLETTE che porta dritta al nemico (la corsia accesa e'
-- l'avviso). Il cavallo nitrisce "ZOLLETTE?!" e parte: "CRUNCH! CRUNCH! CRUNCH!", se le mangia tutte
-- correndo sempre piu' forte, e con la carica di zucchero travolge il nemico: "ZUCCHERO A MILLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUGAR = Color3.fromRGB(255, 255, 250)
	local GOLD = Color3.fromRGB(255, 215, 90)
	local N = 4

	local function rush(me, t, rec)
		if me.rush or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cS = item.colors[1] or SUGAR
		local c = G.fxColor(item.fx, GOLD)
		me.rush = true
		S.hold(me, 2.4)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local dist = (P - O).Magnitude
		local E = S.ground(P + d * 5)
		local cubes = {}
		for i = 1, N do
			local cp = O:Lerp(P, i / (N + 0.5))
			cubes[i] = S.part({ size = Vector3.new(1.2, 1.2, 1.2) * sz, cf = CFrame.new(cp + UP * 0.6 * sz) * CFrame.Angles(0, i, 0), color = cS, mat = "Sand", life = 2.6 })
			S.fx("spawn", { c = cS, pos = cp, r = 1 })
		end
		S.fx("line", { c = c, from = O + UP * 0.2, to = E + UP * 0.2, w = 1.2 })
		S.warn(P, 3 * sz, 0.8, c)
		S.warn(E, 4 * sz, 1.6, c)
		S.say(me.model, "ZOLLETTE?!", GOLD, 0.7)
		S.pose(me.model, "Tail", CFrame.Angles(-0.9, 0, 0), 0.3)
		S.show("glyphs", me, { tx = "!", c = GOLD, n = 3 })
		G.after(0.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen, prev, eaten = {}, me.pos, 0
			local T = 0.9
			S.anim(T, function(a)
				if not me.alive then
					return
				end
				local cur = O:Lerp(E, a * a)
				me.pos = cur
				me.facing = d
				me.hover = math.abs(math.sin(a * math.pi * 6)) * 1.2
				local along = (cur - O):Dot(d)
				while eaten < N and along >= dist * (eaten + 1) / (N + 0.5) - 1 do
					eaten = eaten + 1
					local cb = cubes[eaten]
					if cb and cb.Parent then
						S.show("label", cb.Position + UP * 3, { tx = "CRUNCH!", c = cS, size = 0.6 + eaten * 0.12 })
						S.show("sparkle", cb.Position, { c = GOLD, n = 4 })
						cb:Destroy()
					end
				end
				S.sweep(me, prev + UP * 2, cur + UP * 2, 2.8 * sz, 9 * k, { knock = 50, up = 14, fx = item.fx, bag = rec }, seen)
				prev = cur
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				S.pose(me.model, "Tail", CFrame.new(), 0.3)
				S.say(me.model, "ZUCCHERO A MILLE!", GOLD, 0.9)
				S.show("confetti", E + UP * 3, { c = cS, c2 = GOLD, n = 14 })
				S.fx("dash", { c = cS, model = me.model })
				S.hit(me, E, 4 * sz, 4 * k, { knock = 20, fx = item.fx, bag = rec })
			end)
		end, "zolletta corsa")
		G.after(2.5, function()
			me.rush = nil
			for i = 1, N do
				if cubes[i] and cubes[i].Parent then
					S.fade(cubes[i], 0.3)
				end
			end
		end, "zolletta fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return rush(me, t, rec)
				end,
			}
		end,
	}
end
