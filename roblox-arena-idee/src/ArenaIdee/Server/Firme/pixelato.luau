-- PIXELATO (stella L, strike): il cono di quadrettoni che confonde resta. In piu' sopra il nemico si forma
-- un mosaico di 16 pixel colorati: "RISOLUZIONE: BASSA". I pixel gli piovono addosso, rimbalzano su e si
-- fondono in 4 pixel grossi, "BASSISSIMA!", e poi in UN SOLO PIXEL gigante che gli casca in testa (il
-- cerchio e' l'avviso): "1 PIXEL!", e lui resta tutto confuso a contare i quadretti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 160)
	local PINK = Color3.fromRGB(255, 120, 190)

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
			local c1 = item.colors[1] or GREY
			local c2 = item.colors[2] or PINK
			local c = G.fxColor(item.fx, c2)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local base = S.face(P, d)
				local W = 7
				-- una griglia n x n di cubi sopra il nemico, all'altezza y
				local function grid(n, y, life)
					local s = W / n
					local list = {}
					for i = 1, n do
						for j = 1, n do
							local mix = ((i + j) % 2 == 0) and 0.15 or 0.85
							local p = S.part({ size = Vector3.new(s, s, s) * 0.96, color = c1:Lerp(c2, mix + (math.random() - 0.5) * 0.2), life = life })
							local off = Vector3.new((i - 0.5) * s - W / 2, 0, (j - 0.5) * s - W / 2)
							list[#list + 1] = { p = p, off = off, s = s }
							p.CFrame = base * CFrame.new(off + UP * y)
						end
					end
					return list
				end
				local function move(list, y0, y1, t, done)
					S.anim(t, function(a)
						for i = 1, #list do
							local q = list[i]
							if q.p.Parent then
								q.p.CFrame = base * CFrame.new(q.off + UP * (y0 + (y1 - y0) * a + q.s / 2))
							end
						end
					end, done)
				end
				local function clear(list)
					for i = 1, #list do
						S.remove(list[i].p, 0)
					end
				end
				local small = grid(4, 10, 1.6)
				S.show("label", P + UP * 14, { tx = "RISOLUZIONE: BASSA", c = c2, size = 1 })
				S.warn(P, 4, 0.9, c)
				S.seq({
					{ 0.55, function()
						move(small, 10, 1, 0.35, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = P, r = 4 })
							S.hit(u, P, 4, 4 * k, { knock = 4, fx = item.fx, bag = rec })
							move(small, 1, 7, 0.35)
						end)
					end },
					{ 1.25, function()
						clear(small)
						if not (S.alive(rec) and u.alive) then
							return
						end
						local mid = grid(2, 7, 0.75)
						S.show("label", P + UP * 14, { tx = "BASSISSIMA!", c = c2, size = 1.2 })
						S.show("glitch", P + UP * 8, { c = c2, n = 4, dur = 0.5 })
						S.warn(P, 5, 1.0, c)
						move(mid, 7, 10, 0.4)
						G.after(0.6, function()
							clear(mid)
						end, "pixelato")
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local big = grid(1, 10, 1.4)
						S.say(big[1].p, "1 PIXEL!", c2, 0.7)
						move(big, 10, 0, 0.4, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 10, { tx = "1 PIXEL!", c = c2, size = 1.5 })
							S.shake(P, 0.6)
							S.fx("thud", { pos = P, r = 5 })
							local _, list = S.hit(u, P, 5, 9 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
							for n = 1, #(list or {}) do
								S.status(list[n].u, "confuse", 1.5, 1, u)
								S.show("glyphs", list[n].u, { tx = "?#", c = c2, mode = "orbit", n = 6, r = 2.5, dur = 1.4 })
							end
							S.fade(big[1].p, 0.5)
						end)
					end },
				})
			end, "pixelato")
		end,
	}
end
