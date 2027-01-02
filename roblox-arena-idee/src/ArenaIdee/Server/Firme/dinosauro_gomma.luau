-- DINOSAURO DI GOMMA (stella M, summon): il T-rex di gomma morde e squittisce come sempre. Ogni tanto
-- pero' si ferma, alza il muso e sogna di essere ENORME: "SONO UN GIGANTE!". Verso il nemico arrivano
-- tre IMPRONTE giganti di un dinosauro invisibile, fatte di gomma: ogni piedone cala dall'alto sul suo
-- cerchio con uno squittio, "SQUIK!... SQUIK!...", e l'ultimo pesta proprio il nemico: "SQUIIIIK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOE = Color3.fromRGB(250, 245, 230)

	local function dream(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(140, 230, 110)
		local c2 = item.colors[2] or Color3.fromRGB(250, 220, 60)
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		S.hold(me, 2.4)
		S.pose(me.model, "Head", CFrame.Angles(-0.5, 0, 0), 0.25)
		S.pose(me.model, "Jaw", CFrame.Angles(0.5, 0, 0), 0.25)
		S.say(me.model, "SONO UN GIGANTE!", c2, 0.9)
		S.show("glyphs", me.model, { tx = "!", c = c2, n = 3 })
		local steps = {
			{ pos = S.ground(P - d * 7 + side * 1.6), r = 3, dmg = 4, word = "SQUIK!" },
			{ pos = S.ground(P - d * 3.5 - side * 1.6), r = 3, dmg = 4, word = "SQUIK!" },
			{ pos = P, r = 4.5, dmg = 9, word = "SQUIIIIK!" },
		}
		for i = 1, 3 do
			local s = steps[i]
			local t0 = 0.3 + (i - 1) * 0.55
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.warn(s.pos, s.r, 0.65, c)
				local sc = s.r / 3
				local pad = S.part({ shape = "Cylinder", size = Vector3.new(1, 4, 4.4) * sc, color = c1, mat = "SmoothPlastic", life = 1.5 })
				local toes = {}
				for j = 1, 3 do
					toes[j] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5) * sc, color = TOE, life = 1.5 })
				end
				local face = S.face(s.pos, d)
				local function put(h)
					local base = face * CFrame.new(0, 0.6 * sc + h, 0)
					pad.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					for j = 1, 3 do
						toes[j].CFrame = base * CFrame.new((j - 2) * 1.3 * sc, 0, -2.4 * sc + math.abs(j - 2) * 0.4 * sc)
					end
				end
				put(16)
				S.anim(0.65, function(a)
					put(16 * (1 - a * a))
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", s.pos + UP * 5, { tx = s.word, c = c2, size = (i == 3) and 1.4 or 0.9 })
					S.fx("thud", { pos = s.pos, r = s.r })
					S.shake(s.pos, (i == 3) and 0.8 or 0.4)
					local opts = { knock = (i == 3) and 18 or 6, fx = item.fx, bag = rec }
					if i == 3 then
						opts.up = 10
						opts.stun = 0.6
						S.show("ring", s.pos + UP * 0.5, { c = c1, r = 6, n = 2 })
					end
					S.hit(u, s.pos, s.r, s.dmg * k, opts)
					G.after(0.4, function()
						S.fade(pad, 0.4)
						for j = 1, 3 do
							S.fade(toes[j], 0.4)
						end
					end, "gomma impronta")
				end)
			end, "gomma passo")
		end
		G.after(2.2, function()
			if me.alive and me.model then
				S.pose(me.model, "Head", CFrame.new(), 0.25)
				S.pose(me.model, "Jaw", CFrame.new(), 0.25)
				S.say(me.model, "squik!", c1, 0.6)
			end
		end, "gomma fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 36,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return dream(me, t, rec)
				end,
			}
		end,
	}
end
