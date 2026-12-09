-- ALI DI VENTO (stella M, buff): il vento ti mette le ali e voli e corri come sempre. In piu' sbatti le
-- ali, "FLAP! FLAP!", e la folata arriva fino a un RAMO D'ACERO sospeso sopra il nemico: "FRUSH!", il ramo
-- trema e lascia cadere i suoi ELICOTTERINI, i semi con l'aletta che scendono girando. Quattro atterrano
-- attorno a lui, "TOC!", ognuno nel suo cerchietto; l'ultimo, enorme, gli cade in testa e continua a
-- girare: il nemico gira come una trottola, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local LEAF = Color3.fromRGB(220, 120, 40)
	local SEED = Color3.fromRGB(150, 110, 60)
	local WING = Color3.fromRGB(210, 190, 120)

	local function samara(scale, life)
		return {
			seed = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * scale, color = SEED, life = life }),
			wing = S.part({ size = Vector3.new(0.15, 0.7, 2.6) * scale, color = WING, mat = "Fabric", transp = 0.15, life = life }),
			scale = scale,
		}
	end

	local function place(s, pos, ang)
		local cf = CFrame.new(pos) * CFrame.Angles(0, ang, 0)
		s.seed.CFrame = cf
		s.wing.CFrame = cf * CFrame.new(0, 0.2 * s.scale, 1.5 * s.scale) * CFrame.Angles(0.25, 0, 0)
	end

	local function gust(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or Color3.fromRGB(170, 220, 255)
		local c = G.fxColor(item.fx, cW)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 60)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local L = 2.9
			local top = P + UP * 15
			S.say(u.model, "FLAP! FLAP!", cW, 0.7)
			S.show("ring", G.pos(u), { c = cW, r = 6, n = 2 })
			S.show("beamto", u, { c = cW, from = G.pos(u) + UP * 2, r = 1 })
			-- il ramo d'acero sopra il nemico
			local branch = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = BARK, mat = "Wood", life = L, cf = CFrame.new(top) })
			local leaves = {
				S.part({ size = Vector3.new(2.2, 0.2, 2.2), color = LEAF, life = L, cf = CFrame.new(top + Vector3.new(2.6, 0.4, 0)) }),
				S.part({ size = Vector3.new(2, 0.2, 2), color = LEAF, life = L, cf = CFrame.new(top + Vector3.new(-2.4, 0.5, 0.5)) * CFrame.Angles(0, 0.7, 0) }),
			}
			S.anim(0.8, function(a)
				local wob = math.sin(a * 40) * 0.15 * a
				branch.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, wob)
			end)
			G.after(0.5, function()
				S.show("label", top + UP * 2, { tx = "FRUSH!", c = LEAF, size = 1 })
			end, "acero frush")
			-- quattro elicotterini attorno + uno gigante sulla testa
			local spots = {}
			for i = 1, 4 do
				local a = i * math.pi / 2 + 0.4
				spots[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.6)
				S.warn(spots[i], 2.2, 1.1 + i * 0.15, c)
			end
			S.warn(P, 3.5, 2.0, c)
			for i = 1, 5 do
				local big = (i == 5)
				local s = samara(big and 2.2 or 1, L)
				local to = big and (P + UP * 4.5) or (spots[i] + UP * 0.5)
				local from = top + Vector3.new(math.random(-2, 2), -0.5, math.random(-2, 2))
				local t0 = big and 0.9 or (0.6 + i * 0.12)
				place(s, from, 0)
				S.seq({ { t0, function()
					S.anim(big and 1.0 or 0.45 + 0.03 * i, function(a)
						place(s, from:Lerp(to, a) + Vector3.new(math.sin(a * 9) * 0.6, 0, 0), a * 22)
					end, function()
						if not u.alive then
							return
						end
						if big then
							S.show("label", P + UP * 8, { tx = "TOC! FRRRR...", c = SEED, size = 1.3 })
							local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 10, up = 8, fx = item.fx, bag = bag })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.4, 1, u)
								S.show("glyphs", list[j].u, { tx = "@", c = WING, n = 4, mode = "spin" })
							end
							S.anim(0.6, function(a)
								place(s, to + UP * 0.3, 22 + a * 18)
							end, function()
								S.fade(s.seed, 0.25)
								S.fade(s.wing, 0.25)
							end)
							return
						end
						S.show("label", to + UP * 3, { tx = "TOC!", c = SEED, size = 0.7 })
						S.hit(u, spots[i], 2.2, 3 * k, { knock = 8, fx = item.fx, bag = bag })
						S.fade(s.seed, 0.4)
						S.fade(s.wing, 0.4)
					end)
				end } })
			end
			G.after(2.3, function()
				S.fade(branch, 0.4)
				S.fade(leaves[1], 0.4)
				S.fade(leaves[2], 0.4)
			end, "acero fine")
		end, "ali di vento")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			gust(ps, item)
		end,
	}
end
