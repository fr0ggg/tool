-- POLPO (stella B): il polpo si pianta a terra e allunga fino a quattro tentacoli (si vedono arrivare,
-- con un cerchio viola sotto ogni nemico). Chi viene preso e' tirato in aria davanti a lui e sbattuto
-- contro gli altri presi ("BONK!"); se e' solo, viene sbattuto per terra due volte. Poi i tentacoli
-- mollano la presa, il polpo si gonfia e spruzza una nuvola d'inchiostro: chi ci resta dentro non
-- vede niente e gira a vuoto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 20, 40)
	local MARK = Color3.fromRGB(150, 70, 200)

	-- un pezzo di tentacolo (cilindro) tra due punti
	local function seg(p, a, b, d)
		local len = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(len, d, d)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 3, 2, 10)
		local c1 = item.colors[1] or Color3.fromRGB(160, 80, 170)
		local c2 = item.colors[2] or Color3.fromRGB(240, 150, 200)
		me.dash = nil
		me.busy = true
		S.hold(me, 3.4)
		-- fino a quattro nemici vicini
		local list = G.targets(me.team, me.pos, 26)
		local picks = {}
		for i = 1, #list do
			if #picks < 4 then
				picks[#picks + 1] = { u = list[i].u, at = S.ground(G.pos(list[i].u)) }
			end
		end
		if #picks == 0 then
			picks[1] = { u = t, at = S.ground(G.pos(t)) }
		end
		local base = me.pos + UP * (h * 0.35)
		local d = math.clamp(h * 0.18, 0.4, 1.4)
		local parts = {}
		for i = 1, #picks do
			local pk = picks[i]
			pk.a = S.part({ shape = "Cylinder", color = c1, life = 3.6 })
			pk.b = S.part({ shape = "Cylinder", color = c1, life = 3.6 })
			pk.tip = S.part({ shape = "Ball", size = Vector3.new(d * 1.3, d * 1.3, d * 1.3), color = c2, life = 3.6 })
			parts[#parts + 1] = pk.a
			parts[#parts + 1] = pk.b
			parts[#parts + 1] = pk.tip
			S.warn(pk.at, 3, 0.7, MARK)
		end
		local state = { reach = 0, grab = false, clap = me.pos + (me.facing or Vector3.new(0, 0, -1)) * (h + 3) + UP * 4, out = true }
		S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.3)
		S.say(model, "BLUB BLUB!", c2, 0.8)
		-- disegna i tentacoli ogni frame: arrivano, prendono, tirano, mollano
		S.loop(function(dt, tm)
			if not (me.alive and model.Parent and S.alive(rec)) then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return false
			end
			if not state.out then
				return false
			end
			for i = 1, #picks do
				local pk = picks[i]
				local goal = pk.at
				if pk.held and pk.u.alive then
					goal = G.pos(pk.u)
				end
				local tip = base:Lerp(goal + UP * 1, state.reach)
				local knee = base:Lerp(tip, 0.5) + UP * (2 + math.sin(tm * 6 + i) * 0.8) * state.reach
				if pk.a.Parent then
					seg(pk.a, base, knee, d * 1.2)
					seg(pk.b, knee, tip, d)
					pk.tip.CFrame = CFrame.new(tip)
				end
			end
			return true
		end, 4)
		S.anim(0.7, function(a)
			state.reach = S.ease.out(a)
		end)
		local function finish()
			state.out = false
			for i = 1, #parts do
				S.remove(parts[i])
			end
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.3)
			end
			me.busy = nil
			S.release(me)
		end
		S.seq({
			-- presa: solo chi e' rimasto sul suo cerchio
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				local held = {}
				for i = 1, #picks do
					local pk = picks[i]
					if pk.u.alive and (S.ground(G.pos(pk.u)) - pk.at).Magnitude <= 4 then
						pk.held = true
						held[#held + 1] = pk.u
						S.status(pk.u, "grab", 1.4, 1, me)
						S.fx("grab", { model = model, target = pk.u.model })
					end
				end
				state.held = held
				if #held == 0 then
					S.say(model, "BLUB?", c2, 0.6)
				end
			end },
			-- tirati in aria davanti al polpo
			{ 0.75, function()
				local held = state.held or {}
				S.anim(0.55, function(a, dt)
					for i = 1, #held do
						local o = held[i]
						if o.alive then
							local off = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * (#held > 1 and 2.5 or 0)
							local goal = state.clap + off * (1 - a)
							local delta = goal - G.pos(o)
							G.pull(o, delta * math.min(1, dt * 9))
						end
					end
				end)
			end },
			-- BONK!
			{ 1.35, function()
				local held = state.held or {}
				if #held == 0 or not me.alive then
					return
				end
				S.show("label", state.clap + UP * 2, { tx = "BONK!", c = c2 })
				S.fx("pop", { pos = state.clap, r = 3, c = Color3.new(1, 1, 1) })
				for i = 1, #held do
					local o = held[i]
					if o.alive then
						S.hitOne(me, o, (#held > 1 and 9 or 6) * k, { knock = 0, bag = rec })
					end
				end
				if #held == 1 then
					-- da solo: sbattuto per terra, due volte
					local o = held[1]
					S.seq({
						{ 0.05, function()
							if o.alive then
								G.knock(o, -UP * 60)
							end
						end },
						{ 0.35, function()
							if o.alive and me.alive then
								S.fx("thud", { pos = S.ground(G.pos(o)), r = 3 })
								S.say(G.pos(o) + UP * 3, "SBAM!", Color3.new(1, 1, 1), 0.6)
								S.hitOne(me, o, 5 * k, { knock = 10, bag = rec })
							end
						end },
					})
				end
			end },
			-- molla e si gonfia: avviso della nuvola d'inchiostro
			{ 1.8, function()
				S.anim(0.3, function(a)
					state.reach = 1 - a
				end, function()
					state.out = false
				end)
				if not me.alive then
					finish()
					return
				end
				S.warn(S.ground(state.clap), 8, 0.6, INK)
				S.pose(model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.3)
				S.show("tint", model, { c = INK, dur = 0.6 })
				S.say(model, "PFFF...", MARK, 0.6)
			end },
			{ 2.4, function()
				if not (me.alive and S.alive(rec)) then
					finish()
					return
				end
				local at = S.ground(state.clap)
				S.fx("cloud", { pos = at + UP * 2, r = 8, c = INK, time = 2.2 })
				S.show("smoke", at, { c = INK, n = 10, r = 7, dur = 2 })
				S.say(model, "SPLURT!", MARK, 0.8)
				local n, hit = S.hit(me, at, 8, 3 * k, { knock = 8, bag = rec })
				for i = 1, #hit do
					local o = hit[i].u
					S.status(o, "blind", 2, 1, me)
					S.status(o, "confuse", 1.6, 1, me)
					S.say(G.pos(o) + UP * 3, "???", Color3.new(1, 1, 1), 1.2)
				end
			end },
			{ 2.8, finish },
		})
		return true
	end

	return {
		route = "creature",
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 3,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
