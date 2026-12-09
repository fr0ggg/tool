-- LIBRO PROIBITO (stella H, summon): il tomo oscuro avanza e picchia come sempre. Ogni tanto la copertina
-- si spalanca ("NON LEGGERMI...") e sotto il nemico si allarga una pozza d'inchiostro nero e verde. Quattro
-- tentacoli d'inchiostro escono dalla pozza ondeggiando... "TROPPO TARDI!": si chiudono su di lui, lo
-- appiccicano e lo tirano verso il libro, che si richiude di scatto con uno "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(20, 20, 30)
	local GREEN = Color3.fromRGB(60, 255, 120)

	local function ink(me, t, rec)
		if me.inking or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GREEN)
		me.inking = true
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local R = 4.5
		if me.cover then
			me.cover:open(0.3, 120)
		end
		S.say(me.model, "NON LEGGERMI...", c, 1)
		S.warn(P, R, 1.1, c)
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = INK, mat = "Glass", transp = 0.1, life = 2.6 })
		local tent = {}
		for i = 1, 4 do
			tent[i] = {}
			for j = 1, 3 do
				tent[i][j] = S.part({ shape = "Ball", size = Vector3.new(1.4 - j * 0.3, 1.4 - j * 0.3, 1.4 - j * 0.3), color = (j == 3) and c or INK, neon = j == 3, life = 2.6 })
			end
		end
		local grip = 0
		S.loop(function(dt, tt)
			if not pool.Parent then
				return false
			end
			local g = math.min(1, tt / 0.4)
			pool.CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
			pool.Size = Vector3.new(0.15, R * 2 * g, R * 2 * g)
			if tt >= 1.1 then
				grip = math.min(1, grip + dt * 6)
			end
			for i = 1, 4 do
				local a = i * math.pi / 2 + tt * 0.8
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local rise = math.min(1, math.max(0, (tt - 0.3) / 0.4))
				for j = 1, 3 do
					local p = tent[i][j]
					if p.Parent then
						local sway = math.sin(tt * 7 + i + j) * 0.6 * (1 - grip)
						local rr = (R - 1) * (1 - grip * j / 3.5)
						local h = (j * 1.3) * rise
						p.CFrame = CFrame.new(P + out * (rr + sway) + UP * h)
					end
				end
			end
			return tt < 2.2
		end, 2.4)
		G.after(1.1, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "TROPPO TARDI!", c = c, size = 1.1 })
			local _, list = S.hit(me, P, R, 8 * k, { knock = 0, fx = item.fx, bag = rec })
			S.warn(S.ground(G.pos(me)), 5, 0.8, c)
			local back = G.flatDir(P, G.pos(me))
			for i = 1, #(list or {}) do
				local v = list[i].u
				S.status(v, "glue", 0.6, 1, me)
				G.after(0.5, function()
					if v.alive and S.alive(rec) then
						G.knock(v, back * 55 + UP * 12)
					end
				end, "libro")
			end
		end, "libro")
		G.after(1.9, function()
			if me.cover then
				me.cover:close(0.08)
			end
			if S.alive(rec) and me.alive and me.model and me.model.Parent then
				S.say(me.model, "SBAM!", c, 0.6)
				S.fx("pulse", { c = c, pos = G.pos(me), r = 5 })
				S.hit(me, G.pos(me), 5, 5 * k, { knock = 35, fx = item.fx, bag = rec })
			end
			S.fade(pool, 0.5)
			for i = 1, 4 do
				for j = 1, 3 do
					S.fade(tent[i][j], 0.4)
				end
			end
			me.inking = nil
		end, "libro")
		return true
	end

	return {
		onUnit = function(u, rec)
			if u.model then
				local h = S.height(u.model)
				u.cover = S.lid(u.model, { size = Vector3.new(h * 0.7, 0.25, h * 0.5), pos = Vector3.new(0, h * 0.95, 0),
					hinge = Vector3.new(0, 0, h * 0.25), color = rec.item.colors[1] or INK })
			end
			u.special = { every = 7, range = 30, pause = 1.4, next = G.now() + 0.5, fn = function(me, t)
				return ink(me, t, rec)
			end }
		end,
	}
end
