-- AUTOGRAFO (stella K, throw): la foto firmata vola come sempre. In piu' "FIRMA QUI!": una penna d'oro
-- gigante scende accanto al nemico e gli scarabocchia attorno, per terra, una FIRMA enorme tutta riccioli
-- (il cerchio e' l'avviso). Finito lo svolazzo, la firma si stacca da terra e gli si stringe attorno come
-- un lazo: "AUTOGRAFATO!", cuoricini e nemico che diventa tuo fan per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(25, 25, 35)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local PINK = Color3.fromRGB(255, 110, 170)
	local N = 16

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[2] or INK
			local c = G.fxColor(item.fx, PINK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- i punti della firma: riccioli lungo una riga che passa sotto il nemico
				local pts = {}
				for i = 0, N do
					local a = i / N
					local th = a * 3.5 * 2 * math.pi
					pts[i] = P + side * (-6 + 12 * a - 1.6 * math.sin(th)) + d * (2 * math.cos(th) - 0.4) + UP * 0.25
				end
				local pen = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = GOLD, mat = "Metal", life = 3.4 })
				local nib = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cI, life = 3.4 })
				local segs = {}
				local st = { tip = pts[0] + UP * 6, wrap = 0 }
				local function place(p, a, b)
					local m = (a + b) / 2
					if (b - a).Magnitude < 0.05 then
						return
					end
					p.Size = Vector3.new(0.45, 0.2, (b - a).Magnitude + 0.3)
					p.CFrame = CFrame.lookAt(m, b)
				end
				local function at(i)
					local q = P + UP * 2.5 + G.flatDir(P, pts[i]) * 1.6
					return pts[i]:Lerp(q, st.wrap) + UP * math.sin(st.wrap * math.pi) * 2
				end
				S.loop(function(dt, t)
					if not pen.Parent then
						return false
					end
					pen.CFrame = CFrame.new(st.tip + UP * 2) * CFrame.Angles(0, 0, math.pi / 2 - 0.4)
					nib.CFrame = CFrame.new(st.tip)
					if st.wrap > 0 then
						for i = 1, #segs do
							if segs[i].Parent then
								place(segs[i], at(i - 1), at(i))
							end
						end
					end
					return S.alive(rec)
				end, 3.4)
				S.say(pts[0] + UP * 5, "FIRMA QUI!", GOLD, 0.8)
				S.warn(P, 4, 1.6, c)
				-- la penna scrive un tratto alla volta
				S.anim(1.1, function(a)
					local f = a * N
					local i = math.min(N, math.floor(f) + 1)
					st.tip = pts[i - 1]:Lerp(pts[i], f - (i - 1))
					while #segs < i - 1 do
						local j = #segs + 1
						local p = S.part({ size = Vector3.new(0.45, 0.2, 1), color = cI, life = 3.2 })
						place(p, pts[j - 1], pts[j])
						segs[j] = p
					end
				end, function()
					local p = S.part({ size = Vector3.new(0.45, 0.2, 1), color = cI, life = 3.2 })
					place(p, pts[N - 1], pts[N])
					segs[N] = p
					S.show("label", pts[N] + UP * 4, { tx = "SVOLAZZO!", c = GOLD, size = 0.9 })
					S.fade(pen, 0.4)
					S.fade(nib, 0.4)
				end)
				S.seq({
					{ 1.35, function()
						S.anim(0.35, function(a)
							st.wrap = S.ease.back(a)
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "AUTOGRAFATO!", c = c, size = 1.2 })
						S.show("sparkle", P + UP * 3, { c = GOLD, n = 10 })
						local _, list = S.hit(u, P, 4, 9 * k, { knock = 6, up = 6, stun = 0.4, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "charm", 1.5, 1, u)
							S.show("glyphs", list[i].u, { tx = "♥", c = PINK, n = 6 })
						end
					end },
					{ 2.4, function()
						for i = 1, #segs do
							if segs[i].Parent then
								S.fade(segs[i], 0.4)
							end
						end
					end },
				})
			end, "autografo")
		end,
	}
end
