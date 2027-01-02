-- SESTANTE (stella I, movimento): calcoli la rotta e ci arrivi in un attimo come sempre. Appena arrivato il
-- sestante d'oro ti fluttua davanti e prende la misura ("37°... 52°... 90°!"): per terra si disegna un
-- TRIANGOLO dorato fra te, il nemico e una stella accanto a lui. Una luce corre lungo i tre lati e lo
-- trafigge due volte, poi "PUNTO NAVE!": dal cielo cade una stella d'ottone esattamente su di lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local BRASS = Color3.fromRGB(205, 150, 60)
	local NIGHT = Color3.fromRGB(40, 50, 110)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local d = S.dir(u, ps.aim)
		local tool = S.model(item, { height = 2.5 })
		S.remove(tool, 3)
		-- il sestante prende la misura: si inclina su e giu' davanti a te
		S.anim(0.9, function(a)
			if tool.Parent and u.alive then
				local p = G.pos(u) + d * 2.5 + UP * 3
				S.place(tool, S.face(p, d) * CFrame.Angles(math.sin(a * 9) * 0.5, 0, 0))
			end
		end)
		local degs = { "37°...", "52°...", "90°!" }
		for i = 1, 3 do
			G.after((i - 1) * 0.3, function()
				if tool.Parent then
					S.show("label", tool.PrimaryPart and tool.PrimaryPart.Position + UP * (2 + i * 0.5) or G.pos(u) + UP * 6, { tx = degs[i], c = c, size = 0.7 + i * 0.15 })
				end
			end, "sestante gradi")
		end
		local V = {}
		S.seq({
			-- il triangolo: te, il nemico, la stella accanto a lui
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
				local dd = G.flatDir(G.pos(u), P)
				if dd.Magnitude > 0.1 then
					d = dd
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				V = { S.ground(G.pos(u)), S.ground(P + side * 8 - d * 2), P }
				for i = 1, 3 do
					local a, b = V[i], V[i % 3 + 1]
					local len = (b - a).Magnitude
					S.part({ size = Vector3.new(0.35, 0.12, len), cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1), color = c, neon = true, life = 2.2 })
				end
				S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = NIGHT, neon = true, life = 2.2, cf = CFrame.new(V[2] + UP * 0.8) })
				S.show("glyphs", V[2] + UP * 2, { tx = "★", c = c, n = 4, r = 1.5 })
				S.warn(P, 3, 1.3, c)
			end },
			-- la luce corre lungo i tre lati
			{ 0.9, function()
				if not (V[3] and u.alive) then
					return
				end
				local orb = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GOLD, neon = true, life = 1.4 })
				local side, last = 0, nil
				local seen = {}
				S.anim(1.2, function(a)
					local s = math.min(2, math.floor(a * 3))
					local f = a * 3 - s
					if s ~= side then
						side = s
						seen = {}
						last = nil
					end
					local p = V[s + 1]:Lerp(V[(s + 1) % 3 + 1], f) + UP * 1.5
					orb.CFrame = CFrame.new(p)
					if last then
						S.sweep(u, last, p, 1.8, 5 * k, { knock = 10, fx = item.fx, bag = bag }, seen)
					end
					last = p
				end, function()
					S.fade(orb, 0.2)
				end)
			end },
			{ 1.6, function()
				if V[3] and u.alive then
					S.warn(V[3], 3.5, 0.75, BRASS)
					S.say(V[3] + UP * 6, "PUNTO NAVE!", c, 0.9)
				end
			end },
			-- la stella d'ottone cade sul punto calcolato
			{ 2.1, function()
				if not (V[3] and u.alive) then
					return
				end
				local P = V[3]
				local star = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = BRASS, mat = "Metal", life = 1 })
				S.fly(star, P + UP * 26, P + UP * 1.3, 0.25, 0, function()
					S.show("label", P + UP * 5, { tx = "DONG!", c = BRASS, size = 1.2 })
					S.show("sparkle", P + UP * 2, { c = GOLD, n = 12 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.hit(u, P, 3.5, 8 * k, { knock = 25, up = 15, fx = item.fx, bag = bag })
					S.fade(star, 0.5)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
