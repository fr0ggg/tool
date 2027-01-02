-- PUGNO A MOLLA (stella C, trappola): una scatola di cartone innocente si posa a terra con un fiocco e
-- un "?" che ondeggia. Quando un nemico si avvicina la scatola si gira verso di lui e trema ("tic tic..."),
-- a terra compare il cerchio d'avviso. Poi il coperchio si spalanca di scatto e un guantone su una molla a
-- spirale schizza fuori: "BOING!", il nemico vola lontano. La molla oscilla, rientra, il coperchio si
-- richiude... e la scatola si ricarica. Ogni volta la molla e' piu' lunga; al terzo pugno la scatola si sfascia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(205, 160, 105)
	local SPRING = Color3.fromRGB(190, 195, 205)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or Color3.fromRGB(230, 40, 40)
		local fxc = G.fxColor(item.fx, c)
		local base = S.ground(spot)
		local H = 2.4
		local box = S.prop("box", "cardboard", { CARD, CARD }, H)
		local face = dir
		S.place(box, S.face(base, face))
		local lid = S.lid(box, { size = Vector3.new(2.5, 0.2, 2.5), pos = Vector3.new(0, H, 0), color = CARD, hinge = Vector3.new(0, 0, 1.25) })
		local glove = S.model(item, { height = 1.8 * math.clamp(item.size or 1, 0.7, 1.6) })
		S.place(glove, CFrame.new(base + UP * 0.5))
		local coils = {}
		for i = 1, 6 do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = SPRING, mat = "Metal", transp = 1 })
		end
		S.say(box, "?", Color3.new(1, 1, 1), 14)
		local punches, busy, nextReady = 0, false, G.now() + 0.8

		local function cleanup()
			for i = 1, #coils do
				S.remove(coils[i])
			end
			S.remove(glove)
			if lid.part then
				S.remove(lid.part)
			end
			if box.Parent then
				S.fx("poof", { pos = base + UP, r = 3, c = CARD })
				S.remove(box)
			end
		end
		rec.cleanupBox = cleanup

		-- molla e guantone fra la bocca della scatola e il punto p
		local function stretch(p)
			if not glove.Parent then
				return
			end
			local mouth = base + UP * H
			for i = 1, #coils do
				local f = i / (#coils + 1)
				local q = mouth:Lerp(p, f)
				coils[i].CFrame = CFrame.lookAt(q, p) * CFrame.Angles(0, math.pi / 2, 0)
				coils[i].Transparency = 0
			end
			S.place(glove, CFrame.lookAt(p, p + (p - mouth)) * CFrame.Angles(-math.pi / 2, 0, 0))
		end
		local function hide()
			if not glove.Parent then
				return
			end
			for i = 1, #coils do
				coils[i].Transparency = 1
			end
			S.place(glove, CFrame.new(base + UP * 0.5))
		end

		local function punch(t)
			busy = true
			punches = punches + 1
			local reach = 8 + punches * 2
			local tp = G.pos(t)
			face = G.flatDir(base, tp)
			S.place(box, S.face(base, face))
			local goal = base + UP * 1.5 + face * math.min(reach, (tp - base).Magnitude + 1)
			-- avviso: trema e ticchetta
			S.say(box, punches == 1 and "tic tic..." or "ANCORA?", c, 0.6)
			S.warn(S.ground(goal), 3, 0.6, fxc)
			S.anim(0.6, function(a)
				if box.Parent then
					S.place(box, S.face(base, face) * CFrame.Angles(0, math.sin(a * 70) * 0.1, math.sin(a * 55) * 0.06))
				end
			end, function()
				if not (S.alive(rec) and u.alive and box.Parent) then
					return
				end
				lid:open(0.1, 130)
				local mouth = base + UP * H
				local seen = {}
				local prev = mouth
				-- fuori di scatto
				S.anim(0.12, function(a)
					local p = mouth:Lerp(goal, a)
					stretch(p)
					local got = S.sweep(u, prev, p, 1.6, 9 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
					prev = p
					for i = 1, #got do
						G.knock(got[i], face * 95 + UP * 45)
						S.show("label", got[i], { tx = "BOING!", c = c })
						S.status(got[i], "stun", 0.5, 1, u)
					end
				end, function()
					S.shake(goal, 0.6)
					-- la molla oscilla e rientra
					S.anim(0.7, function(a)
						local wob = math.sin(a * 25) * 0.25 * (1 - a)
						stretch(mouth:Lerp(goal, (1 - a * a) + wob))
					end, function()
						hide()
						lid:close(0.15)
						busy = false
						nextReady = G.now() + 1.2
						if punches >= 3 and S.alive(rec) then
							S.show("confetti", base + UP * 2, { c = CARD, c2 = c, n = 20 })
							S.say(base + UP * 3, "SBONK... FINE!", c, 1)
							cleanup()
							rec.expires = G.now() + 0.3
						end
					end)
				end)
			end)
		end

		S.loop(function()
			if not S.alive(rec) or not box.Parent then
				cleanup()
				return false
			end
			if busy or G.now() < nextReady or not u.alive then
				return true
			end
			local list = G.targets(u.team, base, 10 + punches * 2)
			if list[1] then
				punch(list[1].u)
			end
			return true
		end, 15)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 14
			rec.expires = G.now() + 14
			dir = dir or S.dir(S.owner(rec))
			dir = Vector3.new(dir.X, 0, dir.Z)
			if dir.Magnitude < 0.01 then
				dir = Vector3.new(0, 0, -1)
			end
			run(rec, spot, dir.Unit)
		end,
		onEnd = function(rec)
			if rec.cleanupBox then
				rec.cleanupBox()
			end
		end,
	}
end
