-- OROLOGIO (stella F, aura): oltre al tempo che rallenta, sotto i tuoi piedi si stampa un quadrante gigante
-- con le dodici tacche e le lancette che girano all'impazzata ("TIC TAC TIC TAC!"). Poi la lancetta lunga
-- diventa una lama di luce e fa un giro completo del quadrante: chi viene spazzato prende la botta e resta
-- rallentato. Allo scoccare dell'ora "DONG!" il quadrante intero pulsa e blocca per un attimo chi e' ancora dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FACE = Color3.fromRGB(245, 240, 225)
	local INK = Color3.fromRGB(30, 30, 35)
	local GOLD = Color3.fromRGB(240, 190, 60)

	local function norm(a)
		a = a % (2 * math.pi)
		if a < 0 then
			a = a + 2 * math.pi
		end
		return a
	end

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local R = math.clamp(((item.p and item.p.radius) or 15) * (item.size or 1), 15, 22)
		local C = S.ground(G.pos(u))
		local life = 3.4
		-- quadrante, tacche e lancette
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 2, R * 2), color = item.colors[1] or FACE, transp = 0.55, life = life,
			cf = CFrame.new(C + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
		for i = 0, 11 do
			local a = i * math.pi / 6
			local big = (i % 3 == 0)
			local p = C + Vector3.new(math.sin(a), 0, -math.cos(a)) * (R - 1.2) + UP * 0.12
			S.part({ size = Vector3.new(big and 0.9 or 0.5, 0.1, big and 2.2 or 1.3), color = item.colors[2] or INK, neon = big, life = life,
				cf = CFrame.lookAt(p, C + UP * 0.12) })
		end
		local hand = S.part({ size = Vector3.new(0.9, 0.3, R), color = INK, life = life })
		local small = S.part({ size = Vector3.new(1.2, 0.3, R * 0.55), color = INK, life = life })
		local hub = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GOLD, mat = "Metal", life = life, cf = CFrame.new(C + UP * 0.3) })
		local function put(part, a, len, y)
			if part.Parent then
				local d = Vector3.new(math.sin(a), 0, -math.cos(a))
				part.CFrame = CFrame.lookAt(C + UP * y + d * (len / 2), C + UP * y + d * len)
			end
		end
		S.warn(C, R, 0.9, c)
		S.say(hub, "TIC TAC TIC TAC!", c, 0.9)
		-- le lancette girano all'impazzata (avviso)
		S.anim(0.9, function(a)
			put(hand, -a * 14, R, 0.25)
			put(small, -a * 4, R * 0.55, 0.3)
		end)
		-- la lancetta lunga diventa una lama: un giro completo in 1,2 s
		G.after(0.9, function()
			if not (hand.Parent and u.alive) then
				return
			end
			hand.Material = Enum.Material.Neon
			hand.Color = c
			hand.Size = Vector3.new(1.2, 2.5, R)
			S.show("label", C + UP * 6, { tx = "ZAC-ZAC!", c = c, size = 1 })
			local seen = {}
			local prev = 0
			S.anim(1.2, function(a)
				local ang = a * 2 * math.pi
				put(hand, ang, R, 1.3)
				local list = S.targets(u.team, C, R)
				for i = 1, #list do
					local v = list[i].u
					if not seen[v] then
						local p = G.pos(v)
						local ta = norm(math.atan2(p.X - C.X, -(p.Z - C.Z)))
						if ta >= prev - 0.05 and ta <= ang + 0.05 then
							seen[v] = true
							S.hitOne(u, v, 6 * k, { knock = 25, slow = 1.5, fx = item.fx, bag = bag })
							S.show("label", p + UP * 3, { tx = "TIC!", c = c, size = 0.6 })
						end
					end
				end
				prev = ang
			end, function()
				if hand.Parent then
					hand.Material = Enum.Material.SmoothPlastic
					hand.Color = INK
					hand.Size = Vector3.new(0.9, 0.3, R)
					put(hand, 0, R, 0.25)
				end
				put(small, 0, R * 0.55, 0.3)
				S.warn(C, R, 0.6, GOLD)
			end)
		end, "orologio")
		-- DONG! a mezzogiorno
		G.after(2.75, function()
			if not (disc.Parent and u.alive) then
				return
			end
			S.show("label", C + UP * 8, { tx = "DONG!", c = GOLD, size = 1.4 })
			S.show("ring", C + UP, { c = GOLD, r = R, n = 2 })
			S.shake(C, 1)
			local _, list = S.hit(u, C, R, 3 * k, { knock = 15, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "freeze", 0.7, 1, u)
			end
			S.fade(disc, 0.5)
		end, "orologio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
