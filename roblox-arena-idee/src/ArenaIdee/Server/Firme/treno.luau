-- TRENO (stella A): fischio "CIUF CIUF!" e i binari si posano da soli davanti a te (sono l'avviso).
-- La locomotiva esce da terra coi vagoni e sfreccia travolgendo chi e' sui binari; in fondo frena
-- tra le scintille, i vagoni si staccano e rotolano sui nemici come birilli giganti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 150, 160)
	local WOOD = Color3.fromRGB(110, 75, 45)
	local STEAM = Color3.fromRGB(240, 240, 240)

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.4, h * 1.5)
		end
		return h * 2.2, h * 0.8
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local me = (u and u.root) and u.root.Position or spot
		local th = math.clamp(item.height * (item.size or 1) * 0.55, 4, 9)
		local loco = S.model(item, { height = th })
		rec.model = loco
		local L, W = sizeOf(loco, th)
		local S0 = S.ground(me + dir * 3)
		local trackLen = 46
		local S1 = S.ground(S0 + dir * trackLen)
		local runTo = S.ground(S0 + dir * (trackLen - L * 0.6))
		local gauge = math.clamp(W * 0.35, 1, 3)
		local extra = {}
		rec.extra = extra

		-- 1) i binari si posano da soli (l'avviso del passaggio)
		S.fx("line", { from = S0 + UP * 0.3, to = S1 + UP * 0.3, c = Color3.fromRGB(255, 80, 50), w = W + 2 })
		local rails = {}
		for i = 1, 2 do
			rails[i] = S.part({ size = Vector3.new(0.3, 0.3, 0.1), color = STEEL, mat = "Metal", cf = S.face(S0, dir), life = 6.5 })
			extra[#extra + 1] = rails[i]
		end
		local sleepers = 7
		local placed = 0
		S.anim(0.8, function(a)
			local l = trackLen * a + 0.1
			for i = 1, 2 do
				if rails[i].Parent then
					local sx = (i == 1) and -1 or 1
					rails[i].Size = Vector3.new(0.3, 0.3, l)
					rails[i].CFrame = S.face(S0 + dir * (l * 0.5) + side * (sx * gauge) + UP * 0.25, dir)
				end
			end
			while placed < sleepers and (placed + 0.5) / sleepers <= a do
				placed = placed + 1
				local p = S0 + dir * ((placed - 0.5) / sleepers * trackLen) + UP * 0.08
				local sl = S.part({ size = Vector3.new(gauge * 2 + 1.2, 0.2, 0.8), cf = S.face(p, dir), color = WOOD, mat = "Wood", life = 6.5 })
				extra[#extra + 1] = sl
				S.fx("poof", { pos = p, r = 1, c = WOOD })
			end
		end)

		-- locomotiva che esce da terra, coi vagoni dietro
		local start = S0 - dir * (L * 0.2)
		S.place(loco, S.face(start, dir) - UP * th)
		S.fx("uproot", { pos = start, r = W })
		S.anim(0.5, function(a)
			if loco.Parent then
				S.place(loco, S.face(start, dir) - UP * (th * (1 - S.ease.out(a))))
			end
		end)
		local nw = math.clamp(math.floor(3 * (item.count or 1) + 0.5), 2, 4)
		local wagons = {}
		local cols = item.colors
		for i = 1, nw do
			local body = S.part({ size = Vector3.new(W * 0.9, th * 0.55, L * 0.6), color = cols[((i - 1) % #cols) + 1] or STEEL, mat = "Metal", life = 6.5 })
			local roof = S.part({ size = Vector3.new(W, th * 0.08, L * 0.62), color = Color3.fromRGB(60, 60, 65), life = 6.5 })
			wagons[i] = { body = body, roof = roof, attached = true, off = L * 0.5 + (i - 0.5) * (L * 0.68) }
			extra[#extra + 1] = body
			extra[#extra + 1] = roof
		end
		local function placeWagon(wg, cf)
			if wg.body.Parent then
				wg.body.CFrame = cf * CFrame.new(0, th * 0.35, 0)
			end
			if wg.roof.Parent then
				wg.roof.CFrame = cf * CFrame.new(0, th * 0.66, 0)
			end
		end
		S.loop(function()
			if not (loco.Parent and S.alive(rec)) then
				return false
			end
			local cf = S.cf(loco)
			local any = false
			for i = 1, nw do
				local wg = wagons[i]
				if wg.attached then
					any = true
					placeWagon(wg, cf * CFrame.new(0, 0, wg.off))
				end
			end
			return any
		end, 6)

		S.cine(u, {
			title = "IN CARROZZA!",
			c = c,
			shots = {
				{ from = S0 + dir * 18 + side * (gauge + 1.5) + UP * 1, at = S0 + UP * (th * 0.5), t = 1.1, fov = 50 },
				{ from = S0 + side * 20 + dir * 8 + UP * 5, at = S0 + dir * 14 + UP * 2, to = S0 + side * 20 + dir * 26 + UP * 5, t = 1.0, fov = 60 },
			},
		})
		-- fischio e vapore
		for i = 0, 2 do
			S.seq({
				{ 0.2 + i * 0.25, function()
					if loco.Parent then
						local cf = S.cf(loco)
						S.fx("poof", { pos = (cf * CFrame.new(0, th * 1.05, -L * 0.3)).Position, r = 2 + i, c = STEAM })
					end
				end },
			})
		end
		S.seq({
			{ 0.3, function()
				if loco.Parent then
					S.say(loco, "CIUF CIUF!", STEAM, 1.1)
				end
			end },
			-- 2) sfreccia sui binari
			{ 1.1, function()
				if not (S.alive(rec) and loco.Parent) then
					return
				end
				S.fx("dash", { model = loco, c = c })
				local face = S.face(start, dir)
				local hitOnce = {}
				local last = start
				S.anim(1.0, function(a)
					if not loco.Parent then
						return
					end
					local p = S.ground(start:Lerp(runTo, a * a * (3 - 2 * a)))
					S.place(loco, face + (p - face.Position))
					local seg = (p - last).Magnitude
					local n = math.max(1, math.ceil(seg / 2))
					for j = 1, n do
						local q = last:Lerp(p, j / n) - dir * (L * 0.1)
						S.hit(u, q, W * 0.5 + 1.5, 12 * k, { knock = 85, fx = item.fx, skip = hitOnce, bag = rec })
						for _, t in ipairs(G.targets(u.team, q, W * 0.5 + 1.5)) do
							hitOnce[t.u] = true
						end
					end
					last = p
				end, function()
					if not (S.alive(rec) and loco.Parent) then
						return
					end
					-- 3) frena tra le scintille, i vagoni si staccano e rotolano
					S.say(loco, "STRIIIDD!", Color3.fromRGB(255, 220, 120), 0.8)
					S.fx("poof", { pos = runTo + side * gauge, r = 2, c = Color3.fromRGB(255, 200, 80) })
					S.fx("poof", { pos = runTo - side * gauge, r = 2, c = Color3.fromRGB(255, 200, 80) })
					local foes = G.targets(u.team, runTo - dir * 10, 35)
					for i = 1, nw do
						local wg = wagons[i]
						wg.attached = false
						local from = wg.body.Parent and wg.body.Position or runTo
						local e = foes[((i - 1) % math.max(1, #foes)) + 1]
						local land
						if e and e.u.alive then
							land = S.ground(G.pos(e.u) + side * ((i - (nw + 1) / 2) * 2.5))
						else
							land = S.ground(runTo + side * ((i % 2 == 0) and 9 or -9) - dir * (i * 4))
						end
						local R = 5
						S.warn(land, R, 0.75, Color3.fromRGB(255, 80, 50))
						S.seq({
							{ 0.75 + (i - 1) * 0.12, function()
								if not (S.alive(rec) and wg.body.Parent) then
									return
								end
								local rollDir = G.flatDir(from, land)
								local fromCF = S.face(S.ground(from), rollDir)
								local axis = (fromCF - fromCF.Position)
								S.anim(0.6, function(a)
									local p = S.ground(S.ground(from):Lerp(land, a)) + UP * (5 * 4 * a * (1 - a))
									-- rotola sul fianco mentre vola
									placeWagon(wg, CFrame.new(p + UP * (th * 0.3)) * axis * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, a * math.pi * 3) * CFrame.new(0, -th * 0.35, 0))
								end, function()
									if not S.alive(rec) then
										return
									end
									S.fx("boom", { pos = land + UP, r = R, c = c })
									S.shake(land, 1.5)
									local n = S.hit(u, land, R, 7 * k, { knock = 60, fx = item.fx, bag = rec })
									if n > 0 then
										S.say(land + UP * 4, "BIRILLI SUI BINARI!", c, 0.8)
									end
									if wg.body.Parent then
										S.fade(wg.body, 0.6)
									end
									if wg.roof.Parent then
										S.fade(wg.roof, 0.6)
									end
								end)
							end },
						})
					end
				end)
			end },
			-- 4) finale: ultimo fischio, la locomotiva sprofonda e i binari spariscono
			{ 3.9, function()
				if not loco.Parent then
					return
				end
				S.say(loco, "CIUF!", STEAM, 0.8)
				S.fx("poof", { pos = S.cf(loco).Position + UP * th, r = 3, c = STEAM })
				local base = S.cf(loco)
				S.anim(0.7, function(a)
					if loco.Parent then
						S.place(loco, base - UP * (th * a * a))
					end
				end, function()
					if loco.Parent then
						loco:Destroy()
					end
				end)
				for _, p in ipairs(extra) do
					if p.Parent then
						S.fade(p, 0.8)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				if p.Parent then
					S.fade(p, 0.3)
				end
			end
		end,
	}
end
