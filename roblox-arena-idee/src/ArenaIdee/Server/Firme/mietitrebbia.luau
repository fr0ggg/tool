-- MIETITREBBIA (stella H, aura): le lame rotanti attorno a te falciano come sempre. In piu' davanti a te
-- spunta di colpo una striscia di grano dorato fino al nemico (e' l'avviso) e l'aspo gigante, la ruota a
-- pale rosse della mietitrebbia, ci rotola sopra falciando le spighe: "FRUSH FRUSH!". In fondo chi sta sul
-- campo viene arrotolato in una balla di fieno, "BALLA PRONTA!", che salta in aria e si sfascia in paglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 195, 70)
	local STRAW = Color3.fromRGB(215, 180, 95)
	local RED = Color3.fromRGB(200, 50, 40)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GOLD)
		local reelC = item.colors[3] or RED
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir, start, stop, len
		local stalks = {}
		S.seq({
			{ 0.15, function()
				if not u.alive then
					return
				end
				dir = S.dir(u, ps.aim)
				len = 16
				local e = S.enemy(u, 40)
				if e then
					dir = G.flatDir(G.pos(u), G.pos(e))
					len = math.clamp((G.pos(e) - G.pos(u)).Magnitude + 2, 10, 26)
				end
				start = S.ground(G.pos(u) + dir * 2)
				stop = S.ground(start + dir * len)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				-- il campo di grano spunta da terra: due file di spighe fino al nemico
				for i = 1, 6 do
					for j = -1, 1, 2 do
						local at = S.ground(start + dir * (len * i / 6) + side * (j * 1.6 * sz))
						local st = S.part({ size = Vector3.new(0.5, 2.6, 0.5) * sz, color = (i % 2 == 0) and STRAW or c, mat = "Grass", life = 2.6 })
						st.CFrame = CFrame.new(at - UP * 1.3)
						stalks[#stalks + 1] = { p = st, d = len * i / 6, at = at }
						S.anim(0.3, function(a)
							if st.Parent then
								st.CFrame = CFrame.new(at + UP * (1.3 * sz * a - 1.3 * (1 - a))) * CFrame.Angles(0, 0, math.sin(a * 6 + i) * 0.15)
							end
						end)
					end
				end
				S.warn(start + dir * (len * 0.5), 3, 1.6, c)
				S.warn(stop, 4 * sz, 1.65, c)
				S.say(stop + UP * 5, "CAMPO PRONTO!", c, 0.8)
			end },
			{ 0.85, function()
				if not (u.alive and dir) then
					return
				end
				-- l'aspo: mozzo + quattro pale che girano mentre rotola sul campo
				local R = 1.7 * sz
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(6 * sz, 0.8, 0.8), color = Color3.fromRGB(60, 60, 60), life = 1.3 })
				local slats = {}
				for i = 1, 4 do
					slats[i] = S.part({ size = Vector3.new(6 * sz, 0.3, 0.9), color = reelC, life = 1.3 })
				end
				S.say(hub, "FRUSH FRUSH!", reelC, 0.8)
				local seen = {}
				local prev = start + UP * R
				S.anim(0.9, function(a)
					if not (hub.Parent and u.alive) then
						return
					end
					local p = start + dir * (len * a) + UP * R
					local base = CFrame.lookAt(p, p + dir)
					hub.CFrame = base
					for i = 1, 4 do
						slats[i].CFrame = base * CFrame.Angles(-a * 14 + i * math.pi / 2, 0, 0) * CFrame.new(0, R, 0)
					end
					for i = 1, #stalks do
						local s = stalks[i]
						if s.p.Parent and s.d <= len * a then
							S.show("props", s.at + UP, { c = STRAW, n = 2, mode = "cyl" })
							s.p:Destroy()
						end
					end
					S.sweep(u, prev, p, 2 * sz, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
					prev = p
				end, function()
					S.fade(hub, 0.2)
					for i = 1, 4 do
						S.fade(slats[i], 0.2)
					end
				end)
			end },
			{ 1.8, function()
				if not (u.alive and stop) then
					return
				end
				-- in fondo: balla di fieno attorno a chi e' rimasto sul campo
				local _, list = S.hit(u, stop, 4 * sz, 8 * k, { knock = 4, up = 26, stun = 0.8, fx = item.fx, bag = bag })
				S.show("label", stop + UP * 6, { tx = "BALLA PRONTA!", c = c, size = 1 })
				for j = 1, math.min(3, #(list or {})) do
					local t = list[j].u
					local p0 = G.pos(t)
					local bale = S.part({ shape = "Cylinder", size = Vector3.new(4, 4.2, 4.2), color = STRAW, mat = "Grass", life = 1.2 })
					S.anim(0.7, function(a)
						if bale.Parent then
							bale.CFrame = CFrame.new(p0 + UP * (8 * a * (1.4 - a))) * CFrame.Angles(0, a * 4, math.pi / 2 + a * 3)
						end
					end, function()
						S.show("props", bale.Position, { c = STRAW, n = 10, mode = "cyl" })
						S.show("bubble", t, { tx = "ETCI'!", c = STRAW })
						bale:Destroy()
					end)
				end
				if #(list or {}) == 0 then
					S.show("props", stop + UP, { c = STRAW, n = 8, mode = "cyl" })
				end
			end },
		})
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
