-- AQUILONE (stella E, arma): il vento normale resta. Al primo colpo e poi ogni quattro lanci l'aquilone:
-- vola radente davanti a te con la coda di fiocchi, e il filo luccica tra la tua mano e lui. Chi tocca il
-- filo resta impigliato ("IMPIGLIATO!", rallenta). Poi l'aquilone sale e arrivano le righe bianche del vento
-- (avviso sotto chi e' legato): "FIUUU!", la folata trascina via tutti quelli legati e li lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRING = Color3.fromRGB(255, 250, 220)
	local WIND = Color3.fromRGB(235, 245, 255)

	local function launch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(230, 60, 60)
		local c2 = item.colors[2] or Color3.fromRGB(250, 210, 60)
		local wc = G.fxColor(item.fx, WIND)
		local dir = S.dir(u, ps.aim)
		local len = 19 * math.clamp(item.size or 1, 0.8, 1.4)
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		local kite = S.part({ size = Vector3.new(2.2, 2.2, 0.15), color = c1, life = 3.2 })
		local line = S.part({ size = Vector3.new(0.1, 0.1, 1), color = STRING, neon = true, transp = 0.2, life = 3.2 })
		local bows = {}
		for i = 1, 3 do
			bows[i] = S.part({ size = Vector3.new(0.5, 0.25, 0.25), color = (i % 2 == 1) and c2 or c1, life = 3.2 })
		end
		local st = { kp = G.pos(u) + UP, phase = "skim" }
		local tangled, list0 = {}, {}
		S.say(u.model, "VAI, AQUILONE!", c1, 0.8)
		S.loop(function(dt, t)
			if not (u.alive and u.root and kite.Parent) or t > 3 then
				return false
			end
			local hand = G.pos(u) + UP * 0.8 + dir * 0.8
			local goal
			if st.phase == "skim" then
				goal = G.pos(u) + dir * len * math.min(1, t / 0.6) + UP * (0.2 + math.sin(t * 6) * 0.4)
			else
				goal = st.kp + (dir * 10 + UP * 14) * dt
			end
			st.kp = goal
			kite.CFrame = CFrame.lookAt(goal, goal + dir) * CFrame.Angles(0, 0, math.pi / 4 + math.sin(t * 5) * 0.2)
			for i = 1, 3 do
				bows[i].CFrame = CFrame.new(goal - dir * (0.9 * i) - UP * (1 + 0.7 * i) + Vector3.new(0, math.sin(t * 8 + i) * 0.3, 0))
			end
			local mid = (hand + goal) / 2
			line.Size = Vector3.new(0.1, 0.1, (goal - hand).Magnitude)
			line.CFrame = CFrame.lookAt(mid, goal)
			-- chi tocca il filo resta impigliato
			if st.phase == "skim" and t > 0.15 then
				local near = G.targets(u.team, mid, (goal - hand).Magnitude / 2 + 4)
				for i = 1, #near do
					local e = near[i].u
					if not tangled[e] and G.hitDist(e, hand, goal) <= 1.6 + (e.radius or 1) then
						tangled[e] = true
						list0[#list0 + 1] = e
						S.status(e, "slow", 1.6, 0.4, u)
						S.say(e.model or G.pos(e), "IMPIGLIATO!", STRING, 1)
					end
				end
			end
			return true
		end, 3.2)
		S.seq({
			{ 1.0, function()
				st.phase = "rise"
				if not u.alive then
					return
				end
				-- le righe del vento: avviso sotto chi e' legato
				for i = 1, #list0 do
					if list0[i].alive then
						S.warn(S.ground(G.pos(list0[i])), 3, 0.65, wc)
					end
				end
				for i = 1, 4 do
					local streak = S.part({ size = Vector3.new(0.12, 0.12, 4), color = wc, neon = true, transp = 0.3, life = 0.8 })
					local p0 = G.pos(u) - dir * 4 + Vector3.new((i - 2.5) * 2.5 * dir.Z, i * 0.8, (i - 2.5) * -2.5 * dir.X)
					S.fly(streak, p0, p0 + dir * (len + 6), 0.7, 0, function()
						S.remove(streak)
					end)
				end
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + dir * (len * 0.5) + UP * 4, { tx = "FIUUU!", c = wc })
				S.fx("force", { c = wc, mode = "wind", pos = G.pos(u) + dir * (len * 0.5), r = len * 0.6, time = 0.6 })
				for i = 1, #list0 do
					local e = list0[i]
					if e.alive then
						S.hitOne(u, e, 7 * k, { knock = 55, up = 30, fx = item.fx, bag = w })
						S.anim(0.5, function(a, dt)
							if e.alive then
								G.pull(e, dir * 30 * dt)
							end
						end)
					end
				end
			end },
			{ 2.4, function()
				S.fade(line, 0.4)
				for i = 1, 3 do
					S.fade(bows[i], 0.4)
				end
				S.fade(kite, 0.4)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return launch(ps, item, w)
		end,
	}
end
