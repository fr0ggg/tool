-- CONO GELATO (stella B): la pallina di gelato salta giu' dal cono, vola sul nemico e si scioglie
-- in una pozza scivolosa che gela i piedi a chi c'e' dentro. Poi il cono vuoto fa una capriola in
-- alto, si gira a punta in giu' e si pianta come una trivella dove c'e' il cerchio d'avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAFFLE = Color3.fromRGB(215, 160, 85)
	local FROST = Color3.fromRGB(190, 235, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local scoopC = item.colors[1] or Color3.fromRGB(255, 235, 200)
		local berry = item.colors[3] or Color3.fromRGB(255, 120, 150)
		local c = G.fxColor(item.fx, FROST)
		rec.bits = {}
		-- il cono: anelli di cialda sempre piu' stretti verso la punta, e la pallina sopra
		local cone = {}
		for i = 1, 4 do
			local d = (0.35 + i * 0.4) * sz
			cone[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.65 * sz, d, d), color = (i % 2 == 0) and WAFFLE or (item.colors[2] or WAFFLE), mat = "Fabric", life = 8 })
			rec.bits[#rec.bits + 1] = cone[i]
		end
		local scoop = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2) * sz, color = scoopC, life = 8 })
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * sz, color = berry, life = 8 })
		rec.bits[#rec.bits + 1] = scoop
		rec.bits[#rec.bits + 1] = drop
		local st = { cf = CFrame.new(G.pos(u) + dir * 3 + UP * 2), scoopOn = true, flip = 0 }
		local function placeCone()
			local base = st.cf * CFrame.Angles(st.flip, 0, 0)
			for i = 1, 4 do
				if cone[i].Parent then
					cone[i].CFrame = base * CFrame.new(0, (i - 1) * 0.6 * sz, 0) * FLAT
				end
			end
			if st.scoopOn then
				scoop.CFrame = base * CFrame.new(0, 3.2 * sz, 0)
				drop.CFrame = base * CFrame.new(0, 4.2 * sz, 0)
			end
		end
		S.loop(function(dt, t)
			if not S.alive(rec) then
				for _, p in ipairs(rec.bits) do
					S.remove(p)
				end
				return false
			end
			if st.follow and u.alive then
				st.cf = CFrame.new(G.pos(u) + dir * 3 + UP * (2 + math.sin(t * 4) * 0.2))
			end
			placeCone()
			return cone[1].Parent ~= nil
		end, 8)
		st.follow = true
		S.say(scoop, "MI SCIOLGO!", scoopC, 1)

		-- 1) la pallina vola e diventa una pozza scivolosa
		local puddle, pPos
		S.seq({
			{ 0.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				pPos = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 14)
				S.warn(pPos, 4, 0.6, c)
				st.scoopOn = false
				local from = scoop.Position
				S.anim(0.6, function(a)
					if e and e.alive and (S.ground(G.pos(e)) - pPos).Magnitude < 8 then
						pPos = S.ground(G.pos(e))
					end
					local p = from:Lerp(pPos + UP, a) + UP * (5 * a * (1 - a))
					scoop.CFrame = CFrame.new(p)
					drop.CFrame = CFrame.new(p + UP * sz)
				end, function()
					if not S.alive(rec) then
						return
					end
					S.remove(drop)
					S.fx("poof", { pos = pPos, r = 3, c = scoopC })
					S.show("label", pPos + UP * 4, { tx = "SPLOF!", c = berry })
					-- la pallina si spiaccica e si allarga
					puddle = scoop
					local R = 5 * math.sqrt(sz)
					S.anim(0.4, function(a)
						if puddle.Parent then
							puddle.Shape = Enum.PartType.Cylinder
							puddle.Size = Vector3.new(0.25, R * 2 * a + 0.5, R * 2 * a + 0.5)
							puddle.CFrame = CFrame.new(pPos + UP * 0.12) * FLAT
							puddle.Material = Enum.Material.Ice
						end
					end)
					local _, list = S.hit(u, pPos + UP, R, 4 * k, { fx = item.fx, knock = 0, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "freeze", 1, 1, u)
						if list[i].u.model then
							S.say(list[i].u.model, "PIEDI GELATI!", FROST, 1)
						end
					end
					-- la pozza resta: chi ci passa scivola (si vede da 0,6 s prima)
					local slid = {}
					for j = 1, 4 do
						G.after(0.6 * j, function()
							if not (S.alive(rec) and puddle.Parent) then
								return
							end
							local _, l2 = S.hit(u, pPos + UP, R, 2 * k, { fx = item.fx, knock = 0, slow = 1, bag = rec })
							for m = 1, #l2 do
								local t = l2[m].u
								if not slid[t] then
									slid[t] = true
									S.status(t, "stun", 0.6, 1, u)
									S.show("label", G.pos(t) + UP * 4, { tx = "SCIVOLA!", c = FROST })
								end
							end
						end, "gelato pozza")
					end
					G.after(3.2, function()
						if puddle.Parent then
							S.fade(puddle, 0.6)
						end
					end, "gelato via")
				end)
			end },
			-- 2) il cono vuoto fa una capriola in alto sopra il nemico
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.follow = false
				local e = S.enemy(u, 40)
				local drill = e and S.ground(G.pos(e)) or pPos or S.ground(G.pos(u) + dir * 14)
				S.say(cone[4], "TRIVELLA!", WAFFLE, 1)
				local from = st.cf.Position
				local high = drill + UP * 14
				S.warn(drill, 3.5, 1.1, c)
				-- 0,6 s prima di scendere corregge la mira (avviso nuovo)
				G.after(0.5, function()
					if S.alive(rec) and e and e.alive then
						local now = S.ground(G.pos(e))
						if (now - drill).Magnitude > 1.5 and (now - drill).Magnitude < 12 then
							drill = now
							high = drill + UP * 14
							S.warn(drill, 3.5, 0.6, c)
						end
					end
				end, "gelato mira")
				S.anim(0.7, function(a)
					st.cf = CFrame.new(from:Lerp(high, S.ease.out(a)))
					st.flip = a * math.pi * 2
				end, function()
					st.flip = 0
				end)
				-- 3) giu' a punta, gira e si pianta
				S.seq({
					{ 0.8, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.3, function(a)
							st.cf = CFrame.new(high:Lerp(drill + UP * 0.5, a * a)) * CFrame.Angles(0, a * 10, 0)
						end, function()
							if not S.alive(rec) then
								return
							end
							S.fx("uproot", { pos = drill, r = 4 })
							S.fx("spikes", { pos = drill, r = 4, c = c })
							S.shake(drill, 1.4)
							S.hit(u, drill + UP, 3.5, 12 * k, { fx = item.fx, knock = 30, stun = 0.8, bag = rec })
							S.show("label", drill + UP * 5, { tx = "TESTA GELATA!", c = FROST })
							-- continua a girare piantato nel terreno, poi salta fuori
							S.anim(0.7, function(a)
								st.cf = CFrame.new(drill - UP * (1.2 * sz * a)) * CFrame.Angles(0, a * 20, 0)
							end, function()
								S.say(drill + UP * 2, "POP!", WAFFLE, 0.6)
								for i = 1, 4 do
									if cone[i].Parent then
										S.fade(cone[i], 0.5)
									end
								end
							end)
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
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
		end,
	}
end
