-- SOLFATO DI RAME (stella O, build): il muro di cristalli blu che cresce in un attimo resta. In piu' sopra
-- il nemico arriva volando una MATITONA con un filo appeso, come nell'esperimento di scuola: "ESPERIMENTO:
-- CRISTALLI!". Lungo il filo crescono cristalli blu, uno sull'altro, "CRESCI... CRESCI..." (il cerchio e'
-- l'avviso), finche' il grappolo e' troppo pesante: "TIC!", il filo si spezza e il macigno blu gli cade
-- addosso, "CRASH!". Poi il grappolo si spacca e le schegge azzurre schizzano tutto intorno: "DING DING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(30, 90, 230)
	local AZURE = Color3.fromRGB(110, 190, 255)
	local YELLOW = Color3.fromRGB(250, 200, 50)
	local PINK = Color3.fromRGB(250, 150, 170)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cB = item.colors[1] or BLUE
			local cA = item.colors[2] or AZURE
			local c = G.fxColor(item.fx, cA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local P2 = P
				local Hp = 12
				local L = 4
				local pencil = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.8, 0.8), color = YELLOW, life = L })
				local eraser = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.82, 0.82), color = PINK, life = L })
				local thread = S.part({ size = Vector3.new(0.1, 1, 0.1), color = Color3.fromRGB(250, 250, 250), life = L })
				local gems, off = {}, {}
				for i = 1, N do
					gems[i] = S.part({ size = Vector3.new(1.4, 2.2, 1.4), color = (i % 2 == 0) and cA or cB, mat = "Glass", transp = 0.1, life = L })
					local a = i * 2.4
					off[i] = { x = math.cos(a) * 0.9, y = -(i - 1) * 0.55, z = math.sin(a) * 0.9, r = a }
				end
				-- pen = dove sta la matita, len = lunghezza del filo, g[i] = cristallo cresciuto (0..1), drop = caduta, out = schegge
				local st = { pen = G.pos(u) + UP * 6, len = 0.5, g = {}, drop = 0, out = 0, cut = false, jit = 0 }
				for i = 1, N do
					st.g[i] = 0
				end
				S.loop(function(dt, t)
					if not gems[1].Parent then
						return false
					end
					if pencil.Parent then
						local pc = CFrame.lookAt(st.pen, st.pen + side) * CFrame.Angles(0, math.pi / 2, 0)
						pencil.CFrame = pc
						eraser.CFrame = pc * CFrame.new(3.7, 0, 0)
					end
					local knot = st.pen - UP * 0.4
					local bottom = knot - UP * st.len
					if not st.cut then
						thread.Size = Vector3.new(0.1, st.len, 0.1)
						thread.CFrame = CFrame.new(knot - UP * (st.len / 2))
					end
					local cl = bottom - UP * st.drop + Vector3.new(math.sin(t * 50), 0, 0) * 0.1 * st.jit
					for i = 1, N do
						local gm = gems[i]
						if gm.Parent then
							local o = off[i]
							local s = math.max(0.05, st.g[i])
							local fly = Vector3.new(o.x, 0, o.z) * st.out * 8 + UP * st.out * (2 + i * 0.3)
							gm.Size = Vector3.new(1.4, 2.2, 1.4) * s * sz
							gm.CFrame = CFrame.new(cl + Vector3.new(o.x, o.y, o.z) * s + fly) * CFrame.Angles(0.4, o.r, 0.3 + st.out * 6)
						end
					end
					return S.alive(rec)
				end, L)
				local from = st.pen
				S.anim(0.45, function(a)
					st.pen = from:Lerp(P + UP * Hp, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
				end)
				S.say(P + UP * (Hp - 2), "ESPERIMENTO: CRISTALLI!", cA, 0.8)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 4 * sz, 1.4, c)
						S.anim(0.4, function(a)
							st.len = 0.5 + 5.5 * a
						end)
						S.show("label", P + UP * (Hp + 2), { tx = "CRESCI... CRESCI...", c = cA, size = 0.9 })
						for i = 1, N do
							G.after(0.3 + 0.12 * i, function()
								S.anim(0.25, function(a)
									st.g[i] = S.ease.back(a)
								end)
								S.show("sparkle", P + UP * (Hp - 6), { c = cA, n = 3 })
							end, "rame cresce")
						end
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 1
						S.say(P + UP * (Hp - 3), "TROPPO PESANTE!", cB, 0.5)
					end },
					{ 1.75, function()
						st.cut = true
						st.jit = 0
						S.show("label", P + UP * (Hp + 1), { tx = "TIC!", c = Color3.fromRGB(250, 250, 250), size = 0.8 })
						S.remove(thread)
						local drop = Hp - 0.4 - st.len - 1
						S.anim(0.18, function(a)
							st.drop = drop * a * a
						end)
					end },
					{ 1.93, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CRASH!", c = cB, size = 1.4 })
						S.fx("crater", { pos = P, r = 3.5 })
						S.shake(P, 0.6)
						S.hit(u, P, 4 * sz, 9 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- le schegge partono verso dove sta il nemico adesso (nuovo avviso)
						if e and e.alive then
							P2 = S.ground(G.pos(e))
						end
						S.warn(P2, 7, 0.65, cA)
						S.fade(pencil, 0.5)
						S.fade(eraser, 0.5)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P2 + UP * 5, { tx = "DING DING!", c = cA, size = 1.2 })
						S.show("ring", P2 + UP, { c = cA, r = 7, dur = 0.4 })
						S.hit(u, P2, 7, 5 * k, { knock = 24, up = 8, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.out = S.ease.out(a)
						end, function()
							for i = 1, N do
								S.fade(gems[i], 0.3)
							end
						end)
					end },
				})
			end, "solfato_di_rame")
		end,
	}
end
