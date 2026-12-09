-- ORANGO (stella G, move): ti appendi alle liane e voli lontano come sempre, ma appena atterri ti
-- crescono i cuscinetti delle guance e sotto il mento si gonfia una grossa sacca arancione ("MMMMH...")
-- mentre a terra si accende il ventaglio del richiamo. Poi il RICHIAMO LUNGO: "UUUOOO-OOOH!", tre onde
-- di suono partono una dopo l'altra e spingono via chi e' nel ventaglio. Dagli alberi piovono foglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(205, 100, 35)
	local LEAF = Color3.fromRGB(70, 160, 60)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local fur = item.colors[1] or FUR
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 90))
		local RANGE, DEG = 22, 70
		-- la sacca della gola e i cuscinetti delle guance seguono la testa
		local sac = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = fur, mat = "Fabric", life = 2.6 })
		local cheeks = {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.4, 0.4), color = Color3.fromRGB(120, 70, 40), life = 2.6 })
		end
		local st = { r = 0.6 }
		S.loop(function()
			if not (sac.Parent and u.alive and u.root) then
				S.remove(sac)
				S.remove(cheeks[1])
				S.remove(cheeks[2])
				return false
			end
			local cf = u.root.CFrame
			sac.Size = Vector3.new(st.r, st.r, st.r)
			sac.CFrame = cf * CFrame.new(0, 0.6, -0.6 - st.r * 0.35)
			local w = 0.4 + st.r * 0.5
			for i = 1, 2 do
				cheeks[i].Size = Vector3.new(0.3, w, w)
				cheeks[i].CFrame = cf * CFrame.new((i == 1) and -1 or 1, 1.8, 0)
			end
			return true
		end, 2.7)
		local from, dir
		S.seq({
			-- si gonfia: avviso a ventaglio, fermo
			{ 0.6, function()
				if not u.alive then
					return
				end
				from = S.ground(G.pos(u))
				local e = S.enemy(u, 45)
				dir = e and G.flatDir(from, G.pos(e)) or S.dir(u, ps.aim)
				S.say(u.model, "MMMMH...", fur, 0.8)
				S.fx("cone", { c = c, dir = dir, from = from + UP * 0.2, range = RANGE })
				S.warn(from + dir * (RANGE * 0.55), RANGE * 0.45, 0.85, c)
				S.anim(0.8, function(a)
					st.r = 0.6 + 2.2 * S.ease.out(a)
				end)
			end },
			-- il richiamo: tre onde di suono
			{ 1.45, function()
				if not (u.alive and from) then
					return
				end
				S.show("label", G.pos(u) + UP * 5, { tx = "UUUOOO-OOOH!", c = fur, size = 1.2 })
				S.anim(0.25, function(a)
					st.r = 2.8 - 2.2 * a
				end)
				local cosA = math.cos(math.rad(DEG / 2))
				local half = math.tan(math.rad(DEG / 2))
				for i = 1, 3 do
					local seen = {}
					local bar = S.part({ size = Vector3.new(1, 2.5, 0.5), color = c, neon = true, transp = 0.4, life = 0.9 })
					G.after((i - 1) * 0.18, function()
						S.anim(0.6, function(a)
							local d = 2 + (RANGE - 2) * a
							if bar.Parent then
								bar.Size = Vector3.new(math.max(1, d * half * 2), 2.5, 0.5)
								bar.CFrame = S.face(from + dir * d + UP * 1.5, dir)
								bar.Transparency = 0.4 + 0.5 * a
							end
							local list = S.targets(u.team, from, RANGE)
							for j = 1, #list do
								local v = list[j].u
								local off = G.pos(v) - from
								local fl = Vector3.new(off.X, 0, off.Z)
								if not seen[v] and fl.Magnitude <= d + 1.5 and (fl.Magnitude < 2 or fl.Unit:Dot(dir) >= cosA) then
									seen[v] = true
									S.hitOne(u, v, 4 * k, { knock = 18 + i * 8, up = (i == 3) and 20 or 6, fx = item.fx, bag = bag })
								end
							end
						end, function()
							S.remove(bar)
						end)
					end, "orango")
				end
			end },
			-- piovono foglie sul ventaglio
			{ 2.1, function()
				if from then
					local mid = from + dir * (RANGE * 0.6)
					S.show("props", mid + UP * 8, { mode = "wedge", c = LEAF, c2 = item.colors[2] or LEAF, n = 12, r = 8, size = 0.5 })
					S.say(mid + UP * 3, "FRUSH FRUSH", LEAF, 0.8)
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
