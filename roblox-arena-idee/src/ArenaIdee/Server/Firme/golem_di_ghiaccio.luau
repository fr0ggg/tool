-- GOLEM DI GHIACCIO (stella G, evocazione): il colosso fa da muro come sempre. Ogni tanto pesta i piedi e
-- davanti a lui si alza una LASTRA di ghiaccio alta e lucida; lui carica il pugno all'indietro mentre oltre
-- la lastra si accendono tre corsie azzurre a ventaglio (l'avviso). Poi "CRASH!": sfonda la lastra con un
-- pugno e le schegge partono a raffica verso il nemico, congelando chi prendono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local WHITE = Color3.fromRGB(240, 250, 255)

	local function smash(me, t, rec)
		if not (S.alive(rec) and me.alive and me.model and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local m = me.model
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local from = S.ground(me.pos)
		local dir = G.flatDir(from, G.pos(t))
		if dir.Magnitude < 0.01 then
			return false
		end
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local W = from + dir * 5 * sz
		local range = 22
		S.hold(me, 1.8)
		me.facing = dir
		S.fx("thud", { pos = from, r = 3 })
		S.say(m, "GRRR... CRIC!", c, 0.7)
		local wall = S.part({ size = Vector3.new(7 * sz, 0.2, 1.2), cf = S.face(W, dir), color = c, mat = "Glass", transp = 0.25, life = 1.6 })
		S.anim(0.35, function(a)
			if wall.Parent then
				local hh = 8 * sz * S.ease.back(a)
				wall.Size = Vector3.new(7 * sz, math.max(0.2, hh), 1.2)
				wall.CFrame = S.face(W + UP * hh / 2, dir)
			end
		end)
		S.pose(m, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.4)
		S.pose(m, "ArmL", CFrame.Angles(math.rad(20), 0, 0), 0.4)
		local lanes = {}
		for i = -1, 1 do
			local d = (CFrame.Angles(0, math.rad(i * 18), 0) * dir)
			lanes[#lanes + 1] = d
			local strip = S.part({ size = Vector3.new(2.6, 0.15, range), cf = S.face(W + d * (range / 2) + UP * 0.1, d), color = c, neon = true, transp = 0.5, life = 0.8 })
			S.fade(strip, 0.75)
		end
		S.seq({ { 0.8, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			if m.Parent then
				S.pose(m, "ArmR", CFrame.Angles(math.rad(85), 0, 0), 0.1)
				S.pose(m, "ArmL", CFrame.new(), 0.3)
				G.after(0.5, function()
					if m.Parent then
						S.pose(m, "ArmR", CFrame.new(), 0.3)
					end
				end, "golem braccio")
			end
			S.show("label", W + UP * 9, { tx = "CRASH!", c = WHITE, size = 1.3 })
			S.shake(W, 1)
			S.remove(wall)
			local seen = {}
			for i = 1, #lanes do
				local d = lanes[i]
				for j = 1, 2 do
					local sh = S.part({ shape = "Wedge", size = Vector3.new(0.8, 1.6, 2.4), color = c, mat = "Glass", transp = 0.15, life = 0.6 })
					local a0 = W + UP * (2 + j * 2) + d:Cross(UP) * (j - 1.5)
					S.fly(sh, a0, S.ground(W + d * range) + UP * 1.5, 0.35, 0, nil, 2)
				end
				local hits = S.sweep(me, W + UP * 2, W + d * range + UP * 2, 2.2, 9 * k, { knock = 30, fx = item.fx, bag = rec }, seen)
				for h = 1, #hits do
					S.status(hits[h], "freeze", 1, 1, me)
					S.say(hits[h].model, "BRRR!", WHITE, 0.7)
				end
			end
			S.show("props", W + UP * 4, { mode = "wedge", c = c, c2 = WHITE, n = 10, size = 0.5 })
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 24, pause = 1.6, next = G.now() + 0.5, fn = function(me, target)
				return smash(me, target, rec)
			end }
		end,
	}
end
