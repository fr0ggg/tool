-- UFFICIO (stella J, aura): la burocrazia rallenta e confonde chi ti sta vicino, come sempre. In piu'
-- accanto a te spunta il distributore dei numerini: "PRENDA IL NUMERO!". Il bigliettino vola sul nemico
-- e attorno a lui si alzano quattro paletti con i cordoni rossi della fila (il cerchio e' l'avviso):
-- "ATTENDERE PREGO...". Poi "AVANTI IL PROSSIMO!": i cordoni scattano come elastici e lo sparano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 30, 40)
	local BRASS = Color3.fromRGB(220, 180, 70)
	local PAPER = Color3.fromRGB(245, 245, 235)

	local function queue(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(60, 120, 230))
		local cR = RED
		-- il distributore dei numerini accanto a te
		local side = u.root.CFrame.RightVector
		local D = S.ground(G.pos(u) + side * 2.5)
		local post = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.4, 0.4), cf = CFrame.new(D + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), color = RED, life = 3.6 })
		local box = S.part({ size = Vector3.new(1.2, 1.2, 0.9), cf = CFrame.new(D + UP * 3.4), color = RED, life = 3.6 })
		S.say(box, "PRENDA IL NUMERO!", PAPER, 0.9)
		local P = S.ground(G.pos(e))
		local ticket = S.part({ size = Vector3.new(0.9, 0.05, 1.4), color = PAPER, life = 1.2, cf = CFrame.new(D + UP * 3.4) })
		S.fly(ticket, D + UP * 3.4, P + UP * 5, 0.5, 4, function()
			S.fade(ticket, 0.3)
			S.show("label", P + UP * 6, { tx = "N. 99", c = c, size = 0.9 })
		end, 3)
		-- i paletti della fila attorno al nemico
		local R = 4
		local posts = {}
		local ropes = {}
		S.warn(P, R, 1.2, c)
		for i = 1, 4 do
			local a = i * math.pi / 2 + math.pi / 4
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			local pole = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.3, 0.3), color = BRASS, mat = "Metal", life = 3.4, cf = CFrame.new(q - UP * 1.4) * CFrame.Angles(0, 0, math.pi / 2) })
			local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BRASS, mat = "Metal", life = 3.4, cf = CFrame.new(q - UP * 0.2) })
			posts[i] = { pole = pole, knob = knob, q = q }
		end
		S.anim(0.4, function(a)
			for i = 1, 4 do
				local p = posts[i]
				if p.pole.Parent then
					local y = -1.4 + 2.7 * S.ease.back(a)
					p.pole.CFrame = CFrame.new(p.q + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
					p.knob.CFrame = CFrame.new(p.q + UP * (y + 1.4))
				end
			end
		end)
		local function tieRopes(sag)
			for i = 1, 4 do
				local a = posts[i].q + UP * 2.4
				local b = posts[i % 4 + 1].q + UP * 2.4
				local mid = (a + b) / 2 - UP * sag
				local r = ropes[i]
				if not r then
					r = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cR, mat = "Fabric", life = 3 })
					ropes[i] = r
				end
				if r.Parent then
					r.Size = Vector3.new(0.25, 0.25, (b - a).Magnitude)
					r.CFrame = CFrame.lookAt(mid, b - UP * sag)
				end
			end
		end
		S.seq({
			{ 0.5, function()
				tieRopes(0.6)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 5, "ATTENDERE PREGO...", PAPER, 1.1)
				S.show("meter", P + UP * 3, { tx = "IN ATTESA", c = c, dur = 1.1 })
				S.hit(u, P, R, 4 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = bag })
				S.warn(P, R + 0.5, 1.2, cR)
				-- i cordoni si tendono sempre di piu'
				S.anim(1.1, function(a)
					tieRopes(0.6 - 0.9 * a + math.sin(a * 40) * 0.05)
				end)
			end },
			{ 2.4, function()
				for i = 1, 4 do
					if ropes[i] and ropes[i].Parent then
						S.fade(ropes[i], 0.2)
					end
					local p = posts[i]
					if p.pole.Parent then
						local out = p.q + G.flatDir(P, p.q) * 6 + UP * 1
						S.fly(p.pole, p.pole.Position, out, 0.5, 4, function()
							S.fade(p.pole, 0.3)
						end, 2)
						S.fade(p.knob, 0.2)
					end
				end
				S.fade(post, 0.4)
				S.fade(box, 0.4)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "AVANTI IL PROSSIMO!", c = c, size = 1.2 })
				S.show("props", P + UP * 2, { c = PAPER, n = 10, mode = "wedge" })
				S.hit(u, P, R + 0.5, 9 * k, { knock = 42, up = 10, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			queue(ps, item)
		end,
	}
end
