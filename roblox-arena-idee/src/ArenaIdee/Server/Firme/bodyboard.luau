-- BODYBOARD (stella I, mount): la tavoletta scivola di pancia come sempre, ma ogni tanto le spuntano dietro
-- due PINNE da nuoto: "FLAP! FLAP! FLAP!", tre colpi di pinna che la caricano mentre sotto il nemico si
-- accende il cerchio. Poi parte a razzo di pancia lasciando una striscia bagnata, gli arriva sotto e fa
-- la TROTTOLA: due giri su se stessa con le pinne aperte come pale, "360!", e chi c'e' attorno vola via
-- e scivola. Finale: una pinnata a terra, "SPLASH!", che spruzza in alto chi e' rimasto li'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 120, 230)
	local BLACK = Color3.fromRGB(25, 25, 35)
	local FOAM = Color3.fromRGB(220, 245, 255)

	local function trottola(me, t, rec)
		local model = me.model
		if me.pinne or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLUE)
		me.pinne = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local fins = {}
		for i = 1, 2 do
			fins[i] = S.part({ size = Vector3.new(0.9, 0.2, 2.2), color = item.colors[2] or BLACK, life = 3 })
		end
		-- st.spin = angolo della trottola, st.open = 0 pinne dietro / 1 pinne aperte ai lati
		local st = { spin = 0, open = 0, flap = 0 }
		S.loop(function(dt, tt)
			if not (fins[1].Parent and me.alive and model.Parent) then
				return false
			end
			st.flap = st.flap + dt
			local C = S.cf(model).Position
			local base = S.face(C, d) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local back = CFrame.new(0.6 * s, 0, 2.6) * CFrame.Angles(math.sin(st.flap * 18 + i) * 0.6, 0, 0)
				local wide = CFrame.new(3 * s, 0.2, 0) * CFrame.Angles(0, math.pi / 2, 0)
				fins[i].CFrame = base * back:Lerp(wide, st.open)
			end
			return tt < 2.9
		end, 3)
		S.say(model, "PINNE!", c, 0.6)
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.28, function()
				if me.alive and model.Parent then
					S.show("label", G.pos(me) + UP * 3 - d * 2, { tx = "FLAP!", c = FOAM, size = 0.5 + i * 0.15 })
					S.fx("drop", { c = c, pos = S.ground(G.pos(me)) - d * 2.5 })
				end
			end, "bodyboard pinna")
		end
		S.warn(P, 6, 1.25, c)
		S.seq({
			-- di pancia a razzo verso il nemico, con la scia bagnata
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local to = P - d * 0.5
				local len = (Vector3.new(to.X - from.X, 0, to.Z - from.Z)).Magnitude
				if len > 1 then
					S.part({ size = Vector3.new(1.6, 0.08, len), cf = S.face(S.ground((from + to) / 2) + UP * 0.05, d), color = c, transp = 0.45, life = 2.2 })
				end
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, S.ease.out(a)))
					end
				end)
			end },
			-- la trottola
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TROTTOLA 360!", c = c, size = 1.1 })
				S.show("ring", P + UP * 0.3, { c = FOAM, r = 6, dur = 0.5 })
				S.hit(me, P, 6, 9 * k, { knock = 30, fx = item.fx, bag = rec })
				local list = S.targets(me.team, P, 6)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1, 1, me)
				end
				S.warn(P, 5, 0.75, c)
				S.anim(0.8, function(a)
					st.open = math.min(1, a * 4)
					st.spin = a * math.pi * 4
					if me.alive then
						me.facing = (CFrame.Angles(0, st.spin, 0)):VectorToWorldSpace(d)
					end
				end)
			end },
			-- pinnata finale
			{ 2.1, function()
				st.open = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = FOAM, size = 1.2 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.hit(me, P, 5, 4 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
			end },
			{ 2.7, function()
				for i = 1, 2 do
					if fins[i].Parent then
						S.fade(fins[i], 0.3)
					end
				end
				me.pinne = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 24,
				pause = 2.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return trottola(me, t, rec)
				end,
			}
		end,
	}
end
