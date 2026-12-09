-- SCIENZIATO PAZZO (stella C, potere): bevi la formula e diventi la bestia (il potere normale). In piu'
-- sopra la tua testa compare un portaprovette con tre provette che ribollono: "ESPERIMENTO!".
-- Una alla volta le provette volano sul nemico piu' vicino (cerchio d'avviso del loro colore) e si
-- rompono in una nuvola. Il colore esce a caso e decide che cosa diventa il nemico:
--   verde "MINI!" rimpicciolisce,  rosa "PALLONCINO!" si gonfia in una bolla rosa e galleggia,
--   azzurro "CUBETTO!" resta chiuso in un cubo di ghiaccio,  giallo "COCCODE'?!" gira a vuoto confuso.
-- Finale: "EUREKA!" e una pioggia di coriandoli dei colori usciti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(220, 240, 255)

	local MIX = {
		{ tx = "MINI!", c = Color3.fromRGB(120, 240, 80), st = "shrink", t = 3 },
		{ tx = "PALLONCINO!", c = Color3.fromRGB(255, 120, 200), st = "lift", t = 1.4, deco = "Ball" },
		{ tx = "CUBETTO!", c = Color3.fromRGB(120, 220, 255), st = "freeze", t = 1.2, deco = "Block" },
		{ tx = "COCCODE'?!", c = Color3.fromRGB(255, 230, 70), st = "confuse", t = 2 },
	}

	local function lab(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local rackC = item.colors[3] or Color3.fromRGB(150, 80, 200)

		-- mescola le quattro formule e ne usa tre
		local order = { 1, 2, 3, 4 }
		for i = 4, 2, -1 do
			local j = math.random(1, i)
			order[i], order[j] = order[j], order[i]
		end

		S.say(u.model, "ESPERIMENTO!", rackC, 1)
		S.show("glyphs", u.model, { tx = "?!%", c = rackC, n = 6, mode = "rise" })
		local rack = S.part({ size = Vector3.new(3, 0.3, 0.8), color = rackC, mat = "Wood", life = 4.2 })
		local tubes = {}
		for i = 1, 3 do
			tubes[i] = S.part({ size = Vector3.new(1.2, 0.45, 0.45), shape = "Cylinder", color = MIX[order[i]].c, neon = true, transp = 0.15, life = 4.2 })
		end
		local decos = {}

		-- un solo ciclo: provette che ribollono sopra di te + le "cose buffe" che seguono i nemici
		S.loop(function(dt, t)
			local base = u.alive and u.root and u.root.CFrame
			if rack.Parent and base then
				local top = CFrame.new(base.Position + UP * 5) * CFrame.Angles(0, t * 1.5, 0)
				rack.CFrame = top
				for i = 1, 3 do
					local tb = tubes[i]
					if tb.Parent and not tb:GetAttribute("Gone") then
						local bob = math.sin(t * 14 + i * 2) * 0.12
						tb.CFrame = top * CFrame.new((i - 2) * 1, 0.6 + bob, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end
			end
			local any = rack.Parent ~= nil
			for i = #decos, 1, -1 do
				local d = decos[i]
				if not (d.p.Parent and d.u.alive) or G.now() > d.till then
					S.remove(d.p)
					table.remove(decos, i)
				else
					any = true
					local s = d.s * math.min(1, (G.now() - d.born) / 0.3 + 0.2)
					d.p.Size = Vector3.new(s, s, s)
					d.p.CFrame = CFrame.new(G.pos(d.u) + UP * d.up)
				end
			end
			return any or t < 4
		end, 7)

		local function shoot(i)
			local tb = tubes[i]
			local m = MIX[order[i]]
			if not (u.alive and u.root and tb.Parent) then
				return
			end
			local e = S.enemy(u, 32)
			if not e then
				S.show("smoke", tb.Position, { c = m.c, n = 3 })
				S.remove(tb)
				return
			end
			local land = S.ground(G.pos(e))
			tb:SetAttribute("Gone", true)
			S.warn(land, 3.5, 0.7, m.c)
			S.fly(tb, tb.Position, land + UP * 0.5, 0.7, 6, function()
				S.remove(tb)
				if not u.alive then
					return
				end
				S.show("smoke", land, { c = m.c, n = 5 })
				S.fx("pop", { pos = land + UP, r = 3, c = m.c })
				S.show("label", land + UP * 5, { tx = m.tx, c = m.c })
				local list = G.targets(u.team, land, 3.5)
				S.hit(u, land, 3.5, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				for j = 1, #list do
					local o = list[j].u
					S.status(o, m.st, m.t, 1, u)
					if m.deco and #decos < 4 then
						local p = S.part({ size = Vector3.new(1, 1, 1), shape = m.deco, color = m.c, transp = 0.45, mat = m.deco == "Block" and "Ice" or "SmoothPlastic", life = m.t + 0.5 })
						decos[#decos + 1] = { p = p, u = o, s = m.deco == "Ball" and 7 or 6, up = m.deco == "Ball" and 1.5 or 0.5, born = G.now(), till = G.now() + m.t }
					end
				end
			end, 4)
		end

		S.seq({
			{ 0.8, function() shoot(1) end },
			{ 1.7, function() shoot(2) end },
			{ 2.6, function() shoot(3) end },
			{ 3.8, function()
				S.remove(rack)
				if u.alive and u.model then
					S.say(u.model, "EUREKA!", rackC, 1)
					S.show("confetti", u.model, { c = MIX[order[1]].c, c2 = MIX[order[2]].c, n = 24 })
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
			lab(ps, item)
		end,
	}
end
