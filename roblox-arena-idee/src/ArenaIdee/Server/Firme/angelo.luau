-- ANGELO (stella B): una colonna di luce scende dal cielo e l'angelo ci cala dentro piano, con un coro
-- "AAAAH~"; intanto attorno a te cadono piume che ti curano. In battaglia l'aureola si stacca dalla sua
-- testa, gira e si allarga volando sopra il nemico (cerchio dorato a terra), poi cala attorno a lui e si
-- stringe come un anello di luce che lo blocca. Torna sulla testa dell'angelo e cadono altre piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 90)
	local LIGHT = Color3.fromRGB(255, 250, 220)

	-- piume che scendono ondeggiando attorno a chi crea l'idea e lo curano un po'
	local function feathers(rec, n, amt)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		for i = 1, n do
			G.after(i * 0.2, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				local p0 = G.pos(u) + Vector3.new(math.random(-4, 4), 9 + math.random() * 3, math.random(-4, 4))
				local fe = S.part({ size = Vector3.new(0.25, 0.08, 1.1), color = Color3.new(1, 1, 1), mat = "Fabric", life = 2 })
				local sw = math.random() * 6
				S.anim(1.4, function(a)
					if fe.Parent then
						local p = p0 + Vector3.new(math.sin(a * 8 + sw) * 1.2, -8 * a, 0)
						fe.CFrame = CFrame.new(p) * CFrame.Angles(math.sin(a * 8 + sw) * 0.6, a * 4, 0)
					end
				end, function()
					S.remove(fe)
					if u.alive then
						G.heal(u, amt, u)
						S.fx("heal", { amt = amt, pos = G.pos(u) + UP * 3 })
					end
				end)
			end, "piume")
		end
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 5, 3, 12)
		local c = item.colors[3] or GOLD
		me.busy = true
		me.dash = nil
		S.hold(me, 3.8)
		-- l'aureola: otto perle di luce in cerchio
		local beads = {}
		for i = 1, 8 do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = 4 })
		end
		local st = { pos = me.pos + UP * ((me.hover or 0) + h + 0.6), r = 0.8, spin = 0, y = 0 }
		local function draw(dt)
			st.spin = st.spin + (dt or 0.03) * 9
			for i = 1, 8 do
				local a = st.spin + i * math.pi / 4
				if beads[i].Parent then
					beads[i].CFrame = CFrame.new(st.pos + Vector3.new(math.cos(a) * st.r, math.sin(a * 2) * 0.1, math.sin(a) * st.r))
				end
			end
		end
		local function done()
			for i = 1, 8 do
				S.remove(beads[i])
			end
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end
		end
		S.loop(function(dt)
			if not (beads[1].Parent and me.alive and S.alive(rec)) then
				done()
				return false
			end
			draw(dt)
			return true
		end, 4)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(150), 0, math.rad(-20)), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(150), 0, math.rad(20)), 0.3)
		S.say(model, "LUCE!", LIGHT, 0.7)
		local at = S.ground(G.pos(t))
		local R = 4
		-- 1) l'aureola si stacca, si allarga e vola sopra il nemico (avviso)
		S.warn(at, R, 0.85, c)
		local from = st.pos
		S.anim(0.75, function(a)
			local e = S.ease.inOut(a)
			st.pos = from:Lerp(at + UP * 6, e) + UP * math.sin(a * math.pi) * 3
			st.r = 0.8 + (R - 0.8) * e
		end)
		S.seq({
			-- 2) cala attorno al nemico e si stringe
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				local p0 = st.pos
				local tgt = t.alive and S.ground(G.pos(t)) or at
				S.anim(0.25, function(a)
					st.pos = p0:Lerp(tgt + UP * 1.5, a)
				end, function()
					local skip = {}
					local n = 0
					if t.alive and (S.ground(G.pos(t)) - at).Magnitude <= R + 1.5 then
						skip[t] = true
						S.hitOne(me, t, 10 * k, { knock = 0, stun = 1.3, fx = { holy = true }, bag = rec })
						n = 1
					end
					n = n + S.hit(me, at, R, 10 * k, { knock = 0, stun = 1.3, skip = skip, fx = { holy = true }, bag = rec })
					S.show("label", tgt + UP * 5, { tx = n > 0 and "CORONATO!" or "MANCATO", c = c })
					S.fx("nova", { pos = tgt + UP * 1, r = R, c = LIGHT })
					local follow = (n > 0 and t.alive) and t or nil
					S.anim(0.9, function(a)
						st.r = R - (R - 1.4) * S.ease.out(math.min(1, a * 3))
						if follow and follow.alive then
							st.pos = G.pos(follow) + UP * 1.5
						end
					end)
				end)
			end },
			-- 3) torna sulla testa dell'angelo; cadono piume
			{ 2.1, function()
				if not me.alive then
					done()
					return
				end
				local p0 = st.pos
				S.anim(0.6, function(a)
					if me.alive then
						st.pos = p0:Lerp(me.pos + UP * ((me.hover or 0) + h + 0.6), S.ease.inOut(a))
						st.r = 1.4 - 0.6 * a
					end
				end, function()
					S.say(model, "AAAH~", LIGHT, 0.8)
					feathers(rec, 3, 4)
					done()
				end)
			end },
		})
		return true
	end

	return {
		spec = { atk = "fly" },
		onSpawn = function(rec)
			local u = S.owner(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local g = S.ground(me.pos)
					local beam = S.part({ shape = "Cylinder", size = Vector3.new(60, 7, 7), cf = CFrame.new(g + UP * 30) * CFrame.Angles(0, 0, math.pi / 2), color = LIGHT, neon = true, transp = 0.55, life = 2 })
					S.anim(1.8, function(a)
						if beam.Parent then
							beam.Transparency = 0.55 + 0.45 * math.max(0, a - 0.6) / 0.4
						end
					end)
					S.show("spot", g, { c = LIGHT, dur = 1.6 })
					S.hold(me, 1.4)
					local h0 = 8
					me.hover = 32
					S.anim(1.3, function(a)
						if me.alive then
							me.hover = 32 + (h0 - 32) * S.ease.out(a)
						end
					end)
					S.say(me.model, "AAAAAH~", LIGHT, 0.7)
					G.after(0.7, function()
						if me.alive and me.model then
							S.say(me.model, "AAAAAAAH~!", GOLD, 0.8)
						end
					end, "coro")
				end
			end
			if u then
				S.title(u, "CORO CELESTE", GOLD)
			end
			feathers(rec, 5, 3)
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.5,
				next = G.now() + 1.8,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
