-- CRISTALLO (stella D, potere): la parete di cristallo che rimanda i colpi resta. In piu' dal terreno
-- spuntano punte colorate in fila verso il nemico, una dopo l'altra (cerchi d'avviso), e intorno a lui
-- si chiudono quattro lastre trasparenti: resta chiuso in un prisma. Il prisma vibra "DING... DING..."
-- sempre piu' forte e si frantuma in schegge luminose che volano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HUES = { Color3.fromRGB(140, 220, 255), Color3.fromRGB(200, 150, 255), Color3.fromRGB(255, 160, 220), Color3.fromRGB(160, 255, 210) }

	local function prism(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local t = S.enemy(u, 40)
		if not t then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or HUES[1])
		local from = S.ground(G.pos(u))
		local goal = S.ground(G.pos(t))
		local dir = G.flatDir(from, goal)
		local dist = math.min((goal - from).Magnitude, 36)
		S.say(u.model, "CRESCI!", c, 0.8)
		-- 1) punte in fila: ognuna spunta 0,5 s dopo il suo cerchio
		local n = math.max(3, math.floor(dist / 5))
		for i = 1, n do
			local p = S.ground(from + dir * (i * dist / (n + 1)))
			local hue = HUES[(i % 4) + 1]
			G.after(i * 0.12, function()
				if not u.alive then
					return
				end
				S.warn(p, 2, 0.5, hue)
				G.after(0.5, function()
					local spike = S.part({ shape = "Wedge", size = Vector3.new(1.2, 0.2, 1.2), color = hue, mat = "Glass", transp = 0.2, life = 2 })
					local base = CFrame.new(p) * CFrame.Angles(0, i * 1.3, 0)
					S.anim(0.25, function(a)
						if spike.Parent then
							spike.Size = Vector3.new(1.2, 0.2 + 3.5 * S.ease.back(a), 1.2)
							spike.CFrame = base * CFrame.new(0, spike.Size.Y / 2, 0)
						end
					end)
					S.fade(spike, 1.8)
					if u.alive then
						S.hit(u, p, 2, 2 * k, { knock = 10, up = 20, fx = item.fx, bag = bag })
					end
				end, "cristallo")
			end, "cristallo")
		end
		-- 2) il prisma si chiude intorno al nemico (mira bloccata, avviso 0,8 s)
		local tEnd = n * 0.12 + 0.5
		G.after(tEnd, function()
			if not (u.alive and t.alive) then
				return
			end
			local p = S.ground(G.pos(t))
			S.warn(p, 3, 0.8, c)
			local walls, rest = {}, {}
			for i = 1, 4 do
				local ang = i * math.pi / 2
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				walls[i] = S.part({ size = Vector3.new(4.4, 6, 0.3), color = HUES[i], mat = "Glass", transp = 0.45, life = 4 })
				local endCf = CFrame.lookAt(p + UP * 3 + out * 2.2, p + UP * 3)
				local startCf = endCf + out * 4 - UP * 6
				rest[i] = endCf
				S.anim(0.8, function(a)
					if walls[i].Parent then
						walls[i].CFrame = startCf:Lerp(endCf, S.ease.out(a))
					end
				end)
			end
			G.after(0.8, function()
				if not u.alive then
					return
				end
				S.show("label", p + UP * 7, { tx = "DING!", c = c })
				local _, list = S.hit(u, p, 3, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "freeze", 1.3, 1, u)
				end
				-- 3) vibra sempre piu' forte e si frantuma
				S.anim(1.2, function(a)
					local s = math.sin(a * 60) * 0.12 * a
					for i = 1, 4 do
						if walls[i].Parent then
							walls[i].CFrame = rest[i] + Vector3.new(s, 0, -s)
						end
					end
					if a > 0.5 and a < 0.53 then
						S.show("label", p + UP * 7, { tx = "DING!!", c = c, size = 1.3 })
					end
				end, function()
					for i = 1, 4 do
						S.remove(walls[i])
					end
					if not u.alive then
						return
					end
					S.show("props", p + UP * 3, { mode = "wedge", c = HUES[2], c2 = HUES[3], n = 12, r = 6, size = 0.6 })
					S.show("sparkle", p + UP * 3, { c = c, n = 16 })
					S.flash(p + UP * 3, c, 7)
					S.hit(u, p, 4.5, 7 * k, { knock = 45, up = 25, fx = item.fx, bag = bag })
				end)
			end, "cristallo")
		end, "cristallo")
	end

	return {
		onUse = function(ps, item)
			prism(ps, item)
		end,
	}
end
