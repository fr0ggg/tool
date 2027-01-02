-- LANCIA A SPRUZZO (stella N, shoot): la rosa di getti che spinge indietro resta. Al primo colpo e poi ogni
-- quattro sopra il nemico compare la GHIERA gigante della pistola da giardino e gira da sola, "CLIC CLIC
-- CLIC!", finche' la freccetta si ferma su una delle quattro posizioni: GETTO (un getto dritto che spinge
-- lontano), DOCCIA (una pioggia che rallenta), NEBBIA (una nuvola che fa girare la testa) o VENTAGLIO.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 195, 255)
	local MODES = {
		{ tx = "GETTO", c = Color3.fromRGB(60, 120, 255) },
		{ tx = "DOCCIA", c = Color3.fromRGB(90, 210, 230) },
		{ tx = "NEBBIA", c = Color3.fromRGB(220, 230, 240) },
		{ tx = "VENTAGLIO", c = Color3.fromRGB(120, 230, 140) },
	}

	local function dial(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(70, 160, 70)
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local pick = math.random(1, 4)
		local C = P + UP * 9
		local face = CFrame.lookAt(C, C - d)
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5, 5), color = cB, life = 1.6, cf = face * CFrame.Angles(0, math.pi / 2, 0) })
		local marks = {}
		for i = 1, 4 do
			marks[i] = S.part({ size = Vector3.new(1.1, 1.1, 0.3), color = MODES[i].c, neon = true, life = 1.6 })
		end
		local arrow = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 1.2), color = Color3.fromRGB(230, 50, 50), life = 1.6, cf = face * CFrame.new(0, 3, -0.3) })
		local goal = math.pi * 2 * 3 - (pick - 1) * math.pi / 2
		S.anim(0.9, function(a)
			local ang = goal * S.ease.out(a)
			for i = 1, 4 do
				local r = ang + (i - 1) * math.pi / 2
				if marks[i].Parent then
					marks[i].CFrame = face * CFrame.new(math.sin(r) * 1.7, math.cos(r) * 1.7, -0.25)
				end
			end
		end)
		S.say(C + UP * 3, "CLIC CLIC CLIC!", cB, 0.8)
		G.after(0.9, function()
			S.fade(disc, 0.5)
			S.fade(arrow, 0.5)
			for i = 1, 4 do
				S.fade(marks[i], 0.5)
			end
			if not (u.alive and w.item == item) then
				return
			end
			local m = MODES[pick]
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.show("label", C, { tx = m.tx .. "!", c = m.c, size = 1.3 })
			local A = S.ground(G.pos(u))
			if pick == 1 then
				for i = 1, 3 do
					S.warn(A:Lerp(P, i / 3), 2, 0.6, m.c)
				end
			elseif pick == 4 then
				S.warn(A:Lerp(P, 0.7), 5, 0.6, m.c)
				S.warn(P, 4, 0.6, m.c)
			else
				S.warn(P, 4.5, 0.6, m.c)
			end
			G.after(0.6, function()
				if not (u.alive and w.item == item) then
					return
				end
				local from = G.pos(u)
				if pick == 1 then
					S.fx("line", { big = true, c = m.c, from = from, to = P + UP * 1.5, w = 1.2 })
					S.line(u, from, P + d * 3 + UP, 2.4, 8 * k, { knock = 70, fx = item.fx, bag = w })
				elseif pick == 2 then
					for i = 1, 8 do
						local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 7
						S.fx("drop", { c = m.c, pos = P + off + UP * 0.3 })
					end
					S.fx("cloud", { c = Color3.fromRGB(150, 160, 175), pos = P + UP * 7, r = 4, time = 0.8 })
					S.hit(u, P, 4.5, 6 * k, { knock = 5, slow = 2, fx = item.fx, bag = w })
				elseif pick == 3 then
					S.fx("cloud", { c = m.c, pos = P + UP * 2, r = 4.5, time = 1.2 })
					S.show("glyphs", P + UP * 3, { tx = "?", c = c, mode = "swirl", n = 6, r = 2.5 })
					local n, list = S.hit(u, P, 4.5, 5 * k, { knock = 0, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2)
					end
				else
					S.fx("cone", { c = m.c, dir = d, from = from, range = (P - A).Magnitude + 4 })
					S.cone(u, from, d, (P - A).Magnitude + 4, 60, 6 * k, { knock = 40, up = 12, fx = item.fx, bag = w })
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = m.c })
			end, "lancia modo")
		end, "lancia ghiera")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			dial(ps, item, w)
		end,
	}
end
