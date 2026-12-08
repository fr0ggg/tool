-- PTERODATTILO (stella B): lo pterodattilo sale in alto con uno strillo, poi plana in picchiata sul
-- cerchio segnato e afferra il nemico con le zampe. Lo porta su strillando mentre poco piu' in la',
-- sopra un altro nemico (se c'e'), compare un nido di rametti con due pulcini affamati. Lo lascia cadere
-- dritto nel nido: schianto su tutti quelli che ci sono dentro, che restano incastrati fra i rametti
-- mentre i pulcini li beccano ("PIO PIO!"). Poi il nido si sfascia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TWIG = Color3.fromRGB(120, 85, 50)
	local CHICK = Color3.fromRGB(255, 220, 80)
	local SCREAM = Color3.fromRGB(255, 200, 150)

	local function nest(at, life)
		local parts = {}
		for i = 1, 6 do
			local ang = i * math.pi / 3
			local p = at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.2 + UP * 0.6
			local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			parts[#parts + 1] = S.part({ shape = "Cylinder", size = Vector3.new(3.8, 0.7, 0.7), cf = CFrame.lookAt(p, p + tang) * CFrame.Angles(0, math.pi / 2, (i % 2) * 0.3), color = TWIG, mat = "Wood", life = life })
		end
		local chicks = {}
		for i = 1, 2 do
			local p = at + Vector3.new(i == 1 and -1.6 or 1.6, 1.2, 2.2)
			local body = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), cf = CFrame.new(p), color = CHICK, life = life })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.6), cf = CFrame.new(p + Vector3.new(0, 0, -0.75)), color = Color3.fromRGB(255, 140, 30), life = life })
			parts[#parts + 1] = body
			parts[#parts + 1] = beak
			chicks[i] = { body = body, beak = beak, home = p }
		end
		return parts, chicks
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		me.busy = true
		me.dash = nil
		S.hold(me, 5)
		local h0 = me.hover or 8
		local st = { held = nil }
		local nparts = {}
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "WingL", CFrame.new(), 0.25)
				S.pose(model, "WingR", CFrame.new(), 0.25)
				S.pose(model, "Head", CFrame.new(), 0.25)
			end
		end
		-- 1) sale con uno strillo
		S.say(model, "SKREEEE!", SCREAM, 0.8)
		S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.2)
		S.anim(0.5, function(a)
			if me.alive then
				me.hover = h0 + (18 - h0) * S.ease.out(a)
			end
		end)
		local at
		S.seq({
			-- 2) cerchio d'avviso e picchiata
			{ 0.45, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					done()
					return
				end
				at = S.ground(G.pos(t))
				S.warn(at, 3.5, 0.8, SCREAM)
				S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-40)), 0.3)
				S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(40)), 0.3)
				local from = me.pos
				S.seq({ { 0.3, function()
					S.anim(0.5, function(a)
						if me.alive then
							me.pos = S.ground(from:Lerp(at, S.ease.inOut(a)))
							me.hover = 18 - 16 * S.ease.inOut(a)
							me.facing = G.flatDir(from, at)
						end
					end, function()
						if not me.alive then
							done()
							return
						end
						if t.alive and (S.ground(G.pos(t)) - at).Magnitude <= 4 then
							st.held = t
							S.hitOne(me, t, 6 * k, { knock = 0, fx = item.fx, bag = rec })
							S.status(t, "grab", 2.2, 1, me)
							S.show("label", G.pos(t) + UP * 4, { tx = "PRESO!", c = SCREAM })
						else
							S.fx("poof", { pos = at, r = 3 })
							S.say(model, "SKRA?", SCREAM, 0.6)
						end
					end)
				end } })
			end },
			-- 3) lo porta su; il nido compare sopra un altro nemico (o poco piu' in la')
			{ 1.3, function()
				local o = st.held
				if not (o and me.alive and S.alive(rec)) then
					done()
					return
				end
				S.say(model, "SKREE-SKREE!", SCREAM, 0.8)
				S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(40)), 0.15)
				S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-40)), 0.15)
				local drop = nil
				for _, e in ipairs(G.targets(me.team, me.pos, 30)) do
					if e.u ~= o then
						drop = S.ground(G.pos(e.u))
						break
					end
				end
				if not drop then
					drop = S.ground(me.pos + (me.facing or Vector3.new(0, 0, -1)) * 10)
				end
				local parts, chicks = nest(drop, 3.4)
				nparts = parts
				st.chicks = chicks
				st.drop = drop
				S.warn(drop, 4, 1.45, TWIG)
				S.fx("build", { pos = drop, r = 3, c = TWIG })
				local from = me.pos
				S.anim(1, function(a, dt)
					if me.alive then
						me.pos = S.ground(from:Lerp(drop, S.ease.inOut(a)))
						me.hover = 2 + 12 * S.ease.out(math.min(1, a * 1.5))
						me.facing = G.flatDir(from, drop)
						if o.alive then
							local feet = me.pos + UP * (me.hover - 2)
							G.pull(o, (feet - G.pos(o)) * math.min(1, dt * 10))
						end
					end
				end)
			end },
			-- 4) lo lascia cadere nel nido
			{ 2.35, function()
				local o = st.held
				st.held = nil
				st.dropped = o
				if o and o.alive then
					G.knock(o, -UP * 80)
					S.say(model, "SKRAAA!", SCREAM, 0.6)
				end
			end },
			{ 2.75, function()
				if not (me.alive and S.alive(rec) and st.drop) then
					done()
					return
				end
				local drop = st.drop
				S.fx("thud", { pos = drop, r = 4 })
				S.shake(drop, 1.3)
				-- chi e' stato lasciato cadere si fa male comunque (la caduta); gli altri solo se sono nel nido
				local skip = {}
				local inside = {}
				local o = st.dropped
				if o and o.alive then
					skip[o] = true
					S.hitOne(me, o, 9 * k, { knock = 0, bag = rec })
					if (S.ground(G.pos(o)) - drop).Magnitude <= 5 then
						inside[#inside + 1] = o
						S.status(o, "glue", 1.2, 1, me)
					end
				end
				local _, list = S.hit(me, drop, 4, 9 * k, { knock = 0, skip = skip, bag = rec })
				for i = 1, #list do
					inside[#inside + 1] = list[i].u
					S.status(list[i].u, "glue", 1.2, 1, me)
				end
				st.inside = inside
				S.show("label", drop + UP * 5, { tx = "NEL NIDO!", c = CHICK })
			end },
			-- 5) i pulcini beccano
			{ 3, function()
				local chicks = st.chicks or {}
				for i = 1, #chicks do
					local ch = chicks[i]
					S.anim(0.9, function(a)
						if ch.body.Parent then
							local bob = math.abs(math.sin(a * math.pi * 4)) * 0.8
							ch.body.CFrame = CFrame.new(ch.home + Vector3.new(0, 0, -bob))
							ch.beak.CFrame = CFrame.new(ch.home + Vector3.new(0, -bob * 0.5, -0.75 - bob))
						end
					end)
					S.say(ch.body, "PIO PIO!", CHICK, 0.8)
				end
				for n = 0, 1 do
					G.after(0.2 + n * 0.4, function()
						if not (S.alive(rec) and me.alive) then
							return
						end
						for _, o in ipairs(st.inside or {}) do
							if o.alive and st.drop and (S.ground(G.pos(o)) - st.drop).Magnitude <= 5 then
								S.hitOne(me, o, 2 * k, { knock = 0, bag = rec })
								S.fx("hit", { amt = 0, pos = G.pos(o) + UP * 1, c = CHICK })
							end
						end
					end, "becchi")
				end
			end },
			-- 6) il nido si sfascia
			{ 4.1, function()
				if st.drop then
					S.show("props", st.drop + UP * 1, { c = TWIG, n = 10, mode = "cyl" })
				end
				for i = 1, #nparts do
					S.remove(nparts[i])
				end
				done()
			end },
		})
		return true
	end

	return {
		spec = { atk = "fly" },
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 4.5,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
