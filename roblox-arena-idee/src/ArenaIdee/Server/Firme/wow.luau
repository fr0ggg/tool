-- WOW (stella E, sparo): i ventagli di stelline normali restano. Al primo colpo e poi ogni quattro gli
-- occhi ti diventano due stelle che girano e gridi "W-O-W!": dalla bocca escono le tre lettere giganti
-- luccicanti. Per terra si accendono la corsia della O e i punti dove rimbalzeranno le W (0,6 s): poi la O
-- rotola dritta in avanti travolgendo, e le due W saltellano ai lati a zig-zag schiacciando chi c'e' sotto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 40)

	-- una W fatta di 4 stecche (relativa al suo centro)
	local function placeW(bars, cf)
		for i = 1, 4 do
			local x = (i - 2.5) * 0.7
			local tilt = (i % 2 == 1) and 0.35 or -0.35
			bars[i].CFrame = cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, 0, tilt)
		end
	end

	local function wow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local dir = S.dir(u, ps.aim)
		local side = dir:Cross(UP)
		local start = S.ground(G.pos(u) + dir * 2)
		local len = 30
		-- occhi a stella
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.1), color = c, neon = true, life = 1.4 })
		end
		S.anim(1.3, function(a)
			for i = 1, 2 do
				if eyes[i].Parent and u.root then
					local p = u.root.Position + UP * 1.6 + dir * 0.7 + side * (i == 1 and -0.3 or 0.3)
					eyes[i].CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, a * 12 * (i == 1 and 1 or -1))
				end
			end
		end)
		S.say(u.model, "W-O-W!", c, 1)
		-- avvisi: corsia della O e rimbalzi delle W
		local finish = S.ground(start + dir * len)
		S.fx("line", { from = start + UP * 0.3, to = finish + UP * 0.3, c = c, w = 1.2 })
		S.warn(finish, 3, 1.6, c)
		local hops = {}
		for s = -1, 1, 2 do
			for j = 1, 3 do
				local off = side * s * ((j % 2 == 1) and 6 or 2.5)
				local p = S.ground(start + dir * (6 + j * 7) + off)
				hops[#hops + 1] = { p = p, s = s, j = j }
				S.warn(p, 2.8, 0.6 + j * 0.3, c)
			end
		end
		-- le lettere
		local O = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 4, 4), color = c, neon = true, life = 2.6 })
		local Oin = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.2, 2.2), color = Color3.fromRGB(40, 30, 10), life = 2.6 })
		local Ws = {}
		for s = 1, 2 do
			Ws[s] = {}
			for i = 1, 4 do
				Ws[s][i] = S.part({ size = Vector3.new(0.35, 2.2, 0.35), color = c, neon = true, life = 2.6 })
			end
			placeW(Ws[s], S.face(start + UP * 5 + side * (s == 1 and -2.5 or 2.5), dir))
		end
		local oCf = function(p, spin)
			return S.face(p, dir) * CFrame.Angles(spin, 0, 0)
		end
		O.CFrame = oCf(start + UP * 5, 0)
		Oin.CFrame = O.CFrame
		S.show("sparkle", start + UP * 5, { c = c, n = 12, r = 3 })
		-- la O rotola
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local seen, prev = {}, start + UP * 2
			S.anim(1, function(a)
				if not O.Parent then
					return
				end
				local p = S.ground(start:Lerp(finish, a)) + UP * 2
				O.CFrame = oCf(p, -a * 14)
				Oin.CFrame = O.CFrame
				S.sweep(u, prev, p, 2.4, 7 * k, { knock = 35, up = 15, fx = item.fx, bag = w }, seen)
				prev = p
			end, function()
				S.show("label", finish + UP * 4, { tx = "WOW!", c = c })
				S.fx("pop", { pos = finish + UP * 2, r = 4, c = c })
				S.remove(O)
				S.remove(Oin)
			end)
		end, "wow O")
		-- le W saltellano a zig-zag
		for s = 1, 2 do
			local last = start + UP * 5 + side * (s == 1 and -2.5 or 2.5)
			for n = 1, 3 do
				local h = hops[(s - 1) * 3 + n]
				local from = last
				local to = h.p + UP * 1.2
				last = to
				G.after(0.6 + (n - 1) * 0.3, function()
					S.anim(0.3, function(a)
						local p = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
						if Ws[s][1].Parent then
							placeW(Ws[s], S.face(p, dir))
						end
					end, function()
						if u.alive then
							S.hit(u, h.p, 2.8, 3 * k, { knock = 20, stun = 0.3, fx = item.fx, bag = w })
						end
						if n == 3 then
							for i = 1, 4 do
								S.remove(Ws[s][i])
							end
							S.show("sparkle", to, { c = c, n = 8, r = 2 })
						end
					end)
				end, "wow W")
			end
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 1 then
				return false
			end
			return wow(ps, item, w)
		end,
	}
end
