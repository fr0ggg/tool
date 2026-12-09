-- ATOLLO (stella I, aura): la laguna calma che ti cura resta. In piu' attorno al nemico spunta dal mare
-- un anello di dune di sabbia con una palma, e dentro si allarga una laguna turchese. Dalla palma cade una
-- noce di cocco, "TOC!", poi la laguna si svuota in un gorgo e rispruzza fuori come un geyser: "SPLASH!".
-- Ogni colpo a segno ti rimette in forze come un bagno al mare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRUNK = Color3.fromRGB(140, 95, 55)
	local LEAF = Color3.fromRGB(60, 170, 70)
	local NUT = Color3.fromRGB(110, 70, 35)

	local function island(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local sea = item.colors[1] or Color3.fromRGB(60, 210, 200)
		local sand = item.colors[2] or Color3.fromRGB(235, 210, 150)
		local c = G.fxColor(item.fx, sea)
		local d0 = S.dir(u, ps.aim)
		local st = {}
		local parts = {}
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
			local R = 5 * sz
			st.P = P
			S.warn(P, R, 1.1, c)
			S.say(P + UP * 6, "LAGUNA BLU!", sea, 1)
			-- l'anello di dune che sale dal mare
			local dunes = {}
			for i = 1, 8 do
				local a = (i / 8) * math.pi * 2
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				dunes[i] = { p = S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3) * sz, color = sand, mat = "Sand", life = 3.2 }), q = q }
				parts[#parts + 1] = dunes[i].p
			end
			local lagoon = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2 * R, 2 * R), color = sea, transp = 0.35, mat = "Glass", life = 3.2 })
			parts[#parts + 1] = lagoon
			local base = dunes[1].q
			local trunk = S.part({ size = Vector3.new(0.6, 5 * sz, 0.6), color = TRUNK, mat = "Wood", life = 3.2 })
			local leaves = {}
			for i = 1, 3 do
				leaves[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.8, 3.2 * sz), color = LEAF, mat = "Grass", life = 3.2 })
				parts[#parts + 1] = leaves[i]
			end
			parts[#parts + 1] = trunk
			local nut = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1) * sz, color = NUT, life = 3.2 })
			st.lv = 0
			st.sink = 0
			S.loop(function(dt, t)
				if not lagoon.Parent then
					return false
				end
				local rise = math.min(1, t / 0.4) - st.sink
				for i = 1, 8 do
					dunes[i].p.CFrame = CFrame.new(dunes[i].q + UP * (rise * 0.6 - 0.6))
				end
				local wob = math.sin(t * 6) * 0.05
				lagoon.CFrame = CFrame.new(P + UP * (0.12 + rise * 0.1)) * CFrame.Angles(0, t * 0.6, math.pi / 2 + wob)
				local top = base + UP * (rise * 5 * sz)
				trunk.CFrame = CFrame.new(base + UP * (rise * 2.5 * sz)) * CFrame.Angles(0, 0, 0.12)
				for i = 1, 3 do
					leaves[i].CFrame = CFrame.new(top) * CFrame.Angles(0, (i / 3) * math.pi * 2 + math.sin(t * 3) * 0.1, 0) * CFrame.new(0, 0, -1.5 * sz) * CFrame.Angles(-0.4, 0, 0)
				end
				if not st.drop and nut.Parent then
					nut.CFrame = CFrame.new(top + UP * -0.6)
				end
				return t < 3.1
			end, 3.2)
			-- la noce di cocco cade al centro
			G.after(0.75, function()
				if not (u.alive and nut.Parent) then
					return
				end
				st.drop = true
				S.fly(nut, nut.Position, P + UP * 1, 0.4, 2, function()
					S.show("label", P + UP * 5, { tx = "TOC!", c = sand, size = 1 })
					S.fx("pop", { c = NUT, pos = P + UP, r = 2 })
					local n = S.hit(u, P, R * 0.7, 4 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = bag })
					if n > 0 then
						G.heal(u, 4, u)
					end
					S.fade(nut, 0.3)
				end, 3)
			end, "atollo cocco")
			-- la laguna si svuota in un gorgo...
			G.after(1.5, function()
				if not (u.alive and lagoon.Parent) then
					return
				end
				S.warn(P, R, 0.8, Color3.fromRGB(240, 255, 255))
				S.say(P + UP * 4, "GLU GLU...", c, 0.8)
				S.fx("vortex", { c = c, pos = P, r = R, time = 0.8 })
				S.anim(0.8, function(a)
					if lagoon.Parent then
						lagoon.Size = Vector3.new(0.3, 2 * R * (1 - a * 0.8), 2 * R * (1 - a * 0.8))
					end
				end)
			end, "atollo gorgo")
			-- ...e risputa tutto fuori
			G.after(2.35, function()
				if not u.alive then
					return
				end
				st.sink = 1
				S.show("label", P + UP * 7, { tx = "SPLASH!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = R })
				S.show("ring", P, { r = R + 1, c = sea })
				local n = S.hit(u, P, R, 7 * k, { knock = 12, up = 16, fx = item.fx, bag = bag })
				if n > 0 then
					G.heal(u, 6, u)
					S.say(u.model, "AAAH, CHE BAGNO!", sea, 0.9)
				end
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.6)
					end
				end
			end, "atollo splash")
		end, "atollo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			island(ps, item)
		end,
	}
end
