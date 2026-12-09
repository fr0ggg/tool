-- KETCHUP (stella D, arma): gli schizzi normali restano. Ogni decimo colpo la bottiglia fa "PFFRRT..." a
-- vuoto (escono solo goccioline e la bottiglia trema), intanto davanti a te si accendono i cerchi
-- dove arrivera' lo spruzzo. Poi SPLOTCH!: uno schizzo enorme a ventaglio che acceca chi e' davanti
-- (confuso) e lascia per terra tre strisce rosse: chi ci resta sopra scivola via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 25, 20)

	local function squirt(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local e = S.enemy(u, 30)
		local dir = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local from = G.pos(u)
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		-- 1) PFFRRT a vuoto: goccioline e avvisi a ventaglio (mira bloccata)
		S.say(u.model, "PFFRRT...", c, 0.9)
		for i = 1, 4 do
			G.after(i * 0.15, function()
				if u.alive then
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), cf = CFrame.new(G.pos(u) + dir * 2 + UP * 1.5 + side * (math.random() - 0.5)), color = c, life = 0.4 })
				end
			end, "ketchup")
		end
		if ps.held and ps.held.Parent then
			local held = ps.held
			S.anim(0.8, function(a)
				local hand = held.PrimaryPart
				if hand and hand.Parent then
					for _, wd in ipairs(hand:GetChildren()) do
						if wd:IsA("Weld") then
							wd.C1 = CFrame.Angles(math.sin(a * 60) * 0.2 * (1 - a), 0, 0)
						end
					end
				end
			end)
		end
		for i = -1, 1 do
			local d = (dir + side * i * 0.45).Unit
			S.warn(S.ground(from + d * 8), 3, 0.8, c)
			S.warn(S.ground(from + d * 15), 3, 0.8, c)
		end
		-- 2) SPLOTCH!
		G.after(0.8, function()
			if not (u.alive and u.root) then
				return
			end
			S.show("label", from + dir * 6 + UP * 4, { tx = "SPLOTCH!", c = c, size = 1.3 })
			S.fx("cone", { c = c, dir = dir, from = from + UP * 1.5, range = 18 })
			S.show("props", from + dir * 10 + UP, { mode = "ball", c = c, n = 12, r = 8, size = 0.5 })
			S.cone(u, from, dir, 18, 55, 7 * k, { knock = 25, fx = item.fx, bag = w })
			local list = G.targets(u.team, from + dir * 9, 10)
			for j = 1, #list do
				local o = list[j].u
				if G.flatDir(from, G.pos(o)):Dot(dir) > 0.5 then
					S.status(o, "confuse", 1.4, 1, u)
					S.show("tint", o, { c = c, dur = 1 })
				end
			end
			-- 3) le tre strisce rosse a terra: chi ci resta sopra dopo 0,7 s scivola
			local stripes = {}
			for i = -1, 1 do
				local d = (dir + side * i * 0.45).Unit
				local a0, b0 = S.ground(from + d * 4), S.ground(from + d * 18)
				stripes[#stripes + 1] = { a0, b0 }
				S.part({ size = Vector3.new(1.6, 0.08, (b0 - a0).Magnitude), cf = CFrame.lookAt((a0 + b0) / 2 + UP * 0.05, b0 + UP * 0.05), color = c, mat = "Glass", transp = 0.1, life = 2.2 })
			end
			G.after(0.7, function()
				if not u.alive then
					return
				end
				for i = 1, #stripes do
					local s0 = stripes[i]
					S.line(u, s0[1] + UP, s0[2] + UP, 1.6, 2 * k, { knock = 40, up = 25, fx = item.fx, bag = w })
				end
				S.show("label", from + dir * 12 + UP * 3, { tx = "SCIVOLA!", c = c })
			end, "ketchup")
		end, "ketchup")
		return true
	end

	return {
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 10 ~= 0 then
				return false
			end
			return squirt(ps, item, w)
		end,
	}
end
