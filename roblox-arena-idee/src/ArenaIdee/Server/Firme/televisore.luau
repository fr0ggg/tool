-- TELEVISORE (stella B): un televisore con le antenne compare davanti a te e lo schermo si accende
-- con una spirale ipnotica che gira: chi e' nel cerchio resta imbambolato a guardare. Poi fa
-- "ZZZT!", lo schermo diventa neve e una scarica di neve elettrica colpisce i nemici. Alla fine si
-- spegne come le vecchie TV: lo schermo si stringe in una riga e poi in un puntino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HYPNO = Color3.fromRGB(170, 80, 255)
	local HYPNO2 = Color3.fromRGB(60, 255, 180)
	local ZAP = Color3.fromRGB(150, 220, 255)
	local BLACK = Color3.fromRGB(15, 15, 20)
	local WHITE = Color3.fromRGB(245, 245, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 3.5 * sz
		local W = H * 1.2
		local R = math.clamp(13 * math.sqrt(sz), 10, 20)
		local c = G.fxColor(item.fx, ZAP)
		local P = S.ground(G.pos(u) + dir * 6)
		local face = dir
		local tv = S.model(item, { height = H })
		rec.model = tv
		S.place(tv, S.face(P, face))
		S.grow(tv, 0.2, 1, 0.4)
		S.fx("spawn", { pos = P, r = 3, c = HYPNO })
		rec.bits = {}
		local screen = S.part({ size = Vector3.new(W * 0.7, H * 0.55, 0.1), color = BLACK, neon = true, life = 7 })
		local bars = {}
		for i = 1, 3 do
			bars[i] = S.part({ size = Vector3.new(W * 0.62, 0.22 * sz, 0.05), color = (i % 2 == 1) and WHITE or BLACK, neon = i % 2 == 1, life = 7 })
		end
		local antL = S.part({ size = Vector3.new(0.12, H * 0.6, 0.12), color = Color3.fromRGB(180, 180, 190), life = 7 })
		local antR = S.part({ size = Vector3.new(0.12, H * 0.6, 0.12), color = Color3.fromRGB(180, 180, 190), life = 7 })
		local all = { screen, bars[1], bars[2], bars[3], antL, antR }
		for _, p in ipairs(all) do
			rec.bits[#rec.bits + 1] = p
		end
		-- mode: "off" | "hypno" | "snow" | "dying"
		local st = { mode = "off", squash = 1, droop = 0 }
		S.loop(function(dt, t)
			if not (S.alive(rec) and tv.Parent) then
				for _, p in ipairs(all) do
					S.remove(p)
				end
				return false
			end
			local cf = S.cf(tv)
			local scr = cf * CFrame.new(0, H * 0.5, -H * 0.36)
			screen.CFrame = scr
			screen.Size = Vector3.new(W * 0.7 * (st.mode == "dying" and math.max(0.05, st.squash * 2 - 1) or 1), H * 0.55 * math.max(0.03, math.min(1, st.squash * 2)), 0.1)
			if st.mode == "hypno" then
				screen.Color = HYPNO:Lerp(HYPNO2, (math.sin(t * 5) + 1) / 2)
			elseif st.mode == "snow" then
				local g = math.random()
				screen.Color = Color3.new(g, g, g * 1.1 > 1 and 1 or g * 1.1)
			elseif st.mode == "dying" then
				screen.Color = WHITE
			end
			for i = 1, 3 do
				if st.mode == "hypno" then
					bars[i].Transparency = 0
					bars[i].CFrame = scr * CFrame.new(0, 0, -0.08) * CFrame.Angles(0, 0, t * (3 + i * 1.5) * ((i % 2 == 0) and -1 or 1) + i)
				else
					bars[i].Transparency = 1
					bars[i].CFrame = scr
				end
			end
			local wig = math.sin(t * 7) * 0.15
			local top = cf * CFrame.new(0, H * 1.0, 0)
			antL.CFrame = top * CFrame.Angles(0, 0, 0.5 + wig + st.droop) * CFrame.new(0, H * 0.3, 0)
			antR.CFrame = top * CFrame.Angles(0, 0, -0.5 - wig - st.droop) * CFrame.new(0, H * 0.3, 0)
			return true
		end, 7)

		S.seq({
			-- 1) si accende: spirale ipnotica, avviso del cerchio
			{ 0.5, function()
				if not (S.alive(rec) and tv.Parent) then
					return
				end
				st.mode = "hypno"
				S.say(tv, "GUARDAMI... GUARDAMI...", HYPNO, 1.3)
				S.warn(P, R, 0.8, HYPNO)
				S.show("ring", P, { c = HYPNO, r = R, dur = 0.8 })
			end },
			{ 1.3, function()
				if not (S.alive(rec) and tv.Parent) then
					return
				end
				local _, list = S.hit(u, P + UP, R, 3 * k, { fx = item.fx, knock = 0, stun = 1.6, bag = rec })
				for i = 1, #list do
					local t = list[i].u
					S.show("glyphs", t, { tx = "@", c = HYPNO, mode = "spin", dur = 1.6 })
					if t.model and i <= 3 then
						S.say(t.model, "...OOOH...", HYPNO2, 1.2)
					end
				end
				S.show("spot", tv, { c = HYPNO, dur = 1 })
			end },
			-- 2) ZZZT! neve sullo schermo, avviso su ogni nemico
			{ 2.3, function()
				if not (S.alive(rec) and tv.Parent) then
					return
				end
				st.mode = "snow"
				S.say(tv, "ZZZT!", ZAP, 0.8)
				S.show("glitch", tv, { c = ZAP, dur = 1.2 })
				local list = G.targets(u.team, P, R + 6)
				rec.zapAt = {}
				for i = 1, math.min(3, #list) do
					local g = S.ground(G.pos(list[i].u))
					rec.zapAt[i] = g
					S.warn(g, 3, 0.6, c)
				end
			end },
			{ 2.9, function()
				if not (S.alive(rec) and tv.Parent and rec.zapAt) then
					return
				end
				local from = S.cf(tv).Position + UP * H * 0.5 + face * 0.5
				for i = 1, #rec.zapAt do
					local g = rec.zapAt[i]
					S.fx("bolt", { from = from, to = g + UP, c = c })
					S.hit(u, g + UP, 3, 8 * k, { fx = item.fx, knock = 15, bag = rec })
					S.show("glyphs", g + UP * 2, { tx = "*", c = WHITE, mode = "burst", dur = 0.8 })
				end
				-- anello di neve elettrica intorno al televisore
				S.warn(P, 7, 0.6, c)
			end },
			{ 3.5, function()
				if not (S.alive(rec) and tv.Parent) then
					return
				end
				S.fx("nova", { pos = P, r = 7, c = c })
				S.show("label", P + UP * (H + 2), { tx = "NEVE ELETTRICA!", c = ZAP })
				S.hit(u, P + UP, 7, 5 * k, { fx = item.fx, knock = 25, bag = rec })
			end },
			-- 3) si spegne: riga, puntino, "CLIC"
			{ 4.3, function()
				if not tv.Parent then
					return
				end
				st.mode = "dying"
				S.anim(0.5, function(a)
					st.squash = 1 - a
					st.droop = -0.6 * a
				end, function()
					S.say(tv, "CLIC!", WHITE, 0.6)
					S.seq({
						{ 0.3, function()
							if tv.Parent then
								S.fade(tv, 0.5)
							end
						end },
					})
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
