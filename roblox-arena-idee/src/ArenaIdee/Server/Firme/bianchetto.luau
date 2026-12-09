-- BIANCHETTO (stella I, buff): ti cancelli da solo e sparisci come sempre. In piu' sul nemico compaiono tre
-- righe tratteggiate a terra (l'avviso) e un CORRETTORE A NASTRO gigante sfreccia lungo ognuna lasciando
-- una striscia bianca: "ZIP!" "ZIP!" "ZIP!", a forma di stella sopra di lui. Alla fine il nastro si
-- secca: il nemico resta tutto sbiancato e fermo un attimo, "CORRETTO!", come un errore cancellato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function correct(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or Color3.fromRGB(60, 110, 230)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local L = 12 * sz
		local dirs = {}
		local guides = {}
		for i = 1, 3 do
			local ang = (i - 1) * math.pi / 3
			dirs[i] = CFrame.Angles(0, ang, 0):VectorToWorldSpace(d)
			local mid = P + UP * 0.1
			guides[i] = S.part({ size = Vector3.new(0.3, 0.05, L), cf = S.face(mid, dirs[i]), color = c, neon = true, transp = 0.55, life = 2 })
		end
		S.warn(P, 2.6 * sz, 0.9, c)
		-- il correttore: corpo e rotella
		local body = S.part({ size = Vector3.new(1.4, 2.2, 3) * sz, color = cB, life = 3 })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4) * sz, color = cW, life = 3 })
		local function put(pos, dir, t)
			if body.Parent then
				local cf = S.face(pos + UP * 1.4 * sz, dir) * CFrame.Angles(-0.35, 0, 0)
				body.CFrame = cf
				wheel.CFrame = cf * CFrame.new(0, -1.1 * sz, -1.2 * sz) * CFrame.Angles(t * 20, 0, 0)
			end
		end
		put(P - dirs[1] * L / 2 + UP * 6, dirs[1], 0)
		S.say(body, "ERRORE!", cB, 0.7)
		local function stroke(i)
			local dir = dirs[i]
			local A = P - dir * L / 2
			local B = P + dir * L / 2
			local seen = {}
			local tape = S.part({ size = Vector3.new(1.1 * sz, 0.08, 0.1), cf = S.face(A + UP * 0.12, dir), color = cW, life = 2.6 - (i - 1) * 0.4 })
			if guides[i].Parent then
				guides[i].Transparency = 1
			end
			S.show("label", P + UP * (4 + i), { tx = "ZIP!", c = cW, size = 0.9 })
			local prev = A
			S.anim(0.28, function(a)
				local cur = A:Lerp(B, a)
				put(cur, dir, a)
				if tape.Parent then
					local l = math.max(0.1, (cur - A).Magnitude)
					tape.Size = Vector3.new(1.1 * sz, 0.08, l)
					tape.CFrame = S.face((A + cur) / 2 + UP * 0.12, dir)
				end
				if u.alive then
					S.sweep(u, prev + UP, cur + UP, 1.6 * sz, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
				end
				prev = cur
			end)
		end
		S.seq({
			{ 0.9, function()
				stroke(1)
			end },
			{ 1.3, function()
				stroke(2)
				S.warn(P, 2.8 * sz, 0.9, cW)
			end },
			{ 1.7, function()
				stroke(3)
			end },
			-- il nastro si secca: sbiancato
			{ 2.25, function()
				S.fade(body, 0.4)
				S.fade(wheel, 0.4)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CORRETTO!", c = cB, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "_", c = cW, n = 8 })
				S.flash(P + UP * 2, WHITE, 5)
				S.hit(u, P, 2.8 * sz, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				if e.alive then
					S.show("tint", e, { c = WHITE, dur = 1.5 })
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
			G.after(0.2, function()
				correct(ps, item)
			end, "bianchetto")
		end,
	}
end
