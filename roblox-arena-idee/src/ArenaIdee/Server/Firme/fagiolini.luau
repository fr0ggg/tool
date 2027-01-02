-- FAGIOLINI (stella S, shoot): le raffiche di fagiolini come freccette restano. Al primo tiro e poi ogni
-- cinque si corre la GARA DEI FAGIOLINI: accanto a te cinque fagiolini giganti con le gambette si mettono in
-- fila sulla linea di partenza, ognuno nella sua corsia accesa che arriva fino al nemico (l'avviso).
-- "AI POSTI..." "PRONTI..." "VIA!": i quattro piu' svelti gli sfrecciano addosso e per ultimo arriva il
-- fagiolone di mezzo con lo SPRINT FINALE, che lo travolge e lo fa volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAN = Color3.fromRGB(90, 170, 70)
	local LIGHT = Color3.fromRGB(150, 210, 110)
	local LANES = { -2.4, -1.2, 1.2, 2.4, 0 }

	local function race(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.fagioliniT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BEAN
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local S0 = A + d * 2
		local goal = P + d * 6
		local len = (goal - S0).Magnitude
		local L = 2.6
		local beans = {}
		for i = 1, #LANES do
			local big = (i == 5)
			local s = big and 1.5 or 1
			local b = {
				body = S.part({ shape = "Cylinder", size = Vector3.new(3 * s, 0.8 * s, 0.8 * s), color = (i % 2 == 0) and cL or cB, life = L }),
				legL = S.part({ size = Vector3.new(0.2, 0.9, 0.2), color = cB, life = L }),
				legR = S.part({ size = Vector3.new(0.2, 0.9, 0.2), color = cB, life = L }),
				off = side * LANES[i],
				s = s,
				run = 0,
				seen = {},
			}
			b.pos = S0 + b.off
			beans[i] = b
			-- la corsia accesa (avviso)
			local lane = S.part({ size = Vector3.new(big and 2.2 or 1.1, 0.08, len), color = big and cL or c, neon = true, transp = 0.6, life = 1.8 })
			lane.CFrame = CFrame.lookAt(S0 + b.off + d * (len / 2) + UP * 0.06, goal + b.off + UP * 0.06)
		end
		S.loop(function(dt, t)
			if not beans[1].body.Parent then
				return false
			end
			for i = 1, #beans do
				local b = beans[i]
				local h = 1.6 * b.s
				local stride = (b.run > 0) and math.sin(t * 40) * 0.6 or math.sin(t * 6) * 0.1
				local lean = (b.run > 0) and 0.35 or 0
				local cf = CFrame.lookAt(b.pos + UP * h, b.pos + UP * h + d) * CFrame.Angles(-lean, 0, 0)
				b.body.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				b.legL.CFrame = CFrame.new(b.pos + side * 0.2 * b.s + UP * 0.45) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(stride, 0, 0)
				b.legR.CFrame = CFrame.new(b.pos - side * 0.2 * b.s + UP * 0.45) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(-stride, 0, 0)
			end
			return u.alive
		end, L)
		local function go(b, t0, dur, dmg, opts, txt)
			S.seq({ { t0, function()
				if not u.alive then
					return
				end
				b.run = 1
				local from = b.pos
				S.anim(dur, function(a)
					local q = from + d * (len * a)
					if u.alive then
						local hit = S.sweep(u, b.pos + UP, q + UP, 1.2 * b.s, dmg, opts, b.seen)
						if #hit > 0 and txt then
							S.show("label", q + UP * 5, { tx = txt, c = cB, size = 1.3 })
							txt = nil
						end
					end
					b.pos = q
				end, function()
					S.fade(b.body, 0.2)
					S.fade(b.legL, 0.2)
					S.fade(b.legR, 0.2)
				end)
			end } })
		end
		S.say(S0 + UP * 5, "AI POSTI...", cL, 0.4)
		S.seq({
			{ 0.4, function()
				S.say(S0 + UP * 5, "PRONTI...", cL, 0.4)
			end },
			{ 0.8, function()
				S.show("label", S0 + UP * 6, { tx = "VIA!", c = cB, size = 1.2 })
				S.show("smoke", S0, { c = cL, n = 4 })
			end },
		})
		for i = 1, 4 do
			go(beans[i], 0.8 + (i - 1) * 0.05, 0.45, 2 * k, { knock = 8, fx = item.fx, bag = bag }, nil)
		end
		S.seq({ { 1.0, function()
			S.say(beans[5].pos + UP * 5, "SPRINT FINALE!", cB, 0.5)
		end } })
		go(beans[5], 1.15, 0.4, 7 * k, { knock = 22, up = 18, fx = item.fx, bag = bag }, "TRAVOLTO!")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.fagioliniT or 0) then
				return
			end
			race(ps, item, w)
		end,
	}
end
