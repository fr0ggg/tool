-- TRICERATOPO (stella B): il triceratopo pesta tre volte con le zampe davanti ("TUM! TUM! TUM!"),
-- il collare gli diventa rosso e davanti a lui si accende una corsia di cerchi. Poi carica a corna basse:
-- il primo nemico che incontra resta infilzato sulle corna e diventa il suo ariete; se c'e' un altro
-- nemico vicino, il triceratopo gira e ci si lancia contro usando la preda come ariete ("BONK!").
-- Alla fine frena di colpo, alza la testa e catapulta la preda in avanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 70, 40)
	local DUST = Color3.fromRGB(170, 140, 100)

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 4, 2.5, 12)
		me.busy = true
		me.dash = nil
		S.hold(me, 5)
		local st = { impaled = nil }
		local seen = {}
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				for _, j in ipairs({ "Head", "LegFL", "LegFR" }) do
					S.pose(model, j, CFrame.new(), 0.25)
				end
			end
		end
		local function horn()
			return me.pos + (me.facing or Vector3.new(0, 0, -1)) * (h * 0.9 + 1) + UP * (h * 0.5)
		end
		-- tiene la preda sulle corna
		S.loop(function(dt)
			if not (me.busy and me.alive and S.alive(rec)) then
				return false
			end
			local o = st.impaled
			if o and o.alive then
				G.pull(o, (horn() - G.pos(o)) * math.min(1, dt * 14))
			end
			return true
		end, 5)
		-- una carica lungo una corsia (gia' segnata); fine(dove) all'arrivo
		local function charge(from, to, time, fine)
			me.facing = G.flatDir(from, to)
			S.fx("dash", { model = model, c = DUST })
			local last = from
			local nextDust = 0
			S.anim(time, function(a)
				if not me.alive then
					return
				end
				local p = S.ground(from:Lerp(to, a))
				me.pos = p
				local list = S.sweep(me, last + UP * 1, p + UP * 1, h * 0.6, 0, { knock = 0, bag = rec }, {})
				last = p
				for i = 1, #list do
					local o = list[i]
					if not seen[o] then
						seen[o] = true
						if not st.impaled then
							st.impaled = o
							S.hitOne(me, o, 9 * k, { knock = 0, fx = item.fx, bag = rec })
							S.status(o, "grab", 1.5, 1, me)
							S.show("label", G.pos(o) + UP * 4, { tx = "INFILZATO!", c = RED })
						else
							S.hitOne(me, o, 7 * k, { knock = 0, bag = rec })
							local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
							if side:Dot(G.pos(o) - p) < 0 then
								side = -side
							end
							G.knock(o, side * 70 + UP * 30)
							S.say(G.pos(o) + UP * 3, "BONK!", Color3.new(1, 1, 1), 0.7)
						end
					end
				end
				if a >= nextDust then
					nextDust = a + 0.15
					S.fx("poof", { pos = p, r = 1.5, c = DUST })
				end
			end, fine)
		end
		-- corsia di cerchi d'avviso
		local function lane(from, to, time)
			local n = 4
			for i = 1, n do
				S.warn(S.ground(from:Lerp(to, i / n)), h * 0.6 + 1.5, time, RED)
			end
		end
		-- 1) tre pestoni e collare rosso
		local f = G.flatDir(me.pos, G.pos(t))
		me.facing = f
		local start = me.pos
		local goal = S.ground(G.pos(t) + f * 6)
		lane(start, goal, 1)
		S.show("tint", model, { c = RED, dur = 1 })
		for i = 0, 2 do
			G.after(i * 0.3, function()
				if model.Parent then
					local leg = i % 2 == 0 and "LegFL" or "LegFR"
					S.pose(model, leg, CFrame.Angles(math.rad(40), 0, 0), 0.1)
					G.after(0.15, function()
						if model.Parent then
							S.pose(model, leg, CFrame.new(), 0.08)
							S.fx("thud", { pos = me.pos + f * h * 0.5, r = 2 })
							S.show("props", me.pos + f * h * 0.5, { c = DUST, n = 5, mode = "cube" })
						end
					end, "pestone")
					S.say(model, "TUM!", DUST, 0.3)
				end
			end, "pestoni")
		end
		S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.8)
		S.seq({
			-- 2) carica a corna basse
			{ 1, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.say(model, "GRUUOOH!", RED, 0.7)
				charge(start, goal, 0.7, function()
					if not (me.alive and S.alive(rec)) then
						done()
						return
					end
					-- 3) se c'e' un altro nemico vicino, la preda diventa l'ariete
					local other = nil
					if st.impaled then
						for _, e in ipairs(G.targets(me.team, me.pos, 22)) do
							if e.u ~= st.impaled and not seen[e.u] then
								other = e.u
								break
							end
						end
					end
					local function finale()
						-- 4) frena e catapulta la preda
						S.fx("poof", { pos = me.pos + me.facing * 2, r = 3, c = DUST })
						S.pose(model, "Head", CFrame.Angles(math.rad(-45), 0, 0), 0.12)
						local o = st.impaled
						st.impaled = nil
						if o and o.alive then
							S.hitOne(me, o, 5 * k, { knock = 0, bag = rec })
							G.knock(o, me.facing * 70 + UP * 60)
							S.say(model, "VOLAAA!", RED, 0.8)
						end
						G.after(0.5, done, "triceratopo")
					end
					if other then
						local from = me.pos
						local to = S.ground(G.pos(other) + G.flatDir(from, G.pos(other)) * 4)
						lane(from, to, 0.6)
						me.facing = G.flatDir(from, to)
						S.say(model, "ARIETE!", RED, 0.6)
						S.seq({ { 0.6, function()
							if me.alive and S.alive(rec) then
								charge(from, to, 0.5, finale)
							else
								done()
							end
						end } })
					else
						finale()
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 4,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
