-- LIBECCIO (stella K, forza): la sventola carica di spruzzi che ti libera lo spazio attorno resta. Al primo
-- colpo e poi ogni terzo accanto al nemico si pianta il palo di una MANICA A VENTO a strisce, floscia.
-- "DA SUD-OVEST!": il libeccio la gonfia, "FLAP FLAP", lei si piega di colpo e si ingoia il nemico
-- (il cerchio avvisa): "GLOMP!". Dentro soffia e sbuffa spruzzi salati, "FFFFF...", poi lo risputa
-- fuori dalla parte stretta come un tappo: "PFUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 70, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local POLE = Color3.fromRGB(160, 165, 175)
	local SPRAY = Color3.fromRGB(150, 210, 240)
	-- il libeccio soffia da sud-ovest verso nord-est: la manica punta sempre di la'
	local WIND = Vector3.new(1, 0, -1).Unit
	local RAD = { 2.6, 2.3, 2, 1.7 }
	local LEN = 1.8

	local function sock(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or SPRAY
		local cS = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local Q = S.ground(P - WIND * 5)
		local T = Q + UP * 7
		local hor = Vector3.new(P.X - T.X, 0, P.Z - T.Z).Magnitude
		local dip = math.atan2(T.Y - (P.Y + 3), math.max(1, hor))
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = POLE, mat = "Metal", life = 3.4 })
		local segs = {}
		for i = 1, 4 do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(LEN, RAD[i], RAD[i]), color = (i % 2 == 1) and RED or WHITE, mat = "Fabric", life = 3.4 })
		end
		-- phi = quanto la manica pende in giu', fill = quanto e' gonfia, g = palo che sale
		local st = { phi = 1.45, fill = 0, g = 0, pump = 0 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local h = 0.2 + 7 * st.g
			pole.Size = Vector3.new(h, 0.5, 0.5)
			pole.CFrame = CFrame.new(Q + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local top = Q + UP * h
			local flap = math.sin(t * 14) * 0.08 * st.fill
			local pos = top
			for i = 1, 4 do
				local ph = st.phi + flap * i
				local a = WIND * math.cos(ph) - UP * math.sin(ph)
				local r = RAD[i] * (0.35 + 0.65 * st.fill) * (1 + st.pump * math.sin(t * 20 + i))
				local L = LEN * (0.7 + 0.3 * st.fill)
				local mid = pos + a * (L / 2)
				local sg = segs[i]
				if sg.Parent then
					sg.Size = Vector3.new(L, r, r)
					sg.CFrame = CFrame.lookAt(mid, mid + a) * CFrame.Angles(0, math.pi / 2, 0)
				end
				pos = pos + a * L
			end
			return true
		end, 3.4)
		S.anim(0.3, function(a)
			st.g = S.ease.back(a)
		end)
		S.say(Q + UP * 9, "DA SUD-OVEST!", c1, 0.8)
		S.seq({
			{ 0.3, function()
				S.say(segs[2], "FLAP FLAP", WHITE, 0.6)
				S.show("smoke", T, { c = SPRAY, n = 4, r = 2 })
				S.anim(0.5, function(a)
					st.fill = S.ease.out(a)
					st.phi = 1.45 - 1.5 * S.ease.out(a)
				end)
			end },
			{ 0.6, function()
				if u.alive then
					S.warn(P, 4, 0.85, cS)
				end
			end },
			{ 1.3, function()
				S.anim(0.15, function(a)
					st.phi = -0.05 + (dip + 0.05) * a
				end, function()
					if not (u.alive and e.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "GLOMP!", c = RED, size = 1.1 })
					S.hit(u, P, 4, 5 * k, { knock = 0, stun = 1, fx = item.fx, bag = w })
				end)
			end },
			{ 1.5, function()
				st.pump = 0.15
				S.say(segs[3], "FFFFF...", cS, 0.7)
				S.show("smoke", P + UP * 3, { c = SPRAY, n = 8, r = 3 })
				if u.alive then
					S.warn(S.ground(P + WIND * 1.5), 5, 0.75, cS)
				end
			end },
			{ 2.25, function()
				st.pump = 0
				S.anim(0.15, function(a)
					st.phi = dip - (dip + 0.25) * a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + WIND * 4 + UP * 6, { tx = "PFUI!", c = c1, size = 1.4 })
				S.fx("geyser", { c = SPRAY, pos = P + WIND * 2, r = 3 })
				S.hit(u, S.ground(P - WIND * 2.5), 6, 7 * k, { knock = 48, up = 14, fx = item.fx, bag = w })
			end },
			{ 2.8, function()
				S.anim(0.3, function(a)
					st.fill = 1 - a
					st.phi = -0.25 + 1.7 * a
				end, function()
					S.fade(pole, 0.3)
					for i = 1, 4 do
						S.fade(segs[i], 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.sockBusy or 0) then
				return
			end
			w.sockBusy = G.now() + 3.2
			sock(ps, item, w)
		end,
	}
end
