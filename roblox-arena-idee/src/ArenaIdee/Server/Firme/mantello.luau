-- MANTELLO (stella F, potere): plani come sempre, ma intanto il mantello si allunga dietro di te, pezzo
-- dopo pezzo, come una sciarpa infinita ("FRUSH..."). Attorno a te si accende un grande anello che ti
-- segue: poi giri due volte su te stesso e il mantello lunghissimo spazza tutto in cerchio ("SWOOSH!"),
-- e alla fine torna corto con uno schiocco che sbatte via chi c'e' sulla punta ("SCHIOCC!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8
	local L = 1.8

	local function cape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(200, 30, 40)
		local c2 = item.colors[2] or Color3.fromRGB(240, 190, 60)
		local c = G.fxColor(item.fx, c1)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(2.2, 0.15, L + 0.1), color = (i % 2 == 0) and c1 or c, mat = "Fabric", transp = 1, life = 3.8 })
		end
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c2, neon = true, transp = 1, life = 3.8 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = c2, neon = true, transp = 1, life = 3.8 })
		local R = N * L + 1
		local shown, spin, len = 0, 0, 1
		local snapAt
		S.say(u.model, "FRUSH...", c, 0.8)
		S.loop(function(dt, t)
			if t > 3.5 or not (u.alive and u.root) then
				for i = 1, N do
					S.remove(segs[i])
				end
				S.remove(tip)
				S.remove(ring)
				return false
			end
			-- si allunga (0 - 0,8 s)
			shown = math.min(N, math.floor(t / 0.1) + 1)
			local pos = u.root.Position
			local back = -u.root.CFrame.LookVector
			back = Vector3.new(back.X, 0, back.Z)
			if back.Magnitude < 0.1 then
				back = Vector3.new(0, 0, 1)
			end
			local d = CFrame.Angles(0, spin, 0) * back.Unit
			for i = 1, N do
				local s = segs[i]
				if i <= shown then
					s.Transparency = 0
					local r = (1 + (i - 0.5) * L) * len
					local wave = math.sin(t * 9 - i * 0.8) * 0.3
					local p = pos + d * r + UP * (-0.5 - i * 0.12 + wave)
					s.CFrame = CFrame.lookAt(p, p + d)
				else
					s.Transparency = 1
				end
			end
			local tp = pos + d * ((1 + shown * L) * len) + UP * (-0.5 - shown * 0.12)
			tip.CFrame = CFrame.new(tp)
			tip.Transparency = (shown >= N) and 0 or 1
			-- l'anello d'avviso che ti segue (0,8 - 2,2 s)
			if t > 0.8 and t < 2.2 then
				ring.Transparency = 0.5
				ring.Size = Vector3.new(0.1, R * 2, R * 2)
				ring.CFrame = CFrame.new(S.ground(pos) + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			else
				ring.Transparency = 1
			end
			return true
		end, 3.6)
		S.seq({
			{ 0.8, function()
				if u.alive then
					S.warn(S.ground(G.pos(u)), R, 0.7, c2)
				end
			end },
			-- due giri: ogni giro spazza tutto il cerchio
			{ 1.5, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "SWOOSH!", c2, 0.8)
				S.anim(0.9, function(a)
					spin = a * math.pi * 4
				end)
				for i = 1, 2 do
					G.after((i - 1) * 0.45 + 0.2, function()
						if not (u.alive and u.root) then
							return
						end
						local p = S.ground(G.pos(u))
						S.fx("swing", { arc = 360, c = c, model = u.model, n = 1, reach = R, spin = 1 })
						S.hit(u, p, R, 4 * k, { knock = 25, fx = item.fx, bag = bag })
					end, "mantello giro")
				end
			end },
			-- lo schiocco: torna corto e la punta sbatte via
			{ 2.45, function()
				if u.alive and tip.Parent then
					snapAt = S.ground(tip.Position)
					S.warn(snapAt, 3.5, 0.5, c2)
				end
			end },
			{ 2.95, function()
				if not (u.alive and u.root and snapAt) then
					return
				end
				local tp = snapAt
				S.anim(0.15, function(a)
					len = 1 - 0.8 * a
				end)
				S.show("label", tp + UP * 3, { tx = "SCHIOCC!", c = c2, size = 1.1 })
				S.flash(tp, c2, 3)
				S.hit(u, tp, 3.5, 5 * k, { knock = 70, up = 20, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cape(ps, item)
		end,
	}
end
