-- COMPSOGNATO (stella I, summon): i sei dinosaurini mordicchiano le caviglie come sempre. Ogni tanto uno
-- fischia "PIII!" e attorno al nemico spuntano tre ciuffi di FELCI preistoriche: i compagni ci si tuffano
-- dentro e spariscono. Poi una felce alla volta fruscia, "FRUSC...", e da li' salta fuori un dinosaurino
-- che gli passa sopra di corsa col morso: "BU!". Alla fine frusciano tutte insieme: "SORPRESA!", e
-- saltano fuori tutti, dritti su di lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FERN = Color3.fromRGB(60, 140, 60)
	local FERN2 = Color3.fromRGB(110, 180, 70)

	local function ambush(me, t, rec)
		local model = me.model
		if rec.felci or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(240, 220, 60))
		local team = { me }
		for _, o in ipairs(rec.units) do
			if o ~= me and o.alive and o.model and o.model.Parent and #team < 3 then
				team[#team + 1] = o
			end
		end
		rec.felci = true
		local n = #team
		local P = S.ground(G.pos(t))
		local a0 = math.random() * math.pi * 2
		local spots, ferns = {}, {}
		for i = 1, 3 do
			local a = a0 + (i - 1) * math.pi * 2 / 3
			spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
			ferns[i] = {
				S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = FERN, mat = "Grass", life = 3.6 }),
				S.part({ size = Vector3.new(0.2, 0.2, 0.2), color = FERN2, mat = "Grass", life = 3.6 }),
			}
		end
		local st = { g = 0, rustle = {} }
		S.loop(function(dt, tt)
			if not ferns[1][1].Parent then
				return false
			end
			for i = 1, 3 do
				local r = st.rustle[i] and math.sin(tt * 40) * 0.25 or 0
				local q = spots[i]
				ferns[i][1].Size = Vector3.new(3.4, 2.4, 3.4) * math.max(0.1, st.g)
				ferns[i][1].CFrame = CFrame.new(q + UP * 1.1 * st.g) * CFrame.Angles(r, 0, r)
				ferns[i][2].Size = Vector3.new(0.4, 3.6, 1.6) * math.max(0.1, st.g)
				ferns[i][2].CFrame = CFrame.new(q + UP * 1.6 * st.g) * CFrame.Angles(0.3 + r, i, -r)
			end
			return S.alive(rec)
		end, 3.6)
		S.say(model, "PIII!", c, 0.5)
		S.anim(0.3, function(a)
			st.g = S.ease.back(a)
		end)
		-- tutti si tuffano nelle felci
		for i = 1, n do
			local d = team[i]
			S.hold(d, 3.6)
			local from = S.ground(G.pos(d))
			S.anim(0.4, function(a)
				if d.alive then
					d.pos = S.ground(from:Lerp(spots[i], a))
					d.hover = 3 * math.sin(a * math.pi) - 2.5 * a * a
				end
			end)
		end
		local function leap(d, from, to, dur, done)
			S.anim(dur, function(a)
				if d.alive then
					d.pos = S.ground(from:Lerp(to, a))
					d.hover = 3.5 * math.sin(a * math.pi)
					d.facing = G.flatDir(from, to)
				end
			end, done)
		end
		-- una felce alla volta
		for i = 1, n do
			local T = 0.75 + (i - 1) * 0.6
			G.after(T, function()
				if not S.alive(rec) then
					return
				end
				st.rustle[i] = true
				S.show("label", spots[i] + UP * 4, { tx = "FRUSC...", c = FERN2, size = 0.6 })
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 3, 0.55, c)
			end, "compsognato fruscio")
			G.after(T + 0.55, function()
				st.rustle[i] = nil
				local d = team[i]
				if not (d.alive and S.alive(rec)) then
					return
				end
				local to = S.ground(P + (P - spots[i]))
				leap(d, spots[i], to, 0.35)
				G.after(0.17, function()
					if d.alive and S.alive(rec) then
						S.show("label", P + UP * 4, { tx = "BU!", c = c, size = 0.9 })
						S.hit(d, P, 3, 3 * k, { knock = 10, stun = 0.25, fx = item.fx, bag = rec })
					end
				end, "compsognato morso")
				spots[i] = to
			end, "compsognato salto")
		end
		-- gran finale: tutti insieme
		local TF = 0.75 + n * 0.6
		G.after(TF, function()
			if not S.alive(rec) then
				return
			end
			if t.alive then
				P = S.ground(G.pos(t))
			end
			S.say(P + UP * 6, "SORPRESA!", c, 0.7)
			S.warn(P, 3.5, 0.6, c)
		end, "compsognato sorpresa")
		G.after(TF + 0.6, function()
			for i = 1, n do
				local d = team[i]
				if d.alive and S.alive(rec) then
					leap(d, S.ground(G.pos(d)), P, 0.25)
				end
			end
			G.after(0.25, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "GNAM GNAM!", c = c, size = 1.2 })
				S.show("smoke", P, { c = FERN2, n = 3 })
				S.hit(me.alive and me or team[n], P, 3.5, 5 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
				for i = 1, n do
					S.release(team[i])
					team[i].hover = 0
				end
				S.anim(0.3, function(a)
					st.g = 1 - a
				end)
			end, "compsognato finale")
		end, "compsognato tutti")
		G.after(TF + 1.6, function()
			rec.felci = nil
		end, "compsognato fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.compyN = (rec.compyN or 0) + 1
			u.special = {
				every = 9,
				range = 24,
				pause = 3.6,
				next = G.now() + 0.3 + (rec.compyN - 1) * 0.1,
				fn = function(me, t)
					return ambush(me, t, rec)
				end,
			}
		end,
	}
end
