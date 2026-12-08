-- ELICOTTERO (stella B): sopra l'elicottero girano due pale vere. Alterna due mosse:
--  - VORTICE: si ferma sopra il nemico, le pale accelerano e sollevano un turbine di polvere (cerchio
--    d'avviso), poi la raffica spinge via tutti quelli sotto ("VRRRRRR!").
--  - CALAMITA-FIONDA: cala un cavo con una calamita rossa (cerchio sotto); chi viene agganciato
--    ("CLANK!") gira appeso al cavo mentre l'elicottero fa un giro stretto, poi viene sganciato come
--    una fionda verso un altro nemico e ci si schianta sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIND = Color3.fromRGB(210, 235, 255)
	local MAG = Color3.fromRGB(230, 40, 40)
	local CABLE = Color3.fromRGB(40, 40, 45)

	-- le pale sopra il modello (girano piu' veloci durante le mosse)
	local function rotor(me, rec)
		local h = math.clamp(me.height or 4, 2.5, 12)
		local L = h * 1.6
		local b1 = S.part({ size = Vector3.new(L, 0.15, 0.5), color = CABLE, life = 30 })
		local b2 = S.part({ size = Vector3.new(0.5, 0.15, L), color = CABLE, life = 30 })
		local ang = 0
		me.rotorSpeed = 12
		S.loop(function(dt)
			if not (me.alive and S.alive(rec) and me.model and me.model.Parent) then
				S.remove(b1)
				S.remove(b2)
				return false
			end
			ang = ang + dt * (me.rotorSpeed or 12)
			local top = me.pos + UP * ((me.hover or 0) + h * 1.02)
			local cf = CFrame.new(top) * CFrame.Angles(0, ang, 0)
			b1.CFrame = cf
			b2.CFrame = cf
			return true
		end, 30)
	end

	local function vortex(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WIND)
		S.hold(me, 2.6)
		local h0 = me.hover or 8
		local from = me.pos
		S.say(model, "VROOM...", c, 0.6)
		S.anim(0.5, function(a)
			if me.alive then
				local goal = t.alive and S.ground(G.pos(t)) or from
				me.pos = S.ground(from:Lerp(goal, S.ease.inOut(a)))
				me.hover = h0 + (9 - h0) * a
				me.rotorSpeed = 12 + 30 * a
			end
		end)
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					me.busy = nil
					S.release(me)
					return
				end
				local at = S.ground(me.pos)
				S.warn(at, 7, 0.7, c)
				S.fx("vortex", { pos = at, r = 6, c = c, time = 0.9 })
				S.show("smoke", at, { c = Color3.fromRGB(200, 180, 150), n = 10, r = 6, dur = 0.9, mode = "swirl" })
				S.say(model, "VRRRRRR!", c, 0.9)
				S.seq({ { 0.7, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("pulse", { pos = at, r = 8, c = c })
					S.fx("force", { c = c, mode = "push", pos = at, r = 8, time = 0.4 })
					local _, list = S.hit(me, at, 7, 7 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						local o = list[i].u
						local away = G.flatDir(at, G.pos(o))
						G.knock(o, away * 85 + UP * 25)
					end
				end } })
			end },
			{ 1.8, function()
				me.rotorSpeed = 12
				me.busy = nil
				S.release(me)
			end },
		})
	end

	local function sling(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 4.4)
		local h0 = me.hover or 8
		local cable = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.2, 0.2), color = CABLE, life = 4.6 })
		local magnet = S.prop("magnet", "", { MAG, Color3.fromRGB(220, 220, 230) }, 1.6)
		local st = { len = 0.5, held = nil, tip = nil }
		local function done()
			S.remove(cable)
			if magnet.Parent then
				S.fade(magnet, 0.3)
			end
			me.rotorSpeed = 12
			me.busy = nil
			S.release(me)
		end
		-- il cavo segue l'elicottero; la calamita e' in fondo (o sulla preda)
		S.loop(function(dt)
			if not (cable.Parent and me.alive and S.alive(rec)) then
				done()
				return false
			end
			local top = me.pos + UP * (me.hover or 8)
			local tip = st.tip or (top - UP * st.len)
			if st.held and st.held.alive then
				tip = G.pos(st.held) + UP * 1.5
			end
			local len = math.max(0.3, (tip - top).Magnitude)
			cable.Size = Vector3.new(len, 0.2, 0.2)
			cable.CFrame = CFrame.lookAt((top + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
			if magnet.Parent then
				S.place(magnet, CFrame.new(tip - UP * 0.8))
			end
			return true
		end, 5)
		-- 1) si mette sopra il nemico e cala il cavo (cerchio sotto la calamita)
		local from = me.pos
		S.say(model, "CAVO GIU'!", MAG, 0.7)
		S.anim(0.4, function(a)
			if me.alive then
				local goal = t.alive and S.ground(G.pos(t)) or from
				me.pos = S.ground(from:Lerp(goal, S.ease.inOut(a)))
				me.hover = h0 + (12 - h0) * a
			end
		end)
		local at
		S.seq({
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				at = S.ground(me.pos)
				S.warn(at, 3.5, 0.7, MAG)
				S.anim(0.7, function(a)
					st.len = 0.5 + (12 - 1.5) * a
				end)
			end },
			-- 2) CLANK! agganciato
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				if t.alive and (S.ground(G.pos(t)) - at).Magnitude <= 4 then
					st.held = t
					S.hitOne(me, t, 4 * k, { knock = 0, bag = rec })
					S.status(t, "grab", 1.6, 1, me)
					S.show("label", G.pos(t) + UP * 4, { tx = "CLANK!", c = MAG })
				else
					S.say(model, "MANCATO...", MAG, 0.6)
					S.anim(0.4, function(a)
						st.len = 11.5 * (1 - a) + 0.5
					end)
				end
			end },
			-- 3) giro stretto: la preda gira appesa al cavo
			{ 1.2, function()
				local o = st.held
				if not (o and me.alive) then
					return
				end
				me.rotorSpeed = 45
				local c0 = me.pos
				local a0 = 0
				S.anim(1.2, function(a, dt)
					if not (me.alive and o.alive) then
						return
					end
					local ang = a0 + a * math.pi * 2.5
					me.pos = S.ground(c0 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3)
					me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					me.hover = 12
					local swing = c0 + Vector3.new(math.cos(ang + 0.6), 0, math.sin(ang + 0.6)) * (9 * math.min(1, a * 2))
					G.pull(o, (swing + UP * 4 - G.pos(o)) * math.min(1, dt * 10))
				end)
				S.say(model, "GIRA GIRAAA!", MAG, 0.9)
			end },
			-- 4) sgancio a fionda verso un altro nemico (cerchio dove cadra')
			{ 2.4, function()
				local o = st.held
				st.held = nil
				if not (o and o.alive and me.alive and S.alive(rec)) then
					if magnet.Parent then
						st.len = 2
					end
					return
				end
				local target = nil
				for _, e in ipairs(G.targets(me.team, G.pos(o), 30)) do
					if e.u ~= o then
						target = e.u
						break
					end
				end
				local land = target and S.ground(G.pos(target)) or S.ground(G.pos(o) + (me.facing or Vector3.new(0, 0, -1)) * 14)
				S.warn(land, 4, 0.6, MAG)
				local d = land - G.pos(o)
				G.knock(o, Vector3.new(d.X, 0, d.Z) * 3 + UP * 35)
				st.len = 2
				S.say(model, "FIONDA!", MAG, 0.7)
				S.seq({ { 0.6, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("boom", { pos = land, r = 4, c = WIND })
					S.fx("thud", { pos = land, r = 4 })
					local skip = { [o] = true }
					if o.alive then
						S.hitOne(me, o, 8 * k, { knock = 20, bag = rec })
					end
					S.hit(me, land, 4, 8 * k, { knock = 50, skip = skip, bag = rec })
				end } })
			end },
			{ 3.3, done },
		})
	end

	return {
		spec = { atk = "fly" },
		onUnit = function(u, rec)
			rotor(u, rec)
			u.special = {
				every = 6,
				range = 32,
				pause = 3,
				next = G.now() + 1,
				fn = function(me, t)
					if me.busy or not (me.model and me.model.Parent and t and t.alive) then
						return false
					end
					me.busy = true
					me.dash = nil
					me.em = (me.em or 0) + 1
					if me.em % 2 == 1 then
						vortex(me, t, rec)
					else
						sling(me, t, rec)
					end
					return true
				end,
			}
		end,
	}
end
