-- BACIO (stella C, arma): i bacetti normali restano. Al primo lancio e poi ogni 3, il CUORE GIGANTE: un
-- grosso cuore rosa si gonfia davanti a te ("MUAH!"), batte due volte e poi vola dondolando sul nemico
-- (cerchio rosa sotto di lui). Chi lo prende resta incantato: cuoricini che gli girano attorno, "CHE
-- CARINO!" e per un po' non attacca. E combatte per te: dal suo petto partono tre onde di cuori ("AMORE A
-- ONDATE!") che spingono via i suoi compagni vicini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 180)
	local LIGHT = Color3.fromRGB(255, 190, 220)

	-- un cuore fatto con due palle e un rombo
	local function makeHeart(sz, c)
		return {
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = c, neon = true, life = 2.5 }),
			S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = c, neon = true, life = 2.5 }),
			S.part({ size = Vector3.new(1.3, 1.3, 1) * sz, color = c, neon = true, life = 2.5 }),
		}
	end
	local function placeHeart(h, p, face, s)
		local cf = CFrame.lookAt(p, p + face)
		h[1].CFrame = cf * CFrame.new(-0.45 * s, 0.35 * s, 0)
		h[2].CFrame = cf * CFrame.new(0.45 * s, 0.35 * s, 0)
		h[3].CFrame = cf * CFrame.new(0, -0.25 * s, 0) * CFrame.Angles(0, 0, math.pi / 4)
		for i = 1, 3 do
			h[i].Size = (i == 3 and Vector3.new(1.3, 1.3, 1) or Vector3.new(1.3, 1.3, 1.3)) * s
		end
	end

	local function bigHeart(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or PINK)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local dir = S.dir(u, ps.aim)
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 35), 12)
		local land = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
		local face = G.flatDir(G.pos(u), land)
		local heart = makeHeart(sz, c)
		S.say(u.model, "MUAH!", c, 0.7)
		S.warn(land, 3.2, 1.2, c)
		-- 1) si gonfia e batte due volte
		local start = u.root.Position + UP * 2 + face * 2
		S.anim(0.5, function(a)
			if heart[1].Parent then
				local s = sz * (0.4 + 0.6 * a) * (1 + 0.15 * math.abs(math.sin(a * math.pi * 2)))
				placeHeart(heart, start, face, s)
			end
		end)
		-- 2) vola dondolando
		S.seq({
			{ 0.5, function()
				local side = Vector3.new(-face.Z, 0, face.X)
				S.anim(0.7, function(a)
					if heart[1].Parent then
						local p = start:Lerp(land + UP * 2, a) + side * math.sin(a * math.pi * 3) * 1.2 + UP * (2 * math.sin(a * math.pi))
						placeHeart(heart, p, face, sz)
					end
				end, function()
					for i = 1, 3 do
						S.remove(heart[i])
					end
					if not u.alive then
						return
					end
					S.fx("pop", { pos = land + UP * 2, r = 3, c = c })
					S.show("confetti", land + UP * 2, { c = c, c2 = LIGHT, n = 20 })
					local list = G.targets(u.team, land, 3.2)
					S.hit(u, land, 3.2, 6 * k, { knock = 5, fx = item.fx, bag = w })
					local t = list[1] and list[1].u
					if not t then
						return
					end
					-- 3) incantato: combatte per te
					S.status(t, "charm", 2.5, 1, u)
					S.show("label", t, { tx = "CHE CARINO!", c = c })
					S.show("glyphs", t, { tx = "<3", c = c, n = 5, mode = "orbit", dur = 2.5 })
					for n = 1, 3 do
						local at
						S.seq({
							{ n * 0.8 - 0.5, function()
								if t.alive then
									at = G.pos(t)
									S.warn(S.ground(at), 6, 0.5, LIGHT)
								end
							end },
							{ n * 0.8, function()
								if not (at and t.alive and u.alive) then
									return
								end
								S.show("ring", at, { c = c, n = 2, r = 6 })
								S.say(at + UP * 2, "AMORE A ONDATE!", c, 0.6)
								S.hit(u, at, 6, 4 * k, { knock = 30, skip = { [t] = true }, fx = item.fx, bag = w })
							end },
						})
					end
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return bigHeart(ps, item, w)
		end,
	}
end
