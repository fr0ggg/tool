-- AGNELLO (stella H, aura): la tenerezza che fa passare a tutti la voglia di attaccarti resta. In piu' un
-- agnellino salta giu' accanto a te ("BEEE!") e fa i suoi salti a molla, con le quattro zampe dritte, a zig
-- zag fino al nemico: a ogni atterraggio spunta una margherita. Arrivato, si carica tutto contento, "UNO...
-- DUE...", e fa il SALTONE: atterra accanto a lui (cerchio rosa) con un'onda di cuoricini che lo incanta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local WHITE = Color3.fromRGB(255, 255, 250)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local NH = 4

	local function pronk(ps, item)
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
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local lamb = S.model(item, { height = 2.2 })
		S.remove(lamb, 3.4)
		local here = S.ground(G.pos(u) + side * 2.5)
		S.place(lamb, S.face(here, d))
		S.say(lamb, "BEEE!", WHITE, 0.7)
		local flowers = {}
		local function daisy(at)
			flowers[#flowers + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.3, 1.3), color = item.colors[2] or WHITE, life = 3,
				cf = CFrame.new(at + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
			flowers[#flowers + 1] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = GOLD, life = 3, cf = CFrame.new(at + UP * 0.4) })
		end
		-- salti a zig zag dalla tua parte fino a poco prima del nemico
		local stop = S.ground(P - d * 3.5)
		local cur = here
		for i = 1, NH do
			local f = i / NH
			local to = S.ground(here:Lerp(stop, f) + side * ((i % 2 == 0) and 2 or -2) * (1 - f * 0.5))
			local from = cur
			G.after(0.05 + (i - 1) * 0.33, function()
				if not (lamb.Parent and u.alive) then
					return
				end
				S.fly(lamb, from, to, 0.3, 2.6, function()
					if not lamb.Parent then
						return
					end
					S.place(lamb, S.face(to, G.flatDir(to, P)))
					daisy(to)
					S.show("label", to + UP * 3.5, { tx = "HOP!", c = WHITE, size = 0.6 })
				end)
			end, "agnello salto")
			cur = to
		end
		local last = cur
		G.after(0.75, function()
			if u.alive then
				S.warn(P, 4, 0.65, c)
			end
		end, "agnello avviso 1")
		G.after(1.4, function()
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 4, mode = "rise" })
			local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "charm", 1, 1, u)
			end
		end, "agnello cuori")
		G.after(1.45, function()
			if not (u.alive and lamb.Parent) then
				return
			end
			S.say(lamb, "UNO... DUE...", PINK, 0.6)
			S.warn(P, 5, 0.9, c)
			S.show("ring", P + UP * 0.3, { c = c, r = 5, dur = 0.9 })
			-- si carica: piccoli saltelli sul posto
			S.anim(0.5, function(a)
				if lamb.Parent then
					S.place(lamb, S.face(last + UP * math.abs(math.sin(a * math.pi * 3)) * 0.6, d))
				end
			end)
		end, "agnello carica")
		G.after(1.95, function()
			if not (u.alive and lamb.Parent) then
				return
			end
			S.fly(lamb, last, S.ground(P - d * 1.2), 0.4, 7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SALTONE!", c = PINK, size = 1.3 })
				S.show("glyphs", P + UP * 2, { tx = "♥", c = c, n = 10, mode = "burst", r = 4 })
				S.show("ring", P + UP * 0.5, { c = PINK, r = 6, n = 2, dur = 0.5 })
				daisy(P - d * 1.2)
				local _, list = S.hit(u, P, 5, 8 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", 1.4, 1, u)
				end
			end)
		end, "agnello saltone")
		G.after(2.8, function()
			if lamb.Parent then
				S.fade(lamb, 0.5)
			end
			for i = 1, #flowers do
				S.fade(flowers[i], 0.5)
			end
		end, "agnello via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			pronk(ps, item)
		end,
	}
end
