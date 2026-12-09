-- BUSSOLA (stella F, potere): il salto in avanti di sempre resta. Dove arrivi si apre per terra una
-- grande rosa dei venti dorata e l'ago rosso gira come impazzito... finche' si ferma puntato sul nemico:
-- "TROVATO!" (una scia di puntini fino a lui e il cerchio d'avviso). L'ago si stacca e parte come una
-- freccia: lo trafigge e lo lascia senza orientamento ("DOV'E' IL NORD?"), poi torna al suo posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(215, 170, 80)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function rose(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local cB = item.colors[1] or GOLD
		local RED = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 40, 40))
		local center = S.ground(G.pos(u))
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(center + UP * 0.08) * FLAT, color = cB, mat = "Metal", transp = 0.2, life = 3.2 })
		-- i quattro raggi della rosa (le punte cardinali)
		local rays = {}
		for i = 1, 4 do
			rays[i] = S.part({ shape = "Wedge", size = Vector3.new(0.1, 1.2, 4), color = (i == 1) and RED or WHITE, life = 3.2 })
		end
		S.anim(0.35, function(a)
			if disc.Parent then
				disc.Size = Vector3.new(0.15, 1 + 10 * S.ease.back(a), 1 + 10 * S.ease.back(a))
			end
			for i = 1, 4 do
				local ang = (i - 1) * math.pi / 2
				local p = center + Vector3.new(math.sin(ang), 0, math.cos(ang)) * (3.2 * a) + UP * 0.2
				rays[i].CFrame = CFrame.lookAt(p, p + Vector3.new(math.sin(ang), 0, math.cos(ang))) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		-- l'ago che gira impazzito
		local needle = S.part({ size = Vector3.new(0.5, 0.4, 5), color = RED, neon = true, life = 3.2 })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.4, 1.2), color = WHITE, life = 3.2 })
		local st = { pos = center + UP * 2.5, yaw = 0, free = false }
		S.loop(function(dt, t)
			if not needle.Parent then
				return false
			end
			if not st.free then
				st.yaw = st.yaw + dt * (14 - math.min(12, t * 12))
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.yaw, 0)
			needle.CFrame = cf
			tip.CFrame = cf * CFrame.new(0, 0, -3.1) * CFrame.Angles(0, math.pi, 0)
			return true
		end, 3.2)
		S.say(center + UP * 5, "NORD... SUD... EST...", cB, 0.9)
		local e, lock
		S.seq({
			{ 0.9, function()
				e = S.enemy(u, 45)
				if not (e and u.alive) then
					return
				end
				lock = S.ground(G.pos(e))
				local d = G.flatDir(center, lock)
				st.yaw = math.atan2(-d.X, -d.Z)
				S.say(center + UP * 5, "TROVATO!", RED, 0.7)
				for i = 1, 6 do
					S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = RED, neon = true, life = 0.7, pos = center:Lerp(lock, i / 7) + UP * 2.5 })
				end
				S.warn(lock, 3, 0.7, RED)
			end },
			{ 1.6, function()
				if not (lock and u.alive and needle.Parent) then
					return
				end
				st.free = true
				local from = st.pos
				local to = lock + UP * 2.5
				local seen = {}
				local last = from
				S.anim(0.2, function(a)
					st.pos = from:Lerp(to, a)
					S.sweep(u, last, st.pos, 1.5, 8 * k, { knock = 18, fx = item.fx, bag = bag }, seen)
					last = st.pos
				end, function()
					S.hit(u, lock, 3, 8 * k, { knock = 18, fx = item.fx, bag = bag, skip = seen })
					S.show("label", lock + UP * 4, { tx = "ZING!", c = RED })
					local list = S.targets(u.team, lock, 3)
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2, 1, u)
						S.show("label", list[i].u, { tx = "DOV'E' IL NORD?", c = cB })
					end
					-- l'ago torna a casa girando
					S.anim(0.5, function(a)
						st.pos = to:Lerp(center + UP * 2.5, S.ease.inOut(a))
						st.yaw = st.yaw + 0.5
					end, function()
						S.fade(disc, 0.4)
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			rose(ps, item)
		end,
	}
end
