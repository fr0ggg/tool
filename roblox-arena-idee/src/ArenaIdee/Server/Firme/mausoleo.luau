-- MAUSOLEO (stella J, evocazione): accanto a te sale un vecchio mausoleo di pietra coperto di muschio; la
-- pesante lastra del tetto scivola di lato, "SCRRRR...", esce una nebbiolina e saltano fuori i tre
-- scheletri come sempre. Ogni tanto uno scheletro si stacca la TESTA e la tira a bowling: per terra si
-- accende la corsia, "OCCHIO ALLA TESTA!", e il teschio rotola travolgendo chi trova ("BIRILLI!").
-- Poi lo scheletro senza testa brancola, "DOV'E' LA MIA TESTA?", e il teschio torna rotolando da lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(240, 232, 210)
	local STONE = Color3.fromRGB(130, 130, 125)
	local MOSS = Color3.fromRGB(90, 130, 70)
	local BLACK = Color3.fromRGB(15, 15, 20)

	-- le parti della testa (saldate al giunto Head o Jaw) da nascondere
	local function headParts(model)
		local joints, out, at = {}, {}, nil
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Motor6D") and (d.Name == "Head" or d.Name == "Jaw") and d.Part1 then
				joints[d.Part1] = true
				if d.Name == "Head" then
					at = d.Part1.Position
				end
			end
		end
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("Weld") and d.Part0 and joints[d.Part0] and d.Part1 and d.Part1.Transparency < 1 then
				out[#out + 1] = { d.Part1, d.Part1.Transparency }
			end
		end
		return out, at
	end
	local function setHead(list, on)
		for i = 1, #list do
			if list[i][1].Parent then
				list[i][1].Transparency = on and list[i][2] or 1
			end
		end
	end

	local function bowl(me, t, rec)
		local model = me.model
		if me.bowling or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		me.bowling = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(160, 255, 190))
		S.hold(me, 2.6)
		local O = S.ground(G.pos(me))
		local d = G.flatDir(O, G.pos(t))
		me.facing = d
		local L = 18
		local hp, at = headParts(model)
		setHead(hp, false)
		local skull = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = item.colors[1] or BONE, life = 2.6, cf = CFrame.new(at or (O + UP * 4)) })
		local eye = S.part({ size = Vector3.new(0.7, 0.25, 0.1), color = BLACK, life = 2.6 })
		local function put(p, roll)
			if skull.Parent then
				skull.CFrame = S.face(p, d) * CFrame.Angles(-roll, 0, 0)
				eye.CFrame = skull.CFrame * CFrame.new(0, 0.15, -0.62)
			end
		end
		local A = O + d * 1.5 + UP * 0.65
		S.anim(0.3, function(a)
			put((at or (O + UP * 4)):Lerp(A, a), 0)
		end)
		local lane = S.part({ size = Vector3.new(3, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.75,
			cf = S.face(O + d * (L / 2 + 1.5) + UP * 0.08, d), shadow = false })
		S.fade(lane, 0.7)
		S.say(model, "OCCHIO ALLA TESTA!", c, 0.7)
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local seen, last, got = {}, A, 0
				S.anim(0.6, function(a)
					local p = A + d * (L * a)
					put(p, a * 14)
					got = got + #S.sweep(me, last, p, 1.8, 8 * k, { knock = 20, up = 6, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					if got > 0 then
						S.show("label", A + d * L + UP * 4, { tx = "BIRILLI!", c = c, size = 1.2 })
					end
				end)
			end },
			{ 1.35, function()
				if not me.alive then
					return
				end
				S.say(model, "DOV'E' LA MIA TESTA?", BONE, 0.8)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, math.rad(20)), 0.2)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, math.rad(-20)), 0.2)
			end },
			{ 1.7, function()
				S.anim(0.6, function(a)
					put(A + d * (L * (1 - a)), (1 - a) * 14)
				end)
			end },
			{ 2.35, function()
				S.remove(skull)
				S.remove(eye)
				setHead(hp, true)
				if me.alive and model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.2)
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					S.say(model, "ECCOLA!", BONE, 0.6)
				end
				me.bowling = false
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
					return bowl(me, t, rec)
				end,
			}
		end,
	}
end
