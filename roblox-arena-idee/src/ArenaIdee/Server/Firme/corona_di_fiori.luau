-- CORONA DI FIORI (stella S, trap): la ghirlanda che mette radici attorno ai nemici resta. In piu' una
-- coroncina gigante vola davanti al nemico e si SFILA: due steli altissimi spuntano ai suoi lati e i fiori
-- si tendono tra loro come l'elastico di una FIONDA DI FIORI. Il centro della ghirlanda lo acchiappa,
-- "PRESO!" (il cerchio e' l'avviso), e si tira indietro sempre piu' teso, "TIRA... TIRA...", mentre i
-- fiori tremano. Poi "SBOING!": l'elastico scatta e lo spara lontano in una pioggia di petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 130, 180)
	local YELLOW = Color3.fromRGB(250, 220, 70)
	local LEAF = Color3.fromRGB(80, 170, 70)
	local N = 11

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PINK
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local flowers, posts, heads = {}, {}, {}
				for i = 1, N do
					flowers[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and cY or cP, life = L })
				end
				local foot = { P + d * 2 - side * 4.5, P + d * 2 + side * 4.5 }
				for i = 1, 2 do
					posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.7, 0.7), color = LEAF, life = L })
					heads[i] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cY, life = L })
				end
				local rest = P + d * 2 + UP * 3.2
				-- grow = steli, ring = fiori ancora a corona (1) o tesi (0), pouch = centro dell'elastico, shake = tensione
				local st = { grow = 0, ring = 1, pouch = rest, shake = 0, ringPos = G.pos(u) + UP * 3 }
				S.loop(function(dt, t)
					if not flowers[1].Parent then
						return false
					end
					local tops = {}
					for i = 1, 2 do
						local h = 3.6 * st.grow
						posts[i].Size = Vector3.new(math.max(0.1, h), 0.7, 0.7)
						posts[i].CFrame = CFrame.new(foot[i] + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						tops[i] = foot[i] + UP * (h + 0.3)
						heads[i].CFrame = CFrame.new(tops[i]) * CFrame.Angles(0, t * 2, 0)
					end
					for i = 1, N do
						local s = (i - 1) / (N - 1)
						local band
						if s < 0.5 then
							band = tops[1]:Lerp(st.pouch, s * 2)
						else
							band = st.pouch:Lerp(tops[2], s * 2 - 1)
						end
						local jig = Vector3.new(math.sin(t * 40 + i), math.cos(t * 37 + i), 0) * 0.15 * st.shake
						local a = i * 2 * math.pi / N + t * 3
						local crown = st.ringPos + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4
						flowers[i].CFrame = CFrame.new(band:Lerp(crown, st.ring) + jig)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.ringPos = (G.pos(u) + UP * 3):Lerp(rest, a) + UP * (4 * math.sin(a * math.pi))
				end, function()
					S.anim(0.3, function(a)
						st.grow = S.ease.back(a)
						st.ring = 1 - a
					end)
				end)
				S.say(P + UP * 8, "FIONDA DI FIORI!", cP, 0.9)
				S.seq({
					{ 0.5, function()
						S.warn(P, 3.5, 0.6, c)
						S.anim(0.6, function(a)
							st.pouch = rest:Lerp(P + UP * 3, S.ease.inOut(a))
						end)
					end },
					{ 1.1, function()
						if S.alive(rec) and u.alive then
							S.show("label", P + UP * 7, { tx = "PRESO!", c = cY, size = 0.9 })
							S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
						end
						S.say(P + UP * 9, "TIRA... TIRA...", LEAF, 0.9)
						S.anim(0.9, function(a)
							st.pouch = (P + UP * 3):Lerp(P - d * 4 + UP * 2.5, S.ease.out(a))
							st.shake = a
						end)
					end },
					{ 1.45, function()
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.2, function()
						st.shake = 0
						local from = st.pouch
						S.anim(0.5, function(a)
							local over = math.sin(a * math.pi * 2.5) * (1 - a) * 5
							st.pouch = from:Lerp(rest, math.min(1, a * 3)) + d * over
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SBOING!", c = cP, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cP, n = 16 })
						S.hit(u, P - d * 2.5, 4.5, 9 * k, { knock = 34, up = 18, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						for i = 1, N do
							S.fade(flowers[i], 0.4)
						end
						for i = 1, 2 do
							S.fade(posts[i], 0.4)
							S.fade(heads[i], 0.4)
						end
					end },
				})
			end, "corona_di_fiori")
		end,
	}
end
