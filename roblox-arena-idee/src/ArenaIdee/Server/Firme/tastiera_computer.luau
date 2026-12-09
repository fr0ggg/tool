-- TASTIERA DEL COMPUTER (stella O, melee): la tastierata in testa resta. Al primo colpo e poi ogni quattro,
-- a forza di picchiare il tasto A si INCASTRA: "TASTO INCASTRATO!". La tastiera scrive da sola
-- "AAAAAAA..." e ogni A diventa un tastone bianco che esce e marcia in fila verso il nemico, spingendolo
-- un po' quando lo raggiunge (la fila e il cerchio sono l'avviso). Allora dai una manata alla tastiera,
-- "TUM!", il tasto si sblocca e tutti i tastoni saltano su insieme come popcorn: "POP-POP-POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 7

	local function stuck(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.tastoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or Color3.fromRGB(245, 245, 245)
		local cG = item.colors[2] or Color3.fromRGB(180, 180, 190)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 70))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = S.ground(G.pos(u) + d * 2.5)
		local B = P + d * 2
		local L = 2.9
		local keys, tops = {}, {}
		-- x = posizione lungo la fila (0..1), h = salto
		local st = {}
		for i = 1, N do
			keys[i] = S.part({ size = Vector3.new(1.6, 1.2, 1.6), color = cK, transp = 1, life = L })
			tops[i] = S.part({ size = Vector3.new(1.2, 0.15, 1.2), color = cG, transp = 1, life = L })
			st[i] = { x = 0, h = 0, on = false, spin = 0 }
		end
		S.loop(function(dt, t)
			if not keys[1].Parent then
				return false
			end
			for i = 1, N do
				local s = st[i]
				if s.on then
					local p = A:Lerp(B, s.x) + UP * (0.6 + s.h + math.abs(math.sin(t * 10 + i)) * 0.15 * (1 - math.min(1, s.h)))
					local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(s.spin, s.spin * 0.7, 0)
					keys[i].CFrame = cf
					tops[i].CFrame = cf * CFrame.new(0, 0.62, 0)
				end
			end
			return true
		end, L)
		S.say(u.model, "TASTO INCASTRATO!", c, 0.6)
		S.show("screen", G.pos(u) + UP * 4, { tx = "AAAAAAAAAAAA", c = cK, dur = 1.4 })
		S.warn(P, 3, 0.9, c)
		-- le A escono una dopo l'altra e marciano in fila
		for i = 1, N do
			G.after((i - 1) * 0.1, function()
				if not keys[i].Parent then
					return
				end
				st[i].on = true
				keys[i].Transparency = 0
				tops[i].Transparency = 0
				S.show("label", A + UP * 2.5, { tx = "A", c = cK, size = 0.5 })
				local goal = 1 - (i - 1) / (N - 1)
				S.anim(0.5, function(a)
					st[i].x = goal * S.ease.out(a)
				end)
			end, "tastiera A")
		end
		S.seq({
			{ 0.9, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.hit(u, P, 3, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				S.show("label", P + UP * 4, { tx = "AAAA!", c = cK, size = 0.8 })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.say(u.model, "TUM!", cG, 0.4)
				S.shake(G.pos(u), 0.3)
				S.warn(P, 3.5, 0.6, c)
				for i = 1, N do
					S.show("label", A:Lerp(B, st[i].x) + UP * 2, { tx = "...", c = cG, size = 0.4 })
				end
			end },
			{ 1.9, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP-POP-POP!", c = cK, size = 1.3 })
				S.show("props", P + UP, { c = cK, n = 8, mode = "cube" })
				for i = 1, N do
					local s = st[i]
					S.anim(0.7, function(a)
						s.h = 7 * math.sin(a * math.pi) * (0.7 + (i % 3) * 0.15)
						s.spin = a * (3 + i)
					end)
				end
				S.hit(u, P, 3.5, 8 * k, { knock = 10, up = 22, stun = 0.4, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				for i = 1, N do
					S.fade(keys[i], 0.3)
					S.fade(tops[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tastoT or 0) then
				return
			end
			stuck(ps, item, w)
		end,
	}
end
