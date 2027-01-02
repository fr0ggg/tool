-- GELSOMINO (stella S, buff): la scia di profumo che mette le ali ai piedi a tutta la squadra resta. In
-- piu' alle spalle del nemico sale dal prato un MURETTO di mattoni, e il gelsomino, che senza un muro non
-- sa stare, ci si arrampica a zig-zag in un attimo aprendo stelline bianche: "UN MURO! CHE BELLO!". In
-- cima si sporge, "CUCU'!", e cala un viticcio sul nemico (il cerchio avvisa): "ARRAMPICATI ANCHE TU!",
-- lo aggancia e lo tira su per il muro. Poi ci ripensa: "AH, GIA'... TU NON SEI UNA PIANTA!", e lo molla.
-- Giu'! (il secondo cerchio avvisa dove atterra).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 95, 70)
	local LEAF = Color3.fromRGB(70, 140, 70)
	local WHITE = Color3.fromRGB(255, 255, 250)
	local NS = 6
	local WH = 7

	local function rod(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			p.Transparency = 1
			return
		end
		p.Transparency = 0
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function climb(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cL = item.colors[2] or LEAF
		local c = G.fxColor(item.fx, cW)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W = P + d * 3.2
		local st = { h = 0, climb = 0, reach = 0, on = true, hook = nil }
		local wall = S.part({ size = Vector3.new(8, 1, 1), color = BRICK, mat = "Brick", life = L })
		local cap = S.part({ size = Vector3.new(8.4, 0.4, 1.4), color = Color3.fromRGB(200, 195, 185), mat = "Concrete", life = L })
		local segs, stars, pts = {}, {}, {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cL, transp = 1, life = L })
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cW, neon = true, transp = 1, life = L })
			local x = ((i % 2 == 1) and -1 or 1) * 2.4
			pts[i] = W - d * 0.6 + side * x + UP * (i * WH / NS)
		end
		local vine = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cL, transp = 1, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, neon = true, transp = 1, life = L })
		local face = CFrame.lookAt(W, W - d)
		S.loop(function(dt, t)
			if not (st.on and wall.Parent) then
				return false
			end
			wall.Size = Vector3.new(8, math.max(0.1, st.h), 1)
			wall.CFrame = face + UP * (st.h / 2)
			cap.CFrame = face + UP * (st.h + 0.2)
			local prev = W - d * 0.6 + UP * 0.2
			for i = 1, NS do
				local f = math.clamp(st.climb * NS - (i - 1), 0, 1)
				if f > 0 then
					local q = prev:Lerp(pts[i], f)
					rod(segs[i], prev, q, 0.25)
					stars[i].Transparency = f >= 1 and 0 or 1
					stars[i].CFrame = CFrame.new(pts[i]) * CFrame.Angles(0, t * 2, 0)
				end
				prev = pts[i]
			end
			if st.reach > 0 then
				local top = W - d * 0.6 + UP * (WH + 0.4)
				local goal = st.hook and st.hook.alive and (G.pos(st.hook) + UP * 1.5) or (st.lock + UP * 1.5)
				local q = top:Lerp(goal, st.reach)
				rod(vine, top, q, 0.3)
				tip.Transparency = 0
				tip.CFrame = CFrame.new(q)
			else
				vine.Transparency = 1
				tip.Transparency = 1
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.h = WH * S.ease.back(a)
		end)
		S.fx("uproot", { pos = W, r = 4 })
		S.seq({
			{ 0.4, function()
				S.say(W + UP * (WH + 2), "UN MURO! CHE BELLO!", cL, 0.8)
				S.anim(0.7, function(a)
					st.climb = a
				end)
			end },
			{ 1.1, function()
				st.lock = S.ground((e.alive and G.pos(e)) or P)
				S.show("label", W + UP * (WH + 2.5), { tx = "CUCU'!", c = cW, size = 0.9 })
				S.warn(st.lock, 2.8, 0.6, c)
				S.anim(0.6, function(a)
					st.reach = S.ease.out(a)
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.say(st.lock + UP * 6, "ARRAMPICATI ANCHE TU!", cL, 0.8)
				local _, list = S.hit(u, st.lock, 2.8, 5 * k, { knock = 0, up = 30, fx = item.fx, bag = bag })
				if list[1] then
					st.hook = list[1].u
				end
			end },
			{ 2.2, function()
				S.say(W + UP * (WH + 2), "AH, GIA'... TU NON SEI UNA PIANTA!", cW, 0.8)
				local who = st.hook or e
				st.drop = S.ground((who.alive and G.pos(who)) or st.lock)
				st.hook = nil
				S.warn(st.drop, 3.2, 0.6, c)
				S.anim(0.3, function(a)
					st.reach = 1 - a
				end)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				S.show("label", st.drop + UP * 5, { tx = "TONF!", c = BRICK, size = 1.1 })
				S.show("smoke", st.drop + UP, { c = cW, n = 6, r = 3 })
				S.hit(u, st.drop, 3.2, 7 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 3.2, function()
				st.on = false
				S.fade(wall, 0.4)
				S.fade(cap, 0.4)
				S.fade(vine, 0.3)
				S.fade(tip, 0.3)
				for i = 1, NS do
					S.fade(segs[i], 0.4)
					S.fade(stars[i], 0.4)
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
				climb(ps, item)
			end, "gelsomino")
		end,
	}
end
