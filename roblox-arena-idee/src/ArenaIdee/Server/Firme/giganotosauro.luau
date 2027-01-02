-- GIGANOTOSAURO (stella I, trasformazione): diventi il dinosauro gigante come sempre. In piu' vuoi il
-- RECORD: un metro da sarto giallo si srotola per terra fino al nemico ("12... 13... 14 METRI!") e in
-- fondo spuntano due fauci enormi coi denti a lama di sega che si spalancano (cerchio d'avviso). "CRAC!":
-- si chiudono sul nemico, poi il metro si riavvolge "ZZZIP!" e le fauci tornano da te trascinandolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAPE = Color3.fromRGB(255, 215, 50)
	local TOOTH = Color3.fromRGB(245, 240, 225)

	local function record(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(150, 40, 40))
		local skin = item.colors[1] or Color3.fromRGB(120, 120, 110)
		local e = S.enemy(u, 50)
		local O = S.ground(G.pos(u))
		local d = e and G.flatDir(O, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local P = S.ground(e and G.pos(e) or (O + d * 16))
		local L = math.clamp((P - O).Magnitude + 3, 8, 34)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
		-- il metro che si srotola
		local case = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = TAPE, cf = S.face(O + d * 1.5 + UP * 0.8, d), life = 3.4 })
		local tape = S.part({ size = Vector3.new(1.2, 0.08, 0.2), color = TAPE, life = 3.4 })
		local st = { len = 0.2, jaw = 0, at = P }
		local function putTape()
			if tape.Parent then
				tape.Size = Vector3.new(1.2, 0.08, math.max(0.2, st.len))
				tape.CFrame = S.face(O + d * (2 + st.len / 2) + UP * 0.06, d)
			end
		end
		S.say(u.model, "VOGLIO IL RECORD!", c, 0.7)
		S.anim(0.6, function(a)
			st.len = (L - 2) * S.ease.out(a)
			putTape()
		end)
		local marks = { "12...", "13...", "14 METRI!" }
		for i = 1, 3 do
			G.after(0.2 * i, function()
				if u.alive then
					S.show("label", O + d * (L * (0.3 + i * 0.22)) + UP * 3, { tx = marks[i], c = TAPE, size = 0.6 + i * 0.15 })
				end
			end, "giganotosauro metro")
		end
		-- le fauci: due mascelle con tre denti ciascuna
		local upper = S.part({ size = Vector3.new(4, 0.9, 5), color = skin, life = 3.4 })
		local lower = S.part({ size = Vector3.new(4, 0.9, 5), color = skin, life = 3.4 })
		local teeth = {}
		for i = 1, 6 do
			teeth[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 0.8), color = TOOTH, life = 3.4 })
		end
		local function putJaws()
			local base = S.face(st.at + UP * 2.5, -d)
			local open = math.rad(55) * st.jaw
			local cu = base * CFrame.Angles(open, 0, 0) * CFrame.new(0, 0.5, -2.5)
			local cl = base * CFrame.Angles(-open, 0, 0) * CFrame.new(0, -0.5, -2.5)
			if upper.Parent then
				upper.CFrame = cu
				lower.CFrame = cl
			end
			for i = 1, 3 do
				local x = (i - 2) * 1.3
				if teeth[i].Parent then
					teeth[i].CFrame = cu * CFrame.new(x, -0.9, -1.8) * CFrame.Angles(math.pi, 0, 0)
					teeth[i + 3].CFrame = cl * CFrame.new(x, 0.9, -1.8)
				end
			end
		end
		putJaws()
		S.warn(P, R, 0.95, c)
		S.anim(0.8, function(a)
			st.jaw = S.ease.back(a)
			putJaws()
		end)
		S.seq({
			-- CRAC!
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.anim(0.08, function(a)
					st.jaw = 1 - a
					putJaws()
				end, function()
					S.show("label", P + UP * 6, { tx = "CRAC!", c = c, size = 1.3 })
					S.show("label", P + UP * 3.5, { tx = "DENTI A SEGA!", c = TOOTH, size = 0.8 })
					S.shake(P, 0.8)
					S.fx("bite", { model = upper, pos = P + UP * 2 })
					S.hit(u, P, R, 10 * k, { knock = 6, up = 4, fx = item.fx, bag = bag })
				end)
			end },
			-- ZZZIP: il metro si riavvolge e le fauci tornano trascinando chi c'e'
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.say(case, "ZZZIP!", TAPE, 0.6)
				local seen = {}
				local L0 = st.len
				local A0 = st.at
				local goal = O + d * 4
				S.anim(0.4, function(a)
					local prev = st.at
					st.at = A0:Lerp(goal, a * a)
					st.len = math.max(0.2, L0 * (1 - a))
					putTape()
					putJaws()
					if u.alive then
						S.sweep(u, prev + d * 2 + UP * 2, st.at + UP * 2, 2.5, 4 * k, { knock = 22, fx = item.fx, bag = bag }, seen)
					end
				end, function()
					S.fade(case, 0.4)
					S.fade(tape, 0.3)
					S.fade(upper, 0.5)
					S.fade(lower, 0.5)
					for i = 1, 6 do
						S.fade(teeth[i], 0.5)
					end
					if u.alive then
						S.say(u.model, "RECORD BATTUTO!", c, 0.8)
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				record(ps, item)
			end, "giganotosauro")
		end,
	}
end
