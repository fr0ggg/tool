-- UNICORNO (stella A): dietro l'unicorno compare un arcobaleno, lui si impenna e nitrisce
-- (cinematica). In battaglia alterna due mosse:
--  - GALOPPO ARCOBALENO: la corsia si colora (0,6 s), poi galoppa travolgendo chi c'e' e lascia
--    una scia arcobaleno che cura chi l'ha creato e rallenta i nemici che la pestano;
--  - GLITTER: abbassa il corno, il punto si illumina (0,6 s) e una pioggia di brillantini fa
--    girare in tondo chi colpisce.
-- (Non si cavalca: nel PvP le idee agiscono da sole.)
return function(G, S)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local PINK = Color3.fromRGB(255, 150, 220)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 160, 50), Color3.fromRGB(255, 235, 70),
		Color3.fromRGB(90, 220, 110), Color3.fromRGB(90, 150, 255),
	}

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		return t
	end

	local function headPos(me)
		local h = math.clamp(me.height or 4, 2, 12)
		return me.pos + UP * (h * 0.85) + me.facing * (h * 0.55)
	end

	-- GALOPPO ARCOBALENO
	local function gallop(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local dir = G.flatDir(me.pos, G.pos(t))
		local start = me.pos
		local len = 22
		local stop = S.ground(start + dir * len)
		local speed = me.speed
		me.speed = 0
		me.facing = dir
		S.fx("line", { c = PINK, from = start + UP * 0.4, to = stop + UP * 0.4, w = 2.5 })
		S.warn(stop, 4, 0.6, PINK)
		S.say(me.model, "IIIIH!", PINK, 0.6)
		S.pose(me.model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.3)
		local trail = {}
		local hit = {}
		S.seq({
			{ 0.6, function()
				if not (me.alive and S.alive(rec)) then
					me.speed = speed
					return
				end
				S.fx("dash", { c = PINK, model = me.model })
				local laid = 0
				local last = start
				S.anim(0.75, function(a)
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.facing = dir
					me.pos = S.ground(start:Lerp(stop, a))
					laid = laid + (me.pos - last).Magnitude
					last = me.pos
					if laid >= 3.6 and #trail < 7 then
						laid = 0
						local g = me.pos
						local col = RAINBOW[(#trail % #RAINBOW) + 1]
						trail[#trail + 1] = { pos = g, p = S.part({ size = Vector3.new(3, 0.2, 3.8), cf = S.face(g + UP * 0.1, dir), color = col, neon = true, transp = 0.2, life = 4 }) }
					end
					local _, list = S.hit(me, me.pos + UP, (me.radius or 2) + 1.2, 9 * k, { fx = fxOf(item), knock = 45, skip = hit, bag = rec })
					for i = 1, #list do
						hit[list[i].u] = true
					end
				end, function()
					me.speed = speed
					if me.model then
						S.pose(me.model, "Head", CFrame.new(), 0.3)
					end
				end)
				-- la scia: cura chi l'ha creato, rallenta i nemici
				local own = S.owner(rec)
				local healAt, slowCd = 0, {}
				rec.healed = rec.healed or 0
				S.loop(function(dt, tt)
					if not S.alive(rec) or tt > 4 then
						return false
					end
					for i = 1, #trail do
						local tr = trail[i]
						if tr.p.Parent then
							if own and own.alive and tt >= healAt and rec.healed < 24 and (G.pos(own) - tr.pos).Magnitude < 3.5 then
								healAt = tt + 0.3
								rec.healed = rec.healed + 1.5
								G.heal(own, 1.5, own)
								S.fx("heal", { amt = 1.5, pos = G.pos(own) + UP * 2 })
							end
							local list = G.targets(me.team, tr.pos, 2.2)
							for j = 1, #list do
								local o = list[j].u
								if tt >= (slowCd[o] or 0) then
									slowCd[o] = tt + 1.2
									S.status(o, "slow", 1.5, 0.5, me)
								end
							end
						end
					end
					return true
				end, 5)
			end },
		})
		return true
	end

	-- GLITTER dal corno
	local function glitter(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local tp = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, tp)
		S.pose(me.model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.25)
		local glow = S.part({ size = Vector3.new(0.8, 0.8, 0.8), pos = headPos(me), shape = "Ball", color = PINK, neon = true, transp = 0.2, life = 0.9 })
		S.warn(tp, 4, 0.6, PINK)
		S.say(me.model, "BRILLA!", PINK, 0.6)
		S.seq({
			{ 0.6, function()
				if glow.Parent then
					S.remove(glow)
				end
				if not (me.alive and me.model and me.model.Parent and S.alive(rec)) then
					return
				end
				S.pose(me.model, "Head", CFrame.new(), 0.25)
				local from = headPos(me)
				for i = 1, 6 do
					local sp = S.part({ size = Vector3.new(0.35, 0.35, 0.35), color = RAINBOW[(i % #RAINBOW) + 1], neon = true, life = 0.8 })
					local land = tp + UP * 0.8 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 3
					S.fly(sp, from, land, 0.3, 2, function()
						S.remove(sp)
					end, 2)
				end
				G.after(0.3, function()
					if not S.alive(rec) then
						return
					end
					S.fx("vortex", { c = PINK, pos = tp, r = 3, time = 1.2 })
					local _, list = S.hit(me, tp + UP, 4, 5 * k, { fx = fxOf(item), knock = 5, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 2, 1, me)
						S.say(G.pos(list[i].u) + UP * 3, "GIRA GIRA!", PINK, 1)
					end
				end, "glitter")
			end },
		})
		return true
	end

	return {
		spec = { atk = "bite" },
		onSpawn = function(rec)
			local u = S.owner(rec)
			local me = rec.units[1]
			rec.life = 11
			rec.expires = G.now() + 11
			if not (u and me and me.model) then
				return
			end
			local p = me.pos
			local h = math.clamp(me.height or 4, 2, 12)
			local toCam = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toCam.Z, 0, toCam.X)
			-- l'arcobaleno dietro l'unicorno (5 colori x 4 pezzi)
			local c0 = p - toCam * 4
			local R = h * 1.6
			local segs = {}
			for i = 1, #RAINBOW do
				for j = 1, 4 do
					segs[#segs + 1] = { i = i, j = j, p = S.part({ size = Vector3.new(0.6, 0.6, 1), color = RAINBOW[i], neon = true, transp = 0.15, life = 3.4 }) }
				end
			end
			S.anim(0.7, function(a)
				local grow = S.ease.back(a)
				for _, s in ipairs(segs) do
					if s.p.Parent then
						local ri = math.max(0.3, (R - (s.i - 1) * 0.6) * grow)
						local aj = (s.j - 0.5) * math.pi / 4
						local pt = c0 + side * (math.cos(aj) * ri) + UP * (math.sin(aj) * ri)
						local tan = side * (-math.sin(aj)) + UP * math.cos(aj)
						s.p.Size = Vector3.new(0.6, 0.6, math.max(0.2, 2 * ri * math.sin(math.pi / 8) * 1.1))
						s.p.CFrame = CFrame.lookAt(pt, pt + tan)
					end
				end
			end)
			S.seq({
				{ 2.6, function()
					for _, s in ipairs(segs) do
						if s.p.Parent then
							S.fade(s.p, 0.6)
						end
					end
				end },
			})
			-- si impenna e nitrisce (niente danni all'entrata)
			local speed = me.speed
			me.speed = 0
			S.pose(me.model, "LegFL", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
			S.pose(me.model, "LegFR", CFrame.Angles(math.rad(-60), 0, 0), 0.3)
			S.pose(me.model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
			S.anim(0.9, function(a)
				if me.alive then
					me.hover = 1.2 * math.sin(a * math.pi)
				end
			end)
			S.say(me.model, "IIIIIHHH!", PINK, 1.2)
			S.fx("spawn", { c = PINK, pos = p, r = 4 })
			S.cine(u, {
				title = "GALOPPO ARCOBALENO!",
				c = PINK,
				shots = {
					{ from = p + toCam * (h * 3) + UP * (h * 0.6), at = p + UP * (h * 0.9), t = 1.1, fov = 55 },
					{ from = p + side * (h * 2.5) + UP * 0.8, at = p + UP * (h * 0.7), t = 0.9, fov = 60 },
				},
			})
			S.seq({
				{ 0.9, function()
					if me.alive and me.model then
						me.hover = 0
						me.speed = speed
						S.pose(me.model, "LegFL", CFrame.new(), 0.25)
						S.pose(me.model, "LegFR", CFrame.new(), 0.25)
						S.pose(me.model, "Head", CFrame.new(), 0.25)
						S.shake(me.pos, 0.8)
					end
				end },
			})
			if me.special then
				me.special.next = G.now() + 1.6
			end
		end,
		onUnit = function(u, rec)
			-- il morso normale e' leggero: le mosse vere sono galoppo e glitter
			u.dmg = math.max(4, (rec.item.d or 30) * 0.3)
			u.special = {
				every = 4.5,
				range = 30,
				pause = 1.5,
				fn = function(me, t)
					rec.uniN = (rec.uniN or 0) + 1
					if rec.uniN % 2 == 1 then
						return gallop(me, t, rec)
					end
					return glitter(me, t, rec)
				end,
			}
		end,
	}
end
