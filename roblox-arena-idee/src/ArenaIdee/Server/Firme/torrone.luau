-- TORRONE (stella H, lancio): la stecca di torrone vola e si pianta in piedi addosso al nemico (cerchio
-- d'avviso): "TUNK!". Poi arriva saltellando un dentone bianco che ha voglia di dolce ("GNAM?") e lo
-- morde... ma il torrone e' troppo duro: "CRAC... AHIA!". La stecca va in pezzi e mandorle e schegge
-- schizzano tutto attorno stordendo chi c'e' vicino; il dentone se ne va scheggiato: "UN DENTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NOUGAT = Color3.fromRGB(240, 228, 200)
	local ALMOND = Color3.fromRGB(170, 120, 70)
	local TOOTH = Color3.fromRGB(252, 252, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local cn = item.colors[1] or NOUGAT
			local ca = item.colors[2] or ALMOND
			local c = G.fxColor(item.fx, ca)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local BH = 5 * s
			local bar = S.part({ size = Vector3.new(2.4 * s, BH, 1.1 * s), color = cn, life = 3.2 })
			local nuts = {}
			for i = 1, 3 do
				nuts[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.5, 0.5) * s, color = ca, life = 3.2 })
			end
			local function put(cf)
				if bar.Parent then
					bar.CFrame = cf
					for i = 1, 3 do
						nuts[i].CFrame = cf * CFrame.new((i - 2) * 0.6 * s, (i - 2) * 1.3 * s, -0.55 * s)
					end
				end
			end
			S.say(u.model, "DURO COME UN SASSO!", cn, 0.8)
			put(S.face(G.pos(u) + fwd * 2 + UP * 2, fwd))
			local T, tooth
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					S.warn(T, 3.5, 0.7, c)
					local from = G.pos(u) + fwd * 2 + UP * 2
					S.anim(0.7, function(a)
						local p = from:Lerp(T + UP * BH / 2, a) + UP * (10 * 4 * a * (1 - a))
						put(S.face(p, fwd) * CFrame.Angles(a * math.pi * 4, 0, 0))
					end)
				end },
				{ 0.9, function()
					if not (T and S.alive(rec)) then
						return
					end
					put(S.face(T + UP * BH / 2, fwd))
					S.show("label", T + UP * (BH + 2), { tx = "TUNK!", c = cn, size = 1.1 })
					S.fx("thud", { pos = T, r = 3 })
					S.hit(u, T, 3.5, 7 * k, { knock = 15, stun = 0.8, fx = item.fx, bag = rec })
				end },
				{ 1.1, function()
					if not (T and S.alive(rec)) then
						return
					end
					-- il dentone arriva a saltelli da un lato
					tooth = S.part({ size = Vector3.new(2.2, 2.4, 1.8), color = TOOTH, mat = "Glass", life = 2.6 })
					local start = S.ground(T + side * 9) + UP * 1.4
					local goal = S.ground(T + side * 2.2) + UP * 2.4
					S.anim(0.6, function(a)
						if tooth.Parent then
							local hop = math.abs(math.sin(a * math.pi * 3)) * 2
							tooth.CFrame = S.face(start:Lerp(goal, a) + UP * hop, -side)
						end
					end)
					S.say(tooth, "GNAM?", Color3.fromRGB(255, 120, 150), 0.9)
					S.warn(T, 7, 0.75, c)
				end },
				{ 1.85, function()
					if not (T and S.alive(rec)) then
						return
					end
					if tooth and tooth.Parent then
						S.anim(0.1, function(a)
							tooth.CFrame = S.face(T + side * (2.2 - a * 0.9) + UP * 2.4, -side)
						end)
						local chip = S.part({ size = Vector3.new(0.7, 0.7, 0.7), color = TOOTH, life = 1, cf = tooth.CFrame * CFrame.new(0.7, 1, 0) })
						S.fly(chip, chip.Position, S.ground(T + side * 5), 0.6, 3, nil, 2)
					end
					S.show("label", T + UP * (BH + 3), { tx = "CRAC... AHIA!", c = Color3.new(1, 1, 1), size = 1.1 })
					S.shake(T, 1)
					S.hit(u, T, 7, 6 * k, { knock = 30, stun = 1.2, fx = item.fx, bag = rec })
					local pieces = { bar, nuts[1], nuts[2], nuts[3] }
					for i = 1, #pieces do
						local p = pieces[i]
						if p.Parent then
							local ang = i * math.pi / 2 + 0.4
							local to = S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7) + UP * 0.4
							S.fly(p, p.Position, to, 0.55, 4, function()
								S.fade(p, 0.4)
							end, 1.5)
						end
					end
				end },
				{ 2.4, function()
					if tooth and tooth.Parent then
						S.say(tooth, "UN DENTE!", Color3.fromRGB(255, 120, 150), 0.8)
						S.fly(tooth, tooth.Position, S.ground(T + side * 12) + UP * 1.4, 0.6, 3, function()
							S.fade(tooth, 0.3)
						end)
					end
				end },
			})
		end,
	}
end
