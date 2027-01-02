-- BASILISCO (stella F, creatura): il re dei serpenti morde come sempre, ma ogni tanto alza la sua corona
-- dorata e attorno al nemico spuntano da terra quattro specchi (cerchio giallo: l'avviso). Il suo sguardo
-- parte come un raggio e RIMBALZA da uno specchio all'altro, attraversando il cerchio due volte, poi
-- l'ultimo specchio lo rimanda dritto sul nemico, che resta impietrito di paura. Gli specchi vanno in pezzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 50)
	local GLASS = Color3.fromRGB(190, 230, 255)

	local function gaze(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local hgt = S.height(model)
		S.hold(me, 2.4)
		S.say(model, "GUARDAMI!", c, 1)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
		-- la corona: tre punte d'oro sopra la testa
		local crown = {}
		for i = 1, 3 do
			crown[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1, 0.6), color = GOLD, neon = true, life = 2.6 })
		end
		S.loop(function(dt, tt)
			if not (me.alive and model.Parent) or tt > 2.4 then
				for i = 1, 3 do
					S.remove(crown[i])
				end
				return false
			end
			local top = CFrame.new(G.pos(me) + UP * (hgt * 0.7 + 0.8)) * CFrame.Angles(0, tt * 3, 0)
			for i = 1, 3 do
				crown[i].CFrame = top * CFrame.Angles(0, i * 2.09, 0) * CFrame.new(0, 0, -0.5)
			end
			return true
		end, 2.6)
		-- quattro specchi attorno al nemico
		local lock = S.ground(G.pos(t))
		local R = 7
		local angles = { 0, math.pi, math.pi / 2, math.pi * 1.5 }
		local mirrors, mpos = {}, {}
		for i = 1, 4 do
			local a = angles[i] + 0.4
			mpos[i] = lock + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			local m = S.part({ size = Vector3.new(2.4, 3.4, 0.25), color = GLASS, mat = "Glass", transp = 0.2, life = 2.6 })
			m.Reflectance = 0.6
			mirrors[i] = m
		end
		S.warn(lock, R, 0.8, c)
		S.anim(0.5, function(a)
			for i = 1, 4 do
				if mirrors[i].Parent then
					mirrors[i].CFrame = CFrame.lookAt(mpos[i] + UP * (1.7 * a - 0.2), lock + UP * 1.5)
				end
			end
		end)
		-- il raggio: occhi -> specchio 1 -> 2 -> 3 -> 4 -> nemico
		local pts = { G.pos(me) + UP * (hgt * 0.6) }
		for i = 1, 4 do
			pts[#pts + 1] = mpos[i] + UP * 1.6
		end
		pts[#pts + 1] = lock + UP * 1.5
		for s = 1, #pts - 1 do
			S.seq({ { 0.8 + (s - 1) * 0.12, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local a, b = pts[s], pts[s + 1]
				S.fx("line", { c = c, from = a, to = b, w = 0.5 })
				if s <= 4 then
					S.show("sparkle", b, { c = GLASS, n = 6 })
				end
				if s == 2 or s == 4 then
					S.sweep(me, a, b, 2.2, 5 * k, { knock = 6, fx = item.fx, bag = rec }, {})
				elseif s == #pts - 1 then
					local _, list = S.hit(me, lock, 3.5, 6 * k, { knock = 10, stun = 1.1, fx = item.fx, bag = rec })
					S.show("label", lock + UP * 4.5, { tx = "RIMBALZO!", c = c })
					for i = 1, #list do
						S.show("tint", list[i].u, { c = Color3.fromRGB(150, 150, 150), dur = 1.1 })
					end
				end
			end } })
		end
		S.seq({ { 1.6, function()
			S.pose(model, "Jaw", CFrame.new(), 0.3)
			for i = 1, 4 do
				if mirrors[i].Parent then
					S.show("props", mirrors[i].Position, { c = GLASS, n = 5, mode = "wedge" })
					S.remove(mirrors[i])
				end
			end
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return gaze(me, t, rec)
				end,
			}
		end,
	}
end
