-- PROMOSSO (stella K, buff): la festa che cura te e gli amici vicini resta. In piu' sopra la tua testa si
-- srotola la pagella con il timbro verde "PROMOSSO!" tra i coriandoli. "HIP HIP... URRA'!": tre cappelli
-- da festa dei diplomati volano in aria girando e ricadono attorno al nemico (dove cadono si accendono i
-- cerchi). Per finire dal cielo scende una grande coccarda d'oro con la stella, "BRAVISSIMI!", che gli
-- atterra addosso tra fuochi d'artificio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 190, 90)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local PAPER = Color3.fromRGB(255, 250, 235)
	local CAP = Color3.fromRGB(40, 40, 60)

	local function party(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cO = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cO)
		-- la pagella sopra la testa
		local o = u.root.Position + UP * 5
		local look = u.root.CFrame.LookVector
		local face = CFrame.lookAt(o, o - Vector3.new(look.X, 0, look.Z))
		local sheet = S.part({ size = Vector3.new(3.6, 0.1, 0.1), color = PAPER, mat = "Fabric", cf = face, life = 2.2 })
		local stamp = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = cG, neon = true, transp = 1, life = 2.2 })
		S.anim(0.3, function(a)
			if sheet.Parent then
				sheet.Size = Vector3.new(3.6, 0.1 + 2.4 * a, 0.1)
			end
		end, function()
			if stamp.Parent then
				stamp.Transparency = 0
				stamp.CFrame = face * CFrame.new(0, 0, 0.12) * CFrame.Angles(0, math.pi / 2, 0)
			end
		end)
		S.show("label", o + UP * 2.5, { tx = "PROMOSSO!", c = cG, size = 1.2 })
		S.show("confetti", o, { c = cG, c2 = cO, n = 14 })
		S.say(u.model, "HIP HIP...", cO, 0.5)
		G.after(1.8, function()
			S.fade(sheet, 0.3)
			S.fade(stamp, 0.3)
		end, "promosso pagella")
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local A = G.pos(u) + UP * 2
			local seen = {}
			S.say(u.model, "URRA'!", cO, 0.7)
			local caps = {}
			for i = 1, 3 do
				caps[i] = {
					board = S.part({ size = Vector3.new(2, 0.2, 2), color = CAP, cf = CFrame.new(A), life = 1.8 }),
					crown = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 1.3, 1.3), color = CAP, cf = CFrame.new(A), life = 1.8 }),
					tassel = S.part({ size = Vector3.new(0.15, 0.8, 0.15), color = cO, neon = true, cf = CFrame.new(A), life = 1.8 }),
					p = A, r = 0,
				}
			end
			S.loop(function()
				for i = 1, 3 do
					local cp = caps[i]
					if cp.board.Parent then
						local cf = CFrame.new(cp.p) * CFrame.Angles(cp.r, cp.r * 0.7, 0)
						cp.board.CFrame = cf
						cp.crown.CFrame = cf * CFrame.new(0, -0.45, 0) * CFrame.Angles(0, 0, math.pi / 2)
						cp.tassel.CFrame = cf * CFrame.new(0.9, -0.4, 0.9)
					end
				end
				return caps[1].board.Parent ~= nil
			end, 1.8)
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3
				local q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2)
				local cp = caps[i]
				S.warn(q, 2.4, 0.8, c)
				S.anim(0.8, function(t)
					cp.p = A:Lerp(q + UP * 0.6, t) + UP * (14 * 4 * t * (1 - t))
					cp.r = t * math.pi * 4
				end, function()
					cp.r = 0
					if u.alive then
						local list = S.targets(u.team, q, 2.4)
						for j = 1, #list do
							local tg = list[j].u
							if not seen[tg] then
								seen[tg] = true
								S.hitOne(u, tg, 4 * k, { knock = 5, fx = item.fx, bag = bag })
							end
						end
						S.show("confetti", q + UP, { c = cG, c2 = cO, n = 5 })
					end
					S.fade(cp.board, 0.5)
					S.fade(cp.crown, 0.5)
					S.fade(cp.tassel, 0.5)
				end)
			end
			-- la coccarda d'oro
			G.after(0.9, function()
				if not u.alive then
					return
				end
				local medal = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.4, 3.4), color = cO, mat = "Metal", life = 1.6 })
				local star = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = PAPER, neon = true, life = 1.6 })
				local ribbon = S.part({ size = Vector3.new(1, 3, 0.2), color = cG, life = 1.6 })
				S.warn(P, 3, 0.7, c)
				S.say(P + UP * 9, "BRAVISSIMI!", cO, 0.9)
				S.anim(0.7, function(a)
					local p = P + UP * (14 - 11 * a * a)
					local cf = CFrame.new(p) * CFrame.Angles(0, a * 6, 0)
					if medal.Parent then
						medal.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
						star.CFrame = cf * CFrame.new(0, 0, -0.3)
						ribbon.CFrame = cf * CFrame.new(0, 2.6, 0.2)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("firework", P + UP * 6, { c = cO, c2 = cG, n = 12 })
					S.show("label", P + UP * 6, { tx = "DIECI E LODE!", c = cO, size = 1.2 })
					S.hit(u, P, 3, 7 * k, { knock = 10, up = 18, fx = item.fx, bag = bag })
					S.fade(medal, 0.6)
					S.fade(star, 0.6)
					S.fade(ribbon, 0.6)
				end)
			end, "promosso coccarda")
		end, "promosso")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			party(ps, item)
		end,
	}
end
