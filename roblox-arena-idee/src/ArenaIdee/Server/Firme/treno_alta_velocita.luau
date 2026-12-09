-- TRENO AD ALTA VELOCITA (stella J, mount): il treno sfreccia e travolge come sempre. Ogni tanto si
-- ferma, "DIN DON!", e parte l'annuncio: "TRENO IN TRANSITO! STATE DIETRO LA LINEA GIALLA!". A terra
-- si dipingono due linee gialle ai lati della corsia. Il treno passa in un lampo (restano solo le sue
-- sagome sfocate)... silenzio... "...?" e mezzo secondo dopo arriva lo spostamento d'aria: "WHOOOSH!",
-- e chi era tra le linee vola via girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local WIND = Color3.fromRGB(220, 240, 255)

	local function transit(me, t, rec)
		local model = me.model
		if me.transito or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 40, 40))
		local white = item.colors[1] or Color3.fromRGB(245, 245, 245)
		me.transito = true
		me.dash = nil
		S.hold(me, 2.4)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local E = S.ground(P + d * 14)
		local L = (E - O).Magnitude
		local W = 3.6
		local mid = O + d * (L / 2) + UP * 0.08
		for s = -1, 1, 2 do
			S.part({ size = Vector3.new(0.6, 0.1, L), cf = S.face(mid + side * (W * s), d), color = YELLOW, neon = true, life = 1.6 })
		end
		S.part({ size = Vector3.new(W * 2 - 0.6, 0.06, L), cf = S.face(mid, d), color = c, neon = true, transp = 0.75, life = 1.6 })
		S.show("bubble", O + UP * (S.height(model) + 3), { tx = "DIN DON! TRENO IN TRANSITO! STATE DIETRO LA LINEA GIALLA!", c = YELLOW })
		-- i fari lampeggiano mentre aspetta
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = white, neon = true, life = 1, cf = CFrame.new(O + d * 3 + UP * 2) })
		S.loop(function(dt, tt)
			if not lamp.Parent or tt > 0.9 then
				return false
			end
			lamp.Transparency = (math.floor(tt * 8) % 2 == 0) and 0 or 0.8
			return true
		end, 1)
		-- il passaggio lampo
		G.after(0.9, function()
			S.remove(lamp)
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen, last = {}, O + UP * 2
			S.anim(0.2, function(a)
				if not me.alive then
					return
				end
				local cur = O:Lerp(E, a)
				me.pos = S.ground(cur)
				me.facing = d
				S.sweep(me, last, cur + UP * 2, 2.6, 3 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
				last = cur + UP * 2
			end)
			-- le sagome sfocate lungo la corsia
			for i = 1, 4 do
				local g = S.part({ size = Vector3.new(3, 3.4, 7), cf = S.face(O + d * (L * i / 5) + UP * 1.9, d), color = white, transp = 0.55, life = 0.6 })
				S.fade(g, 0.4 + i * 0.05)
			end
		end, "treno passaggio")
		G.after(1.15, function()
			if me.alive and S.alive(rec) then
				S.say(P + UP * 3, "...?", Color3.new(1, 1, 1), 0.4)
			end
		end, "treno silenzio")
		G.after(1.55, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = "WHOOOSH!", c = WIND, size = 1.4 })
			S.show("smoke", P + UP * 2, { c = WIND, n = 6, r = 3 })
			S.show("shake", P, { r = 20, size = 0.7 })
			local list = G.targets(me.team, P, L)
			S.line(me, O + UP * 2, E + UP * 2, W, 9 * k, { knock = 38, up = 18, fx = item.fx, bag = rec })
			for i = 1, #list do
				local v = list[i].u
				if v.alive and G.hitDist(v, O, E) <= W then
					S.status(v, "confuse", 1.2, 1, me)
				end
			end
		end, "treno vento")
		G.after(2.4, function()
			me.transito = nil
		end, "treno fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 34, pause = 2.2, next = G.now() + 0.4, fn = function(me, t)
				return transit(me, t, rec)
			end }
		end,
	}
end
