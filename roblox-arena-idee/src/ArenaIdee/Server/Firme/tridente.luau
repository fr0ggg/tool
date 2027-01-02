-- TRIDENTE (stella B, arma): i colpi normali restano. Ogni terzo colpo pianti il tridente per terra
-- ("MAREA!"): tre righe a ventaglio si accendono e partono tre getti d'acqua che sbalzano via chi
-- colpiscono. Poi attorno al tridente si segna un cerchio e si alza un'onda ad anello che corre verso
-- l'esterno e trascina lontano chi incontra. Infine strappi il tridente da terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 190, 230)
	local FOAM = Color3.fromRGB(225, 250, 255)

	local function hideHeld(ps)
		local held = ps.held
		if not (held and held.Parent) then
			return nil
		end
		local saved = {}
		for _, d in ipairs(held:GetDescendants()) do
			if d:IsA("BasePart") then
				saved[#saved + 1] = { d, d.Transparency }
				d.Transparency = 1
			end
		end
		return saved
	end
	local function showHeld(saved)
		if saved then
			for i = 1, #saved do
				if saved[i][1].Parent then
					saved[i][1].Transparency = saved[i][2]
				end
			end
		end
	end

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function tide(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, SEA)
		local dir = S.dir(u, ps.aim)
		local base = S.ground(G.pos(u) + dir * 2.5)
		local len = 16 * sz
		local ringR = 15 * sz
		local opts = { bag = w, fx = item.fx, knock = 55, up = 25, slow = 1.2 }
		item.ready = math.max(item.ready or 0, G.now() + 3)

		-- 1) pianta il tridente: tre righe a ventaglio
		local saved = hideHeld(ps)
		local tri = S.prop("spear", "trident", { item.colors[1], item.colors[2] or item.colors[1], item.colors[3] or item.colors[1] }, 6 * sz)
		S.place(tri, CFrame.new(base + UP * 6 * sz) * CFrame.Angles(math.pi, 0, 0))
		S.anim(0.2, function(a)
			if tri.Parent then
				S.place(tri, CFrame.new(base + UP * (6 * sz * (1.6 - 0.75 * a))) * CFrame.Angles(math.pi, 0, 0))
			end
		end)
		S.fx("thud", { pos = base, r = 3 })
		S.say(base + UP * 5, "MAREA!", c, 0.8)
		local dirs = { rotY(dir, -0.45), dir, rotY(dir, 0.45) }
		for i = 1, 3 do
			S.fx("line", { from = base + UP * 0.2, to = base + dirs[i] * len + UP * 0.2, c = c, w = 0.5 })
		end
		S.warn(base + dir * len * 0.5, 3, 0.6, c)

		S.seq({
			-- 2) tre getti d'acqua
			{ 0.6, function()
				if not u.alive then
					return
				end
				local seen = {}
				for i = 1, 3 do
					local d = dirs[i]
					local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = c, transp = 0.3, mat = "Glass", life = 1 })
					S.anim(0.3, function(a)
						if jet.Parent then
							local l = math.max(1, len * S.ease.out(a))
							local mid = base + UP * 1 + d * (l / 2)
							jet.Size = Vector3.new(l, 1.6, 1.6)
							jet.CFrame = CFrame.lookAt(mid, mid + d) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end, function()
						S.fade(jet, 0.3)
						S.fx("geyser", { c = c, pos = base + d * len, r = 2 })
					end)
					local list = G.targets(u.team, base + d * len * 0.5, len * 0.5 + 3)
					for j = 1, #list do
						local o = list[j].u
						if not seen[o] and G.hitDist(o, base, base + d * len) <= 2 + (o.radius or 1) then
							seen[o] = true
							S.hitOne(u, o, 7 * k, opts)
							S.say(G.pos(o) + UP * 2, "SPLASH!", FOAM, 0.7)
						end
					end
				end
			end },
			-- 3) il cerchio dell'onda
			{ 1.1, function()
				if tri.Parent then
					S.warn(base, ringR, 0.6, c)
					S.show("ring", base, { c = c, r = ringR, dur = 0.6 })
					S.say(base + UP * 5, "ONDAAA!", c, 0.8)
				end
			end },
			-- 4) l'onda ad anello corre verso l'esterno
			{ 1.7, function()
				if not (u.alive and tri.Parent) then
					return
				end
				local segs = {}
				local NS = 12
				for i = 1, NS do
					segs[i] = S.part({ size = Vector3.new(3, 2, 1), color = (i % 2 == 0) and FOAM or c, transp = 0.25, mat = "Glass", life = 1.2 })
				end
				local seen = {}
				local wopts = { bag = w, fx = item.fx, knock = 95, slow = 1.5 }
				S.anim(0.7, function(a)
					local r = 2 + (ringR - 2) * S.ease.out(a)
					local hgt = 3 * math.sin(a * math.pi) + 0.5
					for i = 1, NS do
						local s = segs[i]
						if s.Parent then
							local ang = (i / NS) * math.pi * 2
							local p = base + Vector3.new(math.cos(ang) * r, hgt / 2, math.sin(ang) * r)
							s.Size = Vector3.new(r * 0.56, hgt, 1)
							s.CFrame = CFrame.lookAt(p, Vector3.new(base.X, p.Y, base.Z))
						end
					end
					local list = G.targets(u.team, base, r + 1)
					for j = 1, #list do
						local o = list[j].u
						if not seen[o] and list[j].d >= r - 3 then
							seen[o] = true
							S.hitOne(u, o, 6 * k, wopts)
						end
					end
				end, function()
					for i = 1, NS do
						if segs[i].Parent then
							S.fade(segs[i], 0.3)
						end
					end
				end)
			end },
			-- 5) strappa il tridente da terra
			{ 2.6, function()
				showHeld(saved)
				if tri.Parent then
					S.fx("poof", { pos = base, r = 2, c = FOAM })
					S.fade(tri, 0.3)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 3 ~= 2 then
				return false
			end
			return tide(ps, item, w)
		end,
	}
end
