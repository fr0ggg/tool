-- URLO (stella D, potere): l'onda normale resta. In piu' l'urlo e' cosi' forte che le lettere escono
-- dalla bocca una alla volta, A-A-A-H-!, e si mettono in fila come un muro davanti a te (per terra si
-- accende la strada che faranno: l'avviso). Poi il muro di lettere parte e travolge chi trova. In
-- fondo alla strada spuntano due vetrate che vanno in frantumi "CRASH!": chi e' li' vicino si tappa le
-- orecchie e resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 220, 255)
	local LETTERS = { "A", "A", "A", "H", "!" }

	local function shout(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 220, 60))
		local c2 = item.colors[2] or Color3.fromRGB(255, 70, 50)
		local dir = S.dir(u, ps.aim)
		local t = S.enemy(u, 30)
		if t then
			dir = G.flatDir(G.pos(u), G.pos(t))
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local p0 = S.ground(G.pos(u)) + dir * 3
		local len = 26
		S.show("bubble", u, { tx = "AAAAAAH!", c = c })
		S.show("shake", u, { r = 30, size = 0.8 })
		for i = 1, 4 do
			S.warn(S.ground(p0 + dir * (i * 6)), 3.5, 0.8, c)
		end
		-- le lettere escono dalla bocca e si mettono in fila
		local blocks = {}
		local mouth = G.pos(u) + UP * 1.5
		for i = 1, #LETTERS do
			local off = (i - 3) * 2.2
			local b = S.part({ size = Vector3.new(1.8, 2.6, 0.6), cf = CFrame.new(mouth), color = (i % 2 == 0) and c2 or c, neon = true, life = 2.6 })
			blocks[i] = { part = b, off = off }
			S.seq({
				{ (i - 1) * 0.1, function()
					if b.Parent then
						S.fly(b, mouth, p0 + side * off + UP * 1.6, 0.3, 2)
						S.say(b, LETTERS[i], Color3.new(1, 1, 1), 2.2)
					end
				end },
			})
		end
		local seen = {}
		S.seq({
			-- il muro parte
			{ 0.8, function()
				if not u.alive then
					return
				end
				local last = p0
				S.anim(0.9, function(a)
					local cur = p0 + dir * (len * a)
					for i = 1, #blocks do
						local b = blocks[i]
						if b.part.Parent then
							b.part.CFrame = CFrame.lookAt(cur + side * b.off + UP * (1.6 + math.sin(a * 12 + i) * 0.3), cur + side * b.off + UP * 1.6 + dir)
						end
					end
					if u.alive then
						S.sweep(u, last + UP * 1.5, cur + UP * 1.5, 5.5, 7 * k, { knock = 70, fx = item.fx, bag = bag }, seen)
					end
					last = cur
				end)
			end },
			-- le vetrate in fondo
			{ 1.0, function()
				local endp = S.ground(p0 + dir * len)
				for s = -1, 1, 2 do
					local pane = S.part({ size = Vector3.new(4, 5, 0.3), cf = CFrame.lookAt(endp + side * s * 3 + UP * 2.5, endp + side * s * 3 + UP * 2.5 + dir), color = GLASS, mat = "Glass", transp = 0.4, life = 0.9 })
					S.remove(pane, 0.7)
				end
				S.warn(endp, 7, 0.7, GLASS)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				local endp = S.ground(p0 + dir * len)
				S.show("label", endp + UP * 6, { tx = "CRASH!", c = GLASS })
				for i = 1, 8 do
					local a = i / 8 * math.pi * 2
					local sh = S.part({ size = Vector3.new(0.8, 1.1, 0.1), cf = CFrame.new(endp + UP * 2.5), color = GLASS, mat = "Glass", transp = 0.3, life = 0.8 })
					S.fly(sh, endp + UP * 2.5, endp + Vector3.new(math.cos(a) * 7, 0.2, math.sin(a) * 7), 0.6, 3, nil, 1)
				end
				local n, list = S.hit(u, endp, 7, 4 * k, { knock = 10, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
					S.show("glyphs", G.pos(list[i].u) + UP * 2, { tx = "?!", c = c, n = 3, mode = "spin" })
				end
				for i = 1, #blocks do
					if blocks[i].part.Parent then
						S.fade(blocks[i].part, 0.4)
					end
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
			shout(ps, item)
		end,
	}
end
