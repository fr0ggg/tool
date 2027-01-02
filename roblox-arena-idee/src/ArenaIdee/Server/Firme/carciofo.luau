-- CARCIOFO (stella H, scudo): la cupola che ti protegge resta. In piu' attorno a te spuntano otto foglie
-- dure di carciofo, chiuse a bocciolo. Poi tremano e a terra si accendono otto corsie verdi (l'avviso):
-- "SPINE!", le foglie si staccano e partono girando come lame, una dritta verso il nemico. In fondo si
-- fermano, le corsie si riaccendono e "TORNATE!": le foglie rientrano e si richiudono attorno a te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 130, 60)
	local TIP = Color3.fromRGB(150, 90, 160)

	local function leaves(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or GREEN
		local g = S.ground(G.pos(u))
		local e = S.enemy(u, 40)
		local d0 = e and G.flatDir(g, G.pos(e)) or S.dir(u)
		local a0 = math.atan2(d0.Z, d0.X)
		local L, N = 16, 8
		local list = {}
		for i = 1, N do
			local a = a0 + (i - 1) * math.pi * 2 / N
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			list[i] = { d = d, p = S.part({ shape = "Wedge", size = Vector3.new(0.4, 4.5, 2.4), color = (i % 2 == 0) and TIP or c, life = 4.2 }) }
		end
		-- ogni foglia: a distanza r dal centro, inclinata (lean) e girata (spin)
		local function put(f, r, lean, spin, rise)
			local pos = g + f.d * r + UP * (rise or 2.2)
			f.p.CFrame = CFrame.lookAt(pos, pos + f.d) * CFrame.Angles(lean, 0, 0) * CFrame.Angles(0, spin or 0, 0)
		end
		S.say(u.model, "TUTTO CHIUSO!", c, 0.8)
		S.anim(0.4, function(a)
			for i = 1, N do
				put(list[i], 4.5, -0.35, 0, -2 + a * 4.2)
			end
		end)
		local function lanes(time)
			for i = 1, N do
				local f = list[i]
				local m = g + f.d * (L / 2 + 2) + UP * 0.2
				S.part({ size = Vector3.new(1.4, 0.1, L), cf = CFrame.lookAt(m, m + f.d), color = c, neon = true, transp = 0.6, life = time })
			end
		end
		local function fly(r0, r1, txt)
			S.show("label", g + UP * 7, { tx = txt, c = c, size = 1 })
			local seen, prev = {}, {}
			S.anim(0.35, function(a)
				for i = 1, N do
					local f = list[i]
					if f.p.Parent then
						local r = r0 + (r1 - r0) * a
						put(f, r, 0, a * 14)
						local p = f.p.Position
						if prev[i] and u.alive then
							S.sweep(u, prev[i], p, 1.4, (r1 > r0 and 6 or 4) * k, { bag = bag, fx = item.fx, knock = 15 }, seen)
						end
						prev[i] = p
					end
				end
			end)
		end
		G.after(0.9, function()
			if not u.alive then
				return
			end
			-- tremano: le corsie si accendono (0,7 s)
			lanes(0.7)
			S.anim(0.7, function(a)
				for i = 1, N do
					put(list[i], 4.5, -0.35 + math.sin(a * 40) * 0.08, 0)
				end
			end)
		end, "carciofo trema")
		G.after(1.6, function()
			fly(4.5, L + 2, "SPINE!")
		end, "carciofo spine")
		G.after(2.3, function()
			lanes(0.6)
		end, "carciofo corsie")
		G.after(2.9, function()
			fly(L + 2, 4.5, "TORNATE!")
		end, "carciofo tornano")
		G.after(3.3, function()
			for i = 1, N do
				S.fade(list[i].p, 0.6)
			end
			if u.alive then
				S.fx("heal", { amt = 6, pos = G.pos(u) })
				G.heal(u, 6, u)
			end
		end, "carciofo fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				leaves(ps, item)
			end, "carciofo")
		end,
	}
end
