-- SCHIOCCO DI DITA (stella J, strike): la scintilla dove guardi resta. In piu' sopra il nemico compare una
-- MANO gigante che schiocca le dita a tempo, e attorno a lui gira un anello di scintille: a ogni "SNAP!"
-- l'anello si stringe di un passo (largo, medio, stretto) e il cerchio a terra si accende. Al terzo
-- schiocco l'anello si chiude in un punto: "ZAC!", una colonna di scosse lo stordisce. Poi le scintille
-- rimbalzano fuori tutte insieme ("CRACK!") e la mano sparisce con un inchino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(235, 185, 150)
	local SPARK = Color3.fromRGB(120, 220, 255)
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SKIN
			local c = G.fxColor(item.fx, SPARK)
			local L = 3.3
			local palm = S.part({ size = Vector3.new(2.4, 2.8, 0.9), color = cS, life = L })
			local thumb = S.part({ size = Vector3.new(0.8, 2, 0.8), color = cS, life = L })
			local mid = S.part({ size = Vector3.new(0.8, 2.6, 0.8), color = cS, life = L })
			local sparks = {}
			for i = 1, N do
				sparks[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = L })
				sparks[i].Transparency = 1
			end
			palm.Transparency = 1
			local st = { P = nil, r = 9, snap = 0, bow = 0, burst = 0 }
			S.loop(function(dt, t)
				if not palm.Parent then
					return false
				end
				if not st.P then
					return true
				end
				local base = S.face(st.P + UP * 9, dir) * CFrame.Angles(st.bow, 0, 0)
				palm.CFrame = base
				thumb.CFrame = base * CFrame.new(-1.3, 0.6, -0.3) * CFrame.Angles(0, 0, -0.5)
				-- il medio scivola sul pollice e scatta giu'
				mid.CFrame = base * CFrame.new(-0.6 + st.snap * 0.6, 2.2 - st.snap * 1.6, -0.6) * CFrame.Angles(0, 0, -0.3 + st.snap * 0.9)
				local rr = st.r + st.burst * 7
				for i = 1, N do
					local a = t * 3 + i * math.pi * 2 / N
					sparks[i].Position = st.P + UP * (1.5 + math.sin(t * 9 + i) * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * rr
				end
				return true
			end, L)
			local function snap(r, last)
				S.anim(0.07, function(a)
					st.snap = a
				end, function()
					S.anim(0.15, function(a)
						st.snap = 1 - a
					end)
				end)
				S.show("label", st.P + UP * 12, { tx = "SNAP!", c = cS, size = last and 1.2 or 0.9 })
				local r0 = st.r
				S.anim(0.2, function(a)
					st.r = r0 + (r - r0) * S.ease.out(a)
				end)
			end
			S.seq({
				{ 0.2, function()
					local e = u.alive and S.enemy(u, 50)
					st.P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 12))
					palm.Transparency = 0
					for i = 1, N do
						sparks[i].Transparency = 0
					end
					S.fx("spawn", { c = c, pos = st.P, r = 9 })
					S.warn(st.P, 3.5, 1.3, c)
				end },
				{ 0.6, function()
					snap(6)
				end },
				{ 1.0, function()
					snap(3)
				end },
				{ 1.5, function()
					if not (st.P and u.alive and S.alive(rec)) then
						return
					end
					snap(0.2, true)
					S.show("bolt", st.P, { c = c })
					S.show("label", st.P + UP * 6, { tx = "ZAC!", c = c, size = 1.3 })
					S.fx("nova", { c = c, pos = st.P + UP, r = 3.5, big = false })
					S.hit(u, st.P, 3.5, 9 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
					S.warn(st.P, 6.5, 0.6, cS)
				end },
				{ 2.1, function()
					if not (st.P and u.alive and S.alive(rec)) then
						return
					end
					S.anim(0.2, function(a)
						st.burst = S.ease.out(a)
					end)
					S.show("label", st.P + UP * 5, { tx = "CRACK!", c = c, size = 1 })
					S.show("sparkle", st.P + UP * 2, { c = c, n = 12, r = 6 })
					S.hit(u, st.P, 6.5, 4 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
				end },
				{ 2.6, function()
					S.anim(0.4, function(a)
						st.bow = a * 0.9
					end)
					S.fade(palm, 0.4)
					S.fade(thumb, 0.4)
					S.fade(mid, 0.4)
					for i = 1, N do
						S.fade(sparks[i], 0.3)
					end
				end },
			})
		end,
	}
end
