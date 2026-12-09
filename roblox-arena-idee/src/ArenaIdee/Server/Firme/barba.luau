-- BARBA (stella G, potere): lo scudo di barba foltissima resta. In piu' tra i peli della barba spunta un nido
-- con tre uccellini arrabbiati ("CIP CIP!"): uno dopo l'altro escono, salgono in alto sopra il nemico e si
-- buttano in picchiata, ognuno sul suo cerchio, beccando forte ("TOC!"). Alla fine tornano a rintanarsi
-- nel nido tra la barba e si addormentano: "...ZZZ".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TWIG = Color3.fromRGB(130, 90, 50)
	local BEAK = Color3.fromRGB(255, 170, 40)
	local BIRDS = { Color3.fromRGB(90, 160, 255), Color3.fromRGB(255, 110, 110), Color3.fromRGB(120, 210, 110) }

	local function nest(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local hair = item.colors[1] or Color3.fromRGB(220, 220, 220)
		local c = G.fxColor(item.fx, BEAK)
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.8, 1.8), color = TWIG, mat = "Wood", life = 3.4 })
		local fluff = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.2, 2.2), color = hair, mat = "Fabric", life = 3.4 })
		local function nestPos()
			if u.alive and u.root then
				return (u.root.CFrame * CFrame.new(0, -0.2, -1.4)).Position
			end
			return bowl.Position
		end
		local birds = {}
		for i = 1, 3 do
			birds[i] = {
				body = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.8, 1.1), color = item.colors[2] or BIRDS[i], life = 3.4 }),
				beak = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.3, 0.5), color = BEAK, life = 3.4 }),
				free = false,
				pos = Vector3.new(),
				look = Vector3.new(0, 0, -1),
			}
		end
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			local np = nestPos()
			bowl.CFrame = CFrame.new(np) * CFrame.Angles(0, 0, math.rad(90))
			fluff.CFrame = CFrame.new(np + UP * 0.6)
			for i = 1, 3 do
				local b = birds[i]
				if b.body.Parent then
					if not b.free then
						b.pos = np + UP * (0.5 + math.abs(math.sin(t * 6 + i)) * 0.3) + Vector3.new((i - 2) * 0.5, 0, 0)
					end
					local cf = CFrame.lookAt(b.pos, b.pos + b.look)
					b.body.CFrame = cf
					b.beak.CFrame = cf * CFrame.new(0, 0, -0.7) * CFrame.Angles(0, math.rad(180), 0)
				end
			end
			return t < 3.3
		end, 3.4)
		S.say(u.model, "CIP CIP!", c, 0.8)
		local foe = S.enemy(u, 45)
		for i = 1, 3 do
			local b = birds[i]
			local t0 = 0.25 + (i - 1) * 0.35
			local spot, top
			S.seq({
				-- sale in alto sopra il nemico; il cerchio si accende e resta fermo
				{ t0, function()
					if not (u.alive and b.body.Parent) then
						return
					end
					local tgt = (foe and foe.alive) and G.pos(foe) or (G.pos(u) + S.dir(u, ps.aim) * 14)
					spot = S.ground(tgt + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2)
					top = spot + UP * 9
					S.warn(spot, 3, 0.75, c)
					S.say(b.body, "CIP!", BIRDS[i], 0.4)
					b.free = true
					local from = b.pos
					S.anim(0.6, function(a)
						b.pos = from:Lerp(top, S.ease.out(a)) + UP * math.sin(a * math.pi) * 2
						b.look = G.flatDir(from, top) + UP * 0.2
					end)
				end },
				-- picchiata e becco
				{ t0 + 0.6, function()
					if not (spot and u.alive and b.body.Parent) then
						return
					end
					local dd = G.flatDir(nestPos(), spot)
					S.anim(0.15, function(a)
						b.pos = top:Lerp(spot + UP * 1, a)
						b.look = dd * 0.6 - UP
					end, function()
						if not u.alive then
							return
						end
						S.show("label", spot + UP * 3.5, { tx = "TOC!", c = BIRDS[i], size = 0.9 })
						S.fx("pop", { c = BIRDS[i], pos = spot + UP, r = 2 })
						S.hit(u, spot, 3, 5 * k, { knock = 10, stun = 0.25, fx = item.fx, bag = bag })
					end)
				end },
				-- torna nel nido
				{ t0 + 0.95, function()
					if not b.body.Parent then
						return
					end
					local from = b.pos
					S.anim(0.6, function(a)
						local np = nestPos()
						b.pos = from:Lerp(np + UP * 0.6, a) + UP * math.sin(a * math.pi) * 3
						b.look = G.flatDir(from, np) + UP * 0.1
					end, function()
						b.free = false
					end)
				end },
			})
		end
		S.seq({ { 2.7, function()
			if u.alive and bowl.Parent then
				S.say(u.model, "...ZZZ", hair, 0.7)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			nest(ps, item)
		end,
	}
end
