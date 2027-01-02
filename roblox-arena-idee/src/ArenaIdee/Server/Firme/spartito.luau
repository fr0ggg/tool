-- SPARTITO (stella K, shoot): i fogli di musica taglienti volano come sempre. Al primo colpo e poi ogni
-- quattro, davanti al nemico si posano per terra tre PAGINE giganti del pentagramma, una sull'altra: "VOLTA
-- PAGINA!". Le pagine si voltano sopra di lui una dopo l'altra come in un libro enorme, "FLAP!", "FLAP!",
-- e l'ultima, quella con la doppia stanghetta della fine, gli si chiude addosso: "FINE!", e resta li'
-- schiacciato un attimo prima che le pagine volino via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 246, 230)
	local INK = Color3.fromRGB(25, 25, 30)
	local W, L = 8, 7

	local function pages(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 70))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la "rilegatura" passa davanti al nemico: le pagine voltate gli cadono addosso
		local H = P - d * (L / 2)
		local hinge = CFrame.lookAt(H, H + d)
		local life = 3.2
		local pg = {}
		for i = 1, 3 do
			local o = { ang = 0, y = 0.15 + (3 - i) * 0.22, bits = {} }
			o.sheet = S.part({ size = Vector3.new(W, 0.2, L), color = cP, life = life })
			for j = 1, 3 do
				o.bits[#o.bits + 1] = { p = S.part({ size = Vector3.new(W * 0.85, 0.06, 0.14), color = cI, life = life }), off = CFrame.new(0, 0.13, -2.4 + j * 1.2) }
			end
			o.bits[#o.bits + 1] = { p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.5, 0.9), color = cI, life = life }), off = CFrame.new(-2 + i * 1.1, 0.2, -1.2 + i * 0.6) }
			if i == 3 then
				-- doppia stanghetta sul retro: si vede quando l'ultima pagina e' voltata
				o.bits[#o.bits + 1] = { p = S.part({ size = Vector3.new(0.2, 0.08, L * 0.6), color = cI, life = life }), off = CFrame.new(W / 2 - 1.2, -0.14, 0) }
				o.bits[#o.bits + 1] = { p = S.part({ size = Vector3.new(0.5, 0.08, L * 0.6), color = cI, life = life }), off = CFrame.new(W / 2 - 0.6, -0.14, 0) }
			end
			pg[i] = o
		end
		S.loop(function(dt, t)
			if not pg[1].sheet.Parent then
				return false
			end
			for i = 1, 3 do
				local o = pg[i]
				local cf = hinge * CFrame.new(0, o.y, 0) * CFrame.Angles(-o.ang, 0, 0) * CFrame.new(0, 0, L / 2)
				o.sheet.CFrame = cf
				for j = 1, #o.bits do
					o.bits[j].p.CFrame = cf * o.bits[j].off
				end
			end
			return t < life - 0.1
		end, life)
		S.say(pg[1].sheet, "VOLTA PAGINA!", c, 0.9)
		S.warn(P, 4.6, 2.3, c)
		local function flip(i, t, dmg, opts, tx, size)
			local o = pg[i]
			local y0, y1 = o.y, 0.15 + (i - 1) * 0.22
			S.anim(t, function(a)
				o.ang = math.pi * S.ease.inOut(a)
				o.y = y0 + (y1 - y0) * a + 2.5 * math.sin(a * math.pi)
			end, function()
				o.y = y1
				if not u.alive then
					return
				end
				S.show("label", P + UP * (4 + i), { tx = tx, c = (i == 3) and cI or c, size = size })
				S.fx("poof", { c = cP, pos = P, r = 3 })
				S.hit(u, P, 4.6, dmg, opts)
			end)
		end
		S.seq({
			{ 0.55, function()
				flip(1, 0.3, 3 * k, { knock = 0, fx = item.fx, bag = w }, "FLAP!", 0.9)
			end },
			{ 1.1, function()
				flip(2, 0.28, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = w }, "FLAP!", 1)
			end },
			{ 1.45, function()
				S.warn(P, 4.6, 0.85, Color3.fromRGB(255, 80, 60))
				S.say(pg[3].sheet, "ULTIMA PAGINA...", cI, 0.6)
			end },
			{ 1.75, function()
				flip(3, 0.45, 7 * k, { knock = 6, stun = 1, fx = item.fx, bag = w }, "FINE!", 1.4)
			end },
			{ 2.6, function()
				for i = 1, 3 do
					local o = pg[i]
					S.anim(0.5, function(a)
						o.y = 0.15 + a * (6 + i * 2)
						o.ang = math.pi + a * (i - 2) * 0.8
					end)
					S.fade(o.sheet, 0.5)
					for j = 1, #o.bits do
						S.fade(o.bits[j].p, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			pages(ps, item, w)
		end,
	}
end
