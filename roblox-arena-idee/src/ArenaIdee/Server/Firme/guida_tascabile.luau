-- GUIDA TASCABILE (stella R, throw): la guida che vola da sola dritta sul nemico resta. Al primo lancio e poi
-- ogni quarto la guidina si ferma a mezz'aria sopra di lui, si apre e fa scendere il suo ELASTICO di chiusura,
-- che gli si allarga attorno come un lazo (il cerchio e' l'avviso): "DOVE ERAVAMO?". L'elastico si stringe,
-- si tira, "STRETCH...", poi "TWANG!": schiocca e lo lancia in aria verso la guida, che si richiude di scatto:
-- "CLAP! CAPITOLO CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLUE = Color3.fromRGB(40, 90, 190)
	local PAPER = Color3.fromRGB(250, 245, 225)
	local BAND = Color3.fromRGB(35, 35, 40)
	local NS = 8

	local function lasso(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.guidaT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local rot = CFrame.lookAt(Vector3.new(0, 0, 0), d)
		local L = 2.8
		local covers = {
			S.part({ size = Vector3.new(1.5, 0.15, 2.1), color = cY, life = L }),
			S.part({ size = Vector3.new(1.5, 0.15, 2.1), color = cB, life = L }),
		}
		local pages = S.part({ size = Vector3.new(2.6, 0.1, 1.9), color = PAPER, life = L })
		local segs = {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = BAND, life = L })
		end
		local strands = {
			S.part({ size = Vector3.new(0.18, 0.18, 1), color = BAND, life = L }),
			S.part({ size = Vector3.new(0.18, 0.18, 1), color = BAND, life = L }),
		}
		-- b: centro del libro; o: apertura; ry: altezza dell'anello; rr: raggio dell'anello
		local st = { b = G.pos(u) + UP * 2, o = 0, ry = 0, rr = 0.6, spin = 0 }
		local function stretch(p, a, b)
			local m = (a + b) / 2
			p.Size = Vector3.new(p.Size.X, p.Size.Y, math.max(0.2, (b - a).Magnitude))
			p.CFrame = CFrame.lookAt(m, b + Vector3.new(0.001, 0, 0.001))
		end
		S.loop(function(dt, t)
			if not pages.Parent then
				return false
			end
			st.spin = st.spin + dt * 2
			local bc = CFrame.new(st.b) * rot
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				covers[i].CFrame = bc * CFrame.Angles(0, 0, sg * (1 - st.o) * 1.45) * CFrame.new(sg * 0.75, 0, 0)
			end
			pages.CFrame = bc * CFrame.new(0, 0.1, 0)
			pages.Transparency = 1 - st.o
			local ring = Vector3.new(st.b.X, st.ry, st.b.Z)
			local pts = {}
			for i = 1, NS do
				local an = st.spin + i * math.pi * 2 / NS
				pts[i] = ring + Vector3.new(math.cos(an), 0, math.sin(an)) * st.rr
			end
			for i = 1, NS do
				stretch(segs[i], pts[i], pts[(i % NS) + 1])
			end
			stretch(strands[1], st.b - UP * 0.2, pts[1])
			stretch(strands[2], st.b - UP * 0.2, pts[1 + NS / 2])
			return true
		end, L)
		-- la guida vola sopra il nemico e si apre
		local b0 = st.b
		st.ry = b0.Y
		S.anim(0.4, function(a)
			st.b = b0:Lerp(P + UP * 8, a) + UP * 3 * math.sin(a * math.pi)
			st.ry = st.b.Y - 0.3
		end)
		S.seq({
			{ 0.4, function()
				S.anim(0.2, function(a)
					st.o = S.ease.back(a)
				end)
				S.say(P + UP * 10, "DOVE ERAVAMO?", cY, 0.7)
				S.warn(P, 3.4, 0.95, c)
				local y0 = st.ry
				S.anim(0.35, function(a)
					st.ry = y0 + (P.Y + 1.5 - y0) * S.ease.out(a)
					st.rr = 0.6 + 2.8 * a
				end)
			end },
			{ 0.85, function()
				S.say(P + UP * 5, "STRETCH...", BAND, 0.5)
				S.anim(0.45, function(a)
					st.rr = 3.4 - 1.8 * a
					st.b = P + UP * (8 + 1.2 * a)
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TWANG!", c = c, size = 1.4 })
				S.show("ring", P + UP * 1.5, { c = BAND, r = 4 })
				S.hit(u, P, 3.4, 9 * k, { knock = 0, up = 28, stun = 0.4, fx = item.fx, bag = bag })
				local y0 = st.ry
				S.anim(0.15, function(a)
					st.ry = y0 + (st.b.Y - 0.3 - y0) * a
					st.rr = 1.6 * (1 - a) + 0.5 * a
				end)
			end },
			{ 1.55, function()
				S.anim(0.12, function(a)
					st.o = 1 - a
				end)
				S.show("label", st.b + UP * 2, { tx = "CLAP!", c = cB, size = 1 })
			end },
			{ 1.75, function()
				S.say(st.b + UP * 1, "CAPITOLO CHIUSO!", cY, 0.7)
			end },
			{ 2.3, function()
				for _, p in ipairs({ covers[1], covers[2], pages, strands[1], strands[2] }) do
					S.fade(p, 0.3)
				end
				for i = 1, NS do
					S.fade(segs[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.guidaT or 0) then
				return
			end
			lasso(ps, item, w)
		end,
	}
end
