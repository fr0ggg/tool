-- GHIACCIO (stella A): soffio gelato in primo piano (cinematica). Una riga di brina a terra
-- avvisa, poi un'onda di ghiaccio corre in avanti alzando cristalli: chi prende resta chiuso in
-- un blocco di ghiaccio. Poi gli dai un calcio: il blocco scivola come un disco da hockey verso
-- il nemico piu' vicino (la scia si vede prima) e travolge chi incontra.
return function(G, S)
	local ICE = Color3.fromRGB(150, 220, 255)
	local WHITE = Color3.fromRGB(235, 250, 255)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" and key ~= "ice" then
				t[key] = v
			end
		end
		return t
	end

	-- durata dell'idea (le idee custom vivono fino a rec.expires); kp resta solo come segnaposto locale
	local function keeper(rec, pos, secs)
		local p = S.part({ size = Vector3.new(0.2, 0.2, 0.2), pos = pos, transp = 1, life = secs + 2 })
		local own = S.owner(rec)
		local kp = {
			alive = true, root = p, pos = pos, height = 1, radius = 1, isBuild = true, untargetable = true,
			status = {}, buffs = {}, mods = { speed = 1, power = 1, armor = 0, jump = 1 },
			team = own and own.team, color = Color3.new(1, 1, 1), hp = 1, maxHp = 1,
		}
		rec.life = secs
		rec.expires = G.now() + secs
		return kp
	end

	local function run(rec, dir0)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local fx = fxOf(item)
		local c = G.fxColor(item.fx, ICE)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local range = 22 * sz
		local origin = S.ground(G.pos(u))
		-- l'onda parte verso il nemico piu' vicino davanti (o dove guardi)
		local e = S.enemy(u, range + 10)
		local dir = e and G.flatDir(origin, G.pos(e)) or dir0
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local hold = keeper(rec, origin, 6)
		rec.blocks = {}

		-- 1) soffio gelato e riga di brina (avviso 0,7 s)
		S.say(u.model, "FIUUUU...", WHITE, 0.9)
		S.fx("cone", { c = WHITE, dir = dir, from = G.pos(u) + UP * 1.5, range = 6 })
		S.cine(u, {
			title = "ONDA DI GELO!",
			c = WHITE,
			shots = {
				{ from = G.pos(u) + dir * 4 + side * 1.5 + UP * 1.6, at = G.pos(u) + UP * 1.4, t = 0.9, fov = 45 },
				{ from = G.pos(u) - dir * 7 + UP * 5, at = G.pos(u) + dir * (range * 0.7), t = 1.1, fov = 65 },
			},
		})
		for i = 1, 3 do
			S.warn(S.ground(origin + dir * (range * i / 3.4)), 3.5 + i, 0.7, c)
		end

		-- 2) l'onda: cristalli che spuntano in fila, chi e' nel cono viene chiuso nel ghiaccio
		local frozen = {}
		S.seq({
			{ 0.7, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, 5 do
					G.after((i - 1) * 0.09, function()
						if not S.alive(rec) then
							return
						end
						local g = S.ground(origin + dir * (range * i / 5) + side * ((i % 2) * 2 - 1) * 1.5)
						S.fx("spikes", { c = c, pos = g, r = 2.5 + i * 0.4 })
						local cr = S.part({
							size = Vector3.new(1.4, 0.2, 1.4) * sz, color = c, mat = "Ice", transp = 0.25, life = 3,
							cf = CFrame.new(g) * CFrame.Angles(0, i, math.rad(15 * ((i % 2) * 2 - 1))),
						})
						local base = cr.CFrame
						S.anim(0.25, function(a)
							if cr.Parent then
								local hgt = (2 + i * 0.5) * sz * S.ease.back(a)
								cr.Size = Vector3.new(1.4 * sz, math.max(0.2, hgt), 1.4 * sz)
								cr.CFrame = base * CFrame.new(0, hgt / 2, 0)
							end
						end)
						S.seq({ { 1.8, function()
							if cr.Parent then
								S.fade(cr, 0.5)
							end
						end } })
					end, "ghiaccio")
				end
				local cosA = math.cos(math.rad(25))
				local list = G.targets(u.team, origin, range)
				for i = 1, #list do
					local o = list[i].u
					local d = G.flatDir(origin, G.pos(o))
					if (d:Dot(dir) >= cosA or list[i].d < 3) and not frozen[o] then
						frozen[o] = true
						S.hit(u, G.pos(o), 0.3, 9 * k, { fx = fx, freeze = 2, knock = 0, bag = rec })
						local blk = S.part({ size = Vector3.new(4, 6, 4), color = c, mat = "Ice", transp = 0.45, life = 4.5 })
						rec.blocks[#rec.blocks + 1] = { p = blk, t = o }
						S.say(G.pos(o) + UP * 3, "BRRR!", WHITE, 0.8)
					end
				end
			end },
		})

		-- i blocchi seguono chi c'e' dentro
		S.loop(function()
			if not S.alive(rec) then
				return false
			end
			local any = false
			for i = 1, #rec.blocks do
				local b = rec.blocks[i]
				if b.p.Parent then
					any = true
					if b.t.alive then
						b.p.CFrame = CFrame.new(G.pos(b.t)) * CFrame.Angles(0, 0.3, 0)
					end
				end
			end
			return any or #rec.blocks == 0
		end, 5)

		-- 3) il calcio: ogni blocco scivola verso un altro nemico (scia d'avviso 0,6 s)
		S.seq({
			{ 2.0, function()
				if not S.alive(rec) then
					return
				end
				local kicked = false
				for i = 1, #rec.blocks do
					local b = rec.blocks[i]
					local o = b.t
					if o.alive and b.p.Parent then
						kicked = true
						local from = S.ground(G.pos(o))
						local slide = G.flatDir(G.pos(u), from)
						local near = G.targets(u.team, from, 25)
						for j = 1, #near do
							if near[j].u ~= o then
								slide = G.flatDir(from, G.pos(near[j].u))
								break
							end
						end
						local to = S.ground(from + slide * 20)
						S.fx("line", { c = c, from = from + UP * 0.5, to = to + UP * 0.5, w = 1.2 })
						S.warn(to, 3.5, 0.6, c)
						G.after(0.6, function()
							if not S.alive(rec) then
								return
							end
							S.fx("dash", { c = c, model = o.model })
							G.knock(o, slide * 95 + UP * 8)
							local skip = {}
							skip[o] = true
							S.line(u, from, to, 2.5, 8 * k, { fx = fx, knock = 55, skip = skip, bag = rec })
							S.hit(u, G.pos(o), 0.3, 6 * k, { fx = fx, knock = 0, bag = rec })
							S.say(from + UP * 3, "SBAM!", WHITE, 0.7)
						end, "calcio")
					end
				end
				if kicked and u.alive then
					S.say(u.model, "CALCIO!", WHITE, 0.8)
				end
			end },
			-- 4) i blocchi si rompono
			{ 3.6, function()
				for i = 1, #rec.blocks do
					local b = rec.blocks[i]
					if b.p.Parent then
						S.fx("pop", { c = c, pos = b.p.Position, r = 3 })
						S.fade(b.p, 0.3)
					end
				end
			end },
			{ 4.2, function()
				hold.alive = false
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			run(rec, dir or S.dir(u))
		end,
		onEnd = function(rec)
			for _, b in ipairs(rec.blocks or {}) do
				if b.p.Parent then
					S.fade(b.p, 0.3)
				end
			end
		end,
	}
end
