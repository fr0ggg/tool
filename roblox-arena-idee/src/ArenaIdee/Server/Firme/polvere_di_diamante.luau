-- POLVERE DI DIAMANTE (stella M, aura): i cristallini di ghiaccio che abbagliano e rallentano restano. In piu'
-- si posano tutti sul nemico, che si mette a luccicare come un gioiello: "BLING BLING!". Dal cielo arriva una
-- GAZZA golosa di cose che brillano, "OOH! LUCCICA!", gli gira attorno e scende in picchiata (il cerchio e'
-- l'avviso): "TOC!", una beccata. Poi ci riprova: lo afferra, "E' MIO!", lo solleva per aria... e lo molla
-- subito: "PESA TROPPO!", e vola via con un solo cristallino nel becco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local INK = Color3.fromRGB(25, 28, 40)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local BEAK = Color3.fromRGB(70, 70, 80)

	local function magpie(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or ICE
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local bird = {
			body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 2.4), color = INK, life = L }),
			belly = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.2, 1.6), color = WHITE, life = L }),
			head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = INK, life = L }),
			beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.8), color = BEAK, life = L }),
			tail = S.part({ size = Vector3.new(0.5, 0.15, 2.4), color = INK, life = L }),
			wl = S.part({ size = Vector3.new(2.4, 0.15, 1.2), color = INK, life = L }),
			wr = S.part({ size = Vector3.new(2.4, 0.15, 1.2), color = INK, life = L }),
			gem = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cI, neon = true, transp = 1, life = L }),
		}
		local st = { pos = P + side * 14 + UP * 16, look = -side, flap = 1, on = true }
		S.loop(function(dt, t)
			if not (st.on and bird.body.Parent) then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.look)
			local f = math.sin(t * 18) * 0.7 * st.flap
			bird.body.CFrame = cf
			bird.belly.CFrame = cf * CFrame.new(0, -0.35, -0.2)
			bird.head.CFrame = cf * CFrame.new(0, 0.6, -1.3)
			bird.beak.CFrame = cf * CFrame.new(0, 0.55, -2.1) * CFrame.Angles(math.pi, 0, 0)
			bird.tail.CFrame = cf * CFrame.new(0, 0.2, 2.2) * CFrame.Angles(0.25, 0, 0)
			bird.wl.CFrame = cf * CFrame.new(-0.7, 0.3, 0) * CFrame.Angles(0, 0, f) * CFrame.new(-1.2, 0, 0)
			bird.wr.CFrame = cf * CFrame.new(0.7, 0.3, 0) * CFrame.Angles(0, 0, -f) * CFrame.new(1.2, 0, 0)
			bird.gem.CFrame = cf * CFrame.new(0, 0.55, -2.6)
			return true
		end, L)
		local function flyTo(to, time, done)
			local from = st.pos
			S.anim(time, function(a)
				local p = from:Lerp(to, S.ease.inOut(a))
				local dv = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
				if dv.Magnitude > 0.1 then
					st.look = dv.Unit
				end
				st.pos = p
			end, done)
		end
		S.show("sparkle", P + UP * 3, { c = cI, n = 12 })
		if e.model then
			S.show("tint", e.model, { c = cI, dur = 1.5 })
		end
		S.say(P + UP * 7, "BLING BLING!", cI, 0.8)
		flyTo(P + side * 5 + UP * 8, 0.5)
		S.seq({
			{ 0.5, function()
				S.say(bird.head, "OOH! LUCCICA!", WHITE, 0.7)
				S.warn(P, 3.5, 0.75, c)
				flyTo(P - side * 5 + UP * 7, 0.45)
			end },
			{ 1.0, function()
				flyTo(P + UP * 5.5 - d * 1.2, 0.25)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC!", c = c, size = 1.1 })
				S.hit(u, P, 3.5, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				flyTo(P + d * 4 + UP * 9, 0.35)
				local Q = S.ground(e.alive and G.pos(e) or P)
				P = Q
				S.warn(Q, 3.8, 0.75, c)
			end },
			{ 1.7, function()
				flyTo(P + UP * 6, 0.3)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.say(bird.head, "E' MIO!", WHITE, 0.6)
				st.flap = 1.8
				S.hit(u, P, 3.8, 7 * k, { knock = 0, up = 18, stun = 0.6, fx = item.fx, bag = bag })
				S.show("sparkle", P + UP * 4, { c = cI, n = 10 })
				flyTo(P + UP * 11, 0.35)
			end },
			{ 2.4, function()
				S.say(bird.head, "PESA TROPPO!", WHITE, 0.6)
				st.flap = 1
				bird.gem.Transparency = 0
				flyTo(P + side * 18 + UP * 20, 0.8)
			end },
			{ 2.9, function()
				for _, p in pairs(bird) do
					S.fade(p, 0.4)
				end
			end },
			{ 3.35, function()
				st.on = false
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				magpie(ps, item)
			end, "polvere_di_diamante")
		end,
	}
end
