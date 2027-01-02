-- GLIPTODONTE (stella I, scudo): ti ripari sotto il guscio di armadillo gigante come sempre. In piu' da
-- dietro il guscio esce la sua CODA AD ANELLI corazzati con la punta chiodata e ti gira attorno come la
-- lancetta di un orologio: il primo giro e' lento e trasparente ("TIC... TAC...", e' l'avviso), il
-- secondo velocissimo: "GIRO DI CODA!" e chi e' nel cerchio vola via. Poi la coda rientra: "TOC TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(140, 100, 55)
	local SPIKE = Color3.fromRGB(235, 220, 190)
	local N = 6

	local function tail(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 180, 80))
		local sc = item.colors[1] or SHELL
		local R = 15 * math.clamp(item.size or 1, 0.85, 1.3)
		local rings = {}
		for i = 1, N do
			local s = 1.6 - i * 0.08
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(R / N, s, s), color = (i % 2 == 0) and sc or c, mat = "Slate", transp = 0.6, life = 3.3 })
		end
		local club = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = sc, mat = "Slate", transp = 0.6, life = 3.3 })
		local spikes = {}
		for i = 1, 4 do
			spikes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 0.8), color = SPIKE, transp = 0.6, life = 3.3 })
		end
		local st = { ang = math.atan2(-S.dir(u, ps.aim).Z, -S.dir(u, ps.aim).X), out = 0, mode = "slow" }
		local seen = {}
		S.warn(S.ground(G.pos(u)), R, 1.3, c)
		S.say(u.model, "TIC... TAC...", c, 1.1)
		local function setT(tr)
			for i = 1, N do
				rings[i].Transparency = tr
			end
			club.Transparency = tr
			for i = 1, 4 do
				spikes[i].Transparency = tr
			end
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root and club.Parent) then
				return false
			end
			local O = S.ground(G.pos(u)) + UP * 1.2
			local prev = st.ang
			if t < 0.3 then
				st.out = t / 0.3
			end
			if st.mode == "slow" then
				st.ang = st.ang + dt * (2 * math.pi / 1.1)
				if t >= 1.3 then
					st.mode = "fast"
					setT(0)
					S.show("label", O + UP * 6, { tx = "GIRO DI CODA!", c = c, size = 1.2 })
					S.shake(O, 0.5)
				end
			elseif st.mode == "fast" then
				st.ang = st.ang + dt * (2 * math.pi / 0.45)
				local dirs = { prev, (prev + st.ang) / 2, st.ang }
				for j = 1, 3 do
					local v = Vector3.new(math.cos(dirs[j]), 0, math.sin(dirs[j]))
					S.sweep(u, O + v * 3, O + v * R, 2.2, 9 * k, { knock = 28, up = 6, fx = item.fx, bag = bag }, seen)
				end
				if t >= 1.75 then
					st.mode = "back"
					setT(0.3)
					S.say(u.model, "TOC TOC!", c, 0.7)
				end
			else
				st.out = math.max(0, st.out - dt * 2.5)
				st.ang = st.ang + dt * 2
				if st.out <= 0 then
					for i = 1, N do
						S.remove(rings[i])
					end
					S.remove(club)
					for i = 1, 4 do
						S.remove(spikes[i])
					end
					return false
				end
			end
			-- anelli, mazza e chiodi lungo la lancetta
			local v = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local L = R * st.out
			local wob = math.sin(t * 9) * 0.3
			for i = 1, N do
				local mid = O + v * (L * (i - 0.5) / N) + UP * wob * (i / N)
				rings[i].CFrame = CFrame.lookAt(mid, mid + v) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local tip = O + v * L + UP * wob
			club.CFrame = CFrame.new(tip)
			for i = 1, 4 do
				local a = i * math.pi / 2 + t * 4
				local off = (UP * math.cos(a) + v:Cross(UP) * math.sin(a))
				spikes[i].CFrame = CFrame.lookAt(tip + off * 1.4, tip + off * 3) * CFrame.Angles(-math.pi / 2, 0, 0)
			end
			return true
		end, 3.3)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				tail(ps, item)
			end, "gliptodonte")
		end,
	}
end
