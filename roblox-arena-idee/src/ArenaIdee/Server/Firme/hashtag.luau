-- HASHTAG (stella L, trap): le griglie a forma di # che pungono restano. In piu' accanto a te si alza un
-- CANCELLETTO gigante, "#DI TENDENZA!", che parte facendo le capriole verso il nemico e gli si sdraia
-- addosso, con lui chiuso nel quadrato di mezzo: "#BECCATO!". Poi le quattro sbarre si stringono come una
-- morsa (il cerchio e' l'avviso), "#STRIZZATO!", e il cancelletto salta via in una pioggia di # piccoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(80, 170, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or BLUE
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cB)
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
				local A = S.ground(G.pos(u) + d * 4)
				local L = 3.0
				local half = 5 * sz
				-- quattro sbarre: due lungo X (davanti/dietro) e due lungo Z (storte come il simbolo)
				local bars = {}
				for i = 1, 4 do
					local alongX = i <= 2
					bars[i] = {
						p = S.part({ size = alongX and Vector3.new(2 * half, 0.9, 0.9) or Vector3.new(0.9, 0.9, 2 * half), color = (i % 2 == 0) and cW or cB, neon = i % 2 == 1, life = L }),
						s = (i % 2 == 0) and 1 or -1,
						x = alongX,
					}
				end
				local st = { pos = A + UP * half, th = -math.pi / 2, gap = 1.9 * sz }
				S.loop(function(dt, t)
					if not bars[1].p.Parent then
						return false
					end
					local cf = S.face(st.pos, d) * CFrame.Angles(st.th, 0, 0)
					for i = 1, 4 do
						local b = bars[i]
						if b.x then
							b.p.CFrame = cf * CFrame.new(0, 0, b.s * st.gap)
						else
							b.p.CFrame = cf * CFrame.new(b.s * st.gap, 0, 0) * CFrame.Angles(0, 0.22, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(A + UP * (2 * half + 2), "#DI TENDENZA!", cB, 0.8)
				S.warn(P, 4.5, 1.25, c)
				-- capriole fino al nemico: finisce sdraiato (th = 0)
				local roll0 = -math.pi / 2 - 2 * math.pi
				S.anim(1.0, function(a)
					st.th = roll0 * (1 - a)
					local h = 0.45 + half * math.abs(math.sin(st.th))
					st.pos = S.ground(A:Lerp(P, a)) + UP * h
				end, function()
					st.th = 0
					st.pos = P + UP * 0.45
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "#BECCATO!", c = cB, size = 1.2 })
					S.fx("thud", { pos = P, r = half })
					S.hit(u, P, 4.5, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
					S.warn(P, 3, 0.7, c)
				end)
				S.seq({
					{ 1.25, function()
						S.say(P + UP * 6, "STRINGI...", cW, 0.6)
						S.anim(0.6, function(a)
							st.gap = (1.9 - 1.3 * a * a) * sz
						end)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "#STRIZZATO!", c = cB, size = 1.4 })
						S.shake(P, 0.4)
						S.hit(u, P, 3, 8 * k, { knock = 8, up = 16, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 3, { tx = "#", c = cB, mode = "burst", n = 12 })
					end },
					{ 2.1, function()
						local from = st.pos
						S.anim(0.5, function(a)
							st.pos = from + UP * 14 * a
							st.th = a * 3
							st.gap = (0.6 + 2 * a) * sz
						end)
					end },
					{ 2.4, function()
						for i = 1, 4 do
							S.fade(bars[i].p, 0.3)
						end
					end },
				})
			end, "hashtag")
		end,
	}
end
