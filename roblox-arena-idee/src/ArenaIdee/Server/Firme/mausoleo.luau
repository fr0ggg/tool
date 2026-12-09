-- MAUSOLEO (stella J, evocazione): accanto a te sale un vecchio mausoleo di pietra coperto di muschio; la
-- pesante lastra del tetto scivola di lato, "SCRRRR...", esce una nebbiolina e saltano fuori i tre
-- scheletri come sempre. Ogni tanto uno scheletro apre la sua GABBIA DELLE COSTOLE come l'anta di un vecchio
-- armadio, "CRIIIK...", e ne esce una nuvoletta di TARME impolverate che svolazza dal nemico (il cerchio e'
-- l'avviso): "FRRR FRRR!", e lo confonde. Poi le tarme tornano a casa e lo scheletro richiude: "CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(240, 232, 210)
	local STONE = Color3.fromRGB(130, 130, 125)
	local MOSS = Color3.fromRGB(90, 130, 70)
	local BLACK = Color3.fromRGB(15, 15, 20)
	local MOTH = Color3.fromRGB(185, 170, 145)

	local function moths(me, t, rec)
		local model = me.model
		if me.wardrobe or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.wardrobe = true
		local item = rec.item
		local k = S.mul(item)
		local bone = item.colors[1] or BONE
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 190, 230))
		S.hold(me, 2.4)
		local O = G.pos(me)
		local T = S.ground(G.pos(t))
		local d = G.flatDir(O, T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local h = math.clamp(me.height or 4, 3, 7)
		local chest = O + UP * (h * 0.15) + d * 0.55
		local door = S.part({ size = Vector3.new(1.4, 1.5, 0.15), color = bone, life = 2.4 })
		local slits = {}
		for i = 1, 3 do
			slits[i] = S.part({ size = Vector3.new(1.1, 0.12, 0.05), color = BLACK, life = 2.4 })
		end
		local hole = S.part({ size = Vector3.new(1.3, 1.4, 0.05), color = BLACK, life = 2.4, cf = S.face(chest, d) })
		local st = { open = 0 }
		local hinge = S.face(chest - side * 0.7, d)
		S.loop(function()
			if not door.Parent then
				return false
			end
			local cf = hinge * CFrame.Angles(0, -st.open * 1.9, 0) * CFrame.new(0.7, 0, -0.1)
			door.CFrame = cf
			for i = 1, 3 do
				slits[i].CFrame = cf * CFrame.new(0, (i - 2) * 0.4, -0.1)
			end
			return me.alive
		end, 2.4)
		S.show("label", chest + UP * 3, { tx = "CRIIIK...", c = bone, size = 0.8 })
		S.anim(0.3, function(a)
			st.open = S.ease.out(a)
		end)
		local flock = {}
		local fly = { mode = "out", t0 = G.now() }
		for i = 1, 5 do
			flock[i] = S.part({ size = Vector3.new(0.7, 0.08, 0.45), color = (i % 2 == 0) and MOTH or bone, life = 2.1 })
		end
		S.loop(function(dt, tt)
			if not flock[1].Parent then
				return false
			end
			for i = 1, 5 do
				local p
				local j = Vector3.new(math.sin(tt * 7 + i * 2.1) * 1.6, 2.5 + math.sin(tt * 11 + i) * 0.9, math.cos(tt * 6 + i * 1.3) * 1.6)
				if fly.mode == "out" then
					local a = math.min(1, (G.now() - fly.t0) / 0.5)
					p = chest:Lerp(T + j, a)
				elseif fly.mode == "home" then
					local a = math.min(1, (G.now() - fly.t0) / 0.4)
					p = (T + j):Lerp(chest, a)
				else
					p = T + j
				end
				if flock[i].Parent then
					flock[i].CFrame = CFrame.new(p) * CFrame.Angles(math.sin(tt * 30 + i) * 0.8, tt * 3 + i, 0)
				end
			end
			return me.alive and S.alive(rec)
		end, 2.1)
		S.seq({
			{ 0.3, function()
				fly.mode = "out"
				fly.t0 = G.now()
				S.say(model, "UN PO' DI POLVERE...", bone, 0.6)
				S.warn(T, 3.8, 0.7, c)
			end },
			{ 0.8, function()
				fly.mode = "stay"
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", T + UP * 6, { tx = "FRRR FRRR!", c = c, size = 1 })
				S.show("smoke", T + UP * 2, { c = Color3.fromRGB(200, 195, 180), n = 6, r = 2.5 })
				local _, list = S.hit(me, T, 3.8, 7 * k, { knock = 4, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
			end },
			{ 1.6, function()
				fly.mode = "home"
				fly.t0 = G.now()
			end },
			{ 2.0, function()
				for i = 1, 5 do
					S.remove(flock[i])
				end
				S.anim(0.2, function(a)
					st.open = 1 - a
				end)
				if me.alive and model.Parent then
					S.say(model, "CHIUSO!", bone, 0.5)
				end
			end },
			{ 2.35, function()
				S.remove(hole)
				me.wardrobe = false
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local d = S.dir(u)
			local side = Vector3.new(-d.Z, 0, d.X)
			local C = S.ground(G.pos(u) + side * 6)
			local face = S.face(C, d)
			local stone = item.colors[2] or STONE
			local parts = {
				{ S.part({ size = Vector3.new(5, 4, 4), color = stone, mat = "Slate", life = 3.2 }), CFrame.new(0, 2, 0) },
				{ S.part({ size = Vector3.new(0.9, 3.4, 0.9), color = stone, mat = "Slate", life = 3.2 }), CFrame.new(-2.3, 1.7, -2.4) },
				{ S.part({ size = Vector3.new(0.9, 3.4, 0.9), color = stone, mat = "Slate", life = 3.2 }), CFrame.new(2.3, 1.7, -2.4) },
				{ S.part({ size = Vector3.new(1.6, 2.6, 0.2), color = BLACK, life = 3.2 }), CFrame.new(0, 1.3, -2.02) },
				{ S.part({ size = Vector3.new(5.2, 0.5, 1.2), color = MOSS, mat = "Grass", life = 3.2 }), CFrame.new(0, 4.1, 1.4) },
			}
			local slab = S.part({ size = Vector3.new(6, 0.6, 5.4), color = stone, mat = "Slate", life = 3.2 })
			local st = { y = -6, slide = 0 }
			S.loop(function(dt, t)
				if not slab.Parent then
					return false
				end
				local B = face * CFrame.new(0, st.y, 0)
				for i = 1, #parts do
					parts[i][1].CFrame = B * parts[i][2]
				end
				slab.CFrame = B * CFrame.new(st.slide * 4, 4.3 - st.slide * 0.8, 0) * CFrame.Angles(0, 0, -st.slide * 0.5)
				return t < 3
			end, 3.1)
			S.fx("uproot", { pos = C, r = 4 })
			S.anim(0.5, function(a)
				st.y = -6 * (1 - S.ease.out(a))
			end, function()
				S.say(C + UP * 7, "SCRRRR...", stone, 0.8)
				S.anim(0.6, function(a)
					st.slide = S.ease.out(a)
				end)
				S.show("smoke", C + UP * 4, { c = Color3.fromRGB(200, 220, 210), n = 8, dur = 1.4 })
			end)
			G.after(2.3, function()
				S.anim(0.6, function(a)
					st.y = -6 * a * a
				end)
			end, "mausoleo")
		end,
		onUnit = function(u, rec)
			rec.mauN = (rec.mauN or 0) + 1
			u.special = {
				every = 7,
				range = 22,
				pause = 2.6,
				next = G.now() + 0.8 + (rec.mauN - 1) * 2.5,
				fn = function(me, t)
					return moths(me, t, rec)
				end,
			}
		end,
	}
end
