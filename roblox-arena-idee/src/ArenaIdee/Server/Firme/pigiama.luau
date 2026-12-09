-- PIGIAMA (stella D, aura): ti spunta in testa un berretto da notte a punta col pompon e fai uno
-- SBADIGLIO contagioso ("UAAAH..."): un anello lilla si allarga e chi ci sta dentro si addormenta di colpo,
-- con un cuscino che gli spunta sotto la testa. Poi tiri fuori un pennarello: vola da ogni dormiglione e
-- gli disegna due baffoni neri ("SCRIBBLE!") che restano li' finche' non si sveglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 160, 255)
	local CAP = Color3.fromRGB(120, 170, 255)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local INK = Color3.fromRGB(20, 20, 25)

	local function nap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LILAC)
		local R = 15 * math.clamp(item.size or 1, 0.8, 1.4)
		-- il berretto a punta (un cuneo lungo) col pompon che dondola
		local cap = S.part({ shape = "Wedge", size = Vector3.new(1.3, 2.4, 1.3), color = item.colors[1] or CAP, mat = "Fabric", life = 4.2 })
		local pom = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, mat = "Fabric", life = 4.2 })
		S.loop(function(dt, t)
			if not (u.alive and u.root and cap.Parent) then
				S.remove(cap)
				S.remove(pom)
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 3.3, 0) * CFrame.Angles(0, 0, math.rad(25 + math.sin(t * 3) * 8))
			cap.CFrame = cf
			pom.CFrame = cf * CFrame.new(0, 1.2, -0.6)
			return true
		end, 4.2)
		local p0 = S.ground(G.pos(u))
		S.say(u.model, "UAAAH...", c, 1)
		S.show("glyphs", u, { tx = "Zz", c = c, n = 6 })
		S.warn(p0, R, 0.8, c)
		local sleepers = {}
		S.seq({
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				local p = S.ground(G.pos(u))
				S.show("ring", p + UP, { c = c, r = R })
				local _, list = S.hit(u, p, R, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, math.min(#list, 4) do
					local t = list[i].u
					sleepers[#sleepers + 1] = t
					S.status(t, "sleep", 2.6, 1, u)
					local pillow = S.part({ size = Vector3.new(2.4, 0.7, 1.6), color = WHITE, mat = "Fabric", life = 2.6,
						cf = CFrame.new(S.ground(G.pos(t)) + UP * 0.35) })
					S.grow(pillow, 0.2, 1, 0.3)
					S.say(G.pos(t) + UP * 3, "ZZZ...", c, 1.6)
				end
			end },
			{ 1.3, function()
				if not (u.alive and u.root) then
					return
				end
				for i = 1, #sleepers do
					local t = sleepers[i]
					local pen = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.3, 0.3), color = INK, life = 1 })
					S.fly(pen, u.root.Position + UP * 2, G.pos(t) + UP * 2.5, 0.55, 3, function()
						S.remove(pen)
						if not (t.alive and u.alive) then
							return
						end
						S.show("label", G.pos(t) + UP * 4, { tx = "SCRIBBLE!", c = INK })
						S.hitOne(u, t, 4 * k, { knock = 0, fx = item.fx, bag = bag })
						-- i baffoni: due cunei neri sotto il naso che lo seguono
						local mus = {}
						for j = 1, 2 do
							mus[j] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.35, 1.1), color = INK, life = 2.2 })
						end
						S.loop(function()
							if not (t.alive and mus[1].Parent) then
								return false
							end
							local tp = G.pos(t) + UP * 1.3
							for j = 1, 2 do
								local s = (j == 1) and 1 or -1
								mus[j].CFrame = CFrame.new(tp) * CFrame.Angles(0, s * math.pi / 2, 0) * CFrame.new(0, 0, -0.55) * CFrame.Angles(math.rad(-20), 0, 0)
							end
							return true
						end, 2.2)
					end)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			nap(ps, item)
		end,
	}
end
