-- OMBRELLO (stella C, potere): lo scudo frontale normale resta, ma diventa un vero ombrello che si
-- apre davanti a te con un "FLAP!" e gira come una girandola. "SPRUZZ...": davanti si accende il
-- cerchio e l'ombrello che gira a tutta velocita' scrolla via l'acqua in un ventaglio di gocce che
-- respinge i nemici. Poi "SU!": l'ombrello scatta sopra la testa, una folata ti solleva e scendi
-- piano come col paracadute; dal bordo cadono goccioloni (ognuno col suo cerchietto) sul nemico
-- piu' vicino. Quando tocchi terra l'ombrello si chiude di colpo: "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIN = Color3.fromRGB(120, 190, 255)

	local function umbrella(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(40, 70, 200)
		local c2 = item.colors[2] or Color3.fromRGB(25, 25, 35)
		local wet = G.fxColor(item.fx, RAIN)
		local R = 3.2 * math.clamp(item.size or 1, 0.8, 1.6)

		-- lo scudo normale para ancora davanti: nascondo solo il suo modello (lo sostituisce il nostro)
		local sh = u.shield
		if sh and sh.mode == "front" and sh.part then
			for _, d in ipairs(sh.part:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Transparency = 1
				end
			end
		end

		-- l'ombrello: telo (disco), 6 stecche, puntale e manico
		local cloth = S.part({ size = Vector3.new(0.35, 1, 1), shape = "Cylinder", color = c1, mat = "Fabric", life = 8 })
		local tip = S.part({ size = Vector3.new(0.45, 0.45, 0.45), shape = "Ball", color = c2, mat = "Metal", life = 8 })
		local handle = S.part({ size = Vector3.new(0.25, 2.8, 0.25), color = c2, mat = "Wood", life = 8 })
		local ribs = {}
		for i = 1, 6 do
			ribs[i] = S.part({ size = Vector3.new(0.12, 0.12, 1), color = (i % 2 == 0) and c2 or wet, neon = i % 2 == 1, life = 8 })
		end
		local st = { mode = "front", open = 0, spin = 0, speed = 3, swing = 0 }
		local all = { cloth, tip, handle, ribs[1], ribs[2], ribs[3], ribs[4], ribs[5], ribs[6] }

		local function frame()
			local look = u.root.CFrame.LookVector
			look = Vector3.new(look.X, 0, look.Z)
			if look.Magnitude < 0.01 then
				look = Vector3.new(0, 0, -1)
			end
			look = look.Unit
			local front = CFrame.lookAt(u.root.Position + look * 2.6, u.root.Position + look * 4) * CFrame.Angles(-math.pi / 2, 0, 0)
			local over = CFrame.lookAt(u.root.Position + UP * 3.4, u.root.Position + UP * 3.4 + look) * CFrame.Angles(0, 0, math.sin(G.now() * 3) * 0.12)
			return front:Lerp(over, st.swing)
		end

		S.loop(function(dt)
			if not (u.alive and u.root and cloth.Parent) then
				for i = 1, #all do
					S.remove(all[i])
				end
				return false
			end
			st.spin = st.spin + dt * st.speed
			local cf = frame()
			local o = math.max(0.12, st.open)
			local r = R * o
			cloth.Size = Vector3.new(0.35, r * 2, r * 2)
			cloth.CFrame = cf * CFrame.new(0, 0.9 - 0.6 * o, 0) * CFrame.Angles(0, 0, math.pi / 2)
			tip.CFrame = cf * CFrame.new(0, 1.3 - 0.5 * o, 0)
			handle.CFrame = cf * CFrame.new(0, -0.6, 0)
			for i = 1, 6 do
				local a = st.spin + (i / 6) * math.pi * 2
				ribs[i].Size = Vector3.new(0.12, 0.12, r)
				ribs[i].CFrame = cf * CFrame.new(0, 0.75 - 0.6 * o, 0) * CFrame.Angles(0, a, 0) * CFrame.Angles(-0.25 * o, 0, 0) * CFrame.new(0, 0, -r / 2)
			end
			return st.mode ~= "done"
		end, 9)

		local function gust(a)
			if st.mode ~= "done" then
				st.open = a
			end
		end
		S.anim(0.45, function(a)
			gust(S.ease.back(a))
		end)
		S.say(u.model, "FLAP!", c1, 0.6)

		S.seq({
			-- 1) spruzzo a ventaglio davanti
			{ 1.0, function()
				if u.alive and u.root then
					S.say(u.model, "SPRUZZ...", wet, 0.7)
					S.warn(S.ground(u.root.Position + u.root.CFrame.LookVector * 7), 6.5, 0.8, wet)
					st.speed = 18
				end
			end },
			{ 1.8, function()
				if not (u.alive and u.root) then
					return
				end
				local look = S.dir(u)
				local from = u.root.Position + look * 2
				S.fx("cone", { c = wet, dir = look, from = from, range = 13 })
				S.show("props", from + UP, { mode = "ball", c = wet, n = 14, size = 0.4 })
				S.cone(u, from, look, 13, 75, 7 * k, { knock = 70, fx = item.fx, bag = bag })
				st.speed = 4
			end },
			-- 2) sopra la testa e su, come un paracadute
			{ 3.0, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "SU!", c1, 0.6)
				S.show("smoke", S.ground(G.pos(u)), { c = Color3.fromRGB(230, 240, 255), n = 8 })
				S.anim(0.35, function(a)
					st.swing = S.ease.out(a)
				end)
				G.motion(u, "impulse", UP * 75)
				G.after(0.35, function()
					if u.alive then
						G.motion(u, "glide", 3.2)
					end
				end, "ombrello plana")
				-- goccioloni dal bordo sul nemico piu' vicino (cerchietto 0,6 s prima)
				for n = 0, 3 do
					G.after(0.5 + n * 0.75, function()
						if not (u.alive and u.root and cloth.Parent) then
							return
						end
						local e = S.enemy(u, 34)
						if not e then
							return
						end
						local spot = S.ground(G.pos(e))
						S.warn(spot, 2.8, 0.6, wet)
						G.after(0.35, function()
							if not (u.alive and cloth.Parent) then
								return
							end
							local drop = S.part({ size = Vector3.new(0.9, 1.3, 0.9), shape = "Ball", color = wet, mat = "Glass", transp = 0.25, life = 1 })
							S.fly(drop, cloth.Position, spot + UP * 0.5, 0.25, 0, function()
								S.remove(drop)
								S.fx("pop", { pos = spot, r = 2.5, c = wet })
								S.say(spot + UP * 2, "PLIC!", wet, 0.5)
								if u.alive then
									S.hit(u, spot, 2.8, 4 * k, { knock = 15, slow = 1, fx = item.fx, bag = bag })
								end
							end)
						end, "goccia")
					end, "goccia")
				end
			end },
			-- 3) a terra: l'ombrello si chiude di colpo
			{ 6.6, function()
				if not (u.alive and cloth.Parent) then
					return
				end
				S.say(u.model, "TAC!", c2, 0.6)
				S.show("ring", S.ground(G.pos(u)), { c = wet, r = 4, n = 1 })
				S.anim(0.25, function(a)
					gust(1 - a)
				end, function()
					st.mode = "done"
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.3)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			umbrella(ps, item)
		end,
	}
end
