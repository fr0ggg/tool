-- NAUTILO (stella I, summon): il nautilo galleggia e spara bolle lente come sempre, ma ogni tanto fa
-- "FSST!" e nuota a reazione all'indietro, con la conchiglia davanti, girando attorno al nemico su una
-- SPIRALE sempre piu' stretta, proprio come quella del suo guscio. Dietro lascia una scia di bolle che
-- disegna la spirale per terra (il cerchio al centro e' l'avviso). Quando arriva in mezzo: "PLOP PLOP
-- PLOP!", tutte le bolle corrono al centro e scoppiano insieme, e chi c'e' resta tutto rallentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(240, 170, 110)
	local BUBBLE = Color3.fromRGB(170, 230, 255)
	local N = 14

	local function spiral(me, t, rec)
		local model = me.model
		if me.spirale or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BUBBLE)
		me.spirale = true
		S.hold(me, 2.4)
		local P = S.ground(G.pos(t))
		local out = G.flatDir(P, me.pos)
		if out.Magnitude < 0.1 then
			out = Vector3.new(0, 0, 1)
		end
		local R0, R1, TURNS = 10, 1.5, 1.75
		local b = math.log(R0 / R1) / (TURNS * math.pi * 2)
		local function at(a)
			local th = a * TURNS * math.pi * 2
			local r = R0 * math.exp(-b * th)
			return P + CFrame.Angles(0, th, 0):VectorToWorldSpace(out) * r
		end
		local y0 = me.pos.Y
		local bubbles = {}
		S.say(model, "FSST!", SHELL, 0.6)
		S.warn(P, 4.5, 1.65, c)
		-- prima raggiunge l'inizio della spirale, poi la percorre all'indietro
		local start = at(0)
		local from = me.pos
		S.anim(0.25, function(a)
			if me.alive then
				local p = from:Lerp(start, a)
				me.pos = Vector3.new(p.X, y0, p.Z)
			end
		end, function()
			local last = start
			S.anim(1.15, function(a)
				if not (me.alive and model.Parent) then
					return
				end
				local p = at(a)
				local v = p - last
				if v.Magnitude > 0.01 then
					-- nuota a reazione: guarda dalla parte opposta a dove va
					me.facing = -Vector3.new(v.X, 0, v.Z).Unit
				end
				me.pos = Vector3.new(p.X, y0, p.Z)
				last = p
				local want = math.floor(a * N)
				while #bubbles < want do
					local bp = S.ground(at(#bubbles / N)) + UP * (0.8 + (#bubbles % 3) * 0.3)
					bubbles[#bubbles + 1] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (1.4 - #bubbles * 0.05), cf = CFrame.new(bp), color = c, transp = 0.35, neon = true, life = 2.2 })
				end
			end)
		end)
		S.seq({
			{ 0.9, function()
				if me.alive then
					S.show("ring", P + UP * 0.3, { c = c, r = 4.5, dur = 0.7 })
				end
			end },
			-- tutte le bolle al centro: PLOP PLOP PLOP
			{ 1.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, #bubbles do
					local bb = bubbles[i]
					if bb.Parent then
						S.fly(bb, bb.Position, P + UP * 1.5, 0.2, 1, function()
							S.remove(bb)
						end)
					end
				end
			end },
			{ 1.68, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOP PLOP PLOP!", c = c, size = 1.1 })
				S.fx("pop", { c = c, pos = P + UP * 1.5, r = 4.5 })
				S.show("sparkle", P + UP * 2, { c = BUBBLE, n = 10 })
				S.hit(me, P, 4.5, 8 * k, { knock = 12, up = 10, slow = 2, fx = item.fx, bag = rec })
				S.say(model, "SPIRALE PERFETTA.", SHELL, 0.8)
			end },
			{ 2.3, function()
				me.spirale = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return spiral(me, t, rec)
				end,
			}
		end,
	}
end
