-- GESSETTO (stella J, throw): i gessetti tirati dritti in fronte restano. Al primo lancio e poi ogni
-- quattro sopra il nemico compare un gessetto gigante che detta come un maestro: picchietta per terra
-- tre puntini attorno a lui, "PUNTO! PUNTO! PUNTO!" (ogni puntino ha il suo cerchietto), poi traccia di
-- corsa una riga lunghissima che gli passa sopra (la riga d'avviso si vede prima): "A CAPO!". Alla fine
-- il gesso si spezza in due, "CRAC!", in una nuvola di polvere bianca che acceca chi c'e' dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(250, 250, 245)

	local function dictate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cC = item.colors[1] or CHALK
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local chalk = S.part({ shape = "Cylinder", size = Vector3.new(5, 1, 1), color = cC, mat = "Sand", life = L })
		local st = { pos = P + UP * 9, tilt = 0.6 }
		S.loop(function(dt, t)
			if not chalk.Parent then
				return false
			end
			-- il cilindro ha l'asse lungo X: lo mettiamo quasi in verticale, punta in basso
			chalk.CFrame = CFrame.new(st.pos + UP * 2.5) * CFrame.lookAt(Vector3.new(), side) * CFrame.Angles(0, 0, math.pi / 2 - st.tilt)
			return t < L - 0.1
		end, L)
		S.warn(P, 3, 1.1, c)
		S.say(chalk, "ATTENZIONE...", cC, 0.6)
		local dots = { P + side * 1.6 - d * 0.8, P - side * 1.6 - d * 0.8, P + d * 1.4 }
		for i = 1, 3 do
			G.after(0.55 + (i - 1) * 0.25, function()
				if not u.alive then
					return
				end
				local q = dots[i]
				local p0 = st.pos
				S.anim(0.1, function(a)
					st.pos = p0:Lerp(q + UP * 0.2, a)
				end, function()
					S.anim(0.12, function(a)
						st.pos = (q + UP * 0.2):Lerp(P + UP * 4, a)
					end)
				end)
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2, 1.2), cf = CFrame.new(q + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = cC, neon = true, life = 1.6 })
				S.show("label", q + UP * 4, { tx = "PUNTO!", c = cC, size = 0.7 })
				S.hit(u, q, 2.5, 1.5 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
			end, "gessetto punto")
		end
		-- la riga: avviso, poi la corsa
		local A = P - side * 8
		local B = P + side * 8
		G.after(1.1, function()
			S.part({ size = Vector3.new(16, 0.1, 1.2), cf = CFrame.lookAt(P + UP * 0.07, P + UP * 0.07 + d), color = cC, transp = 0.6, neon = true, life = 0.6 })
			S.warn(P, 5, 1.1, c)
			S.anim(0.3, function(a)
				st.pos = (P + UP * 4):Lerp(A + UP * 0.2, a)
			end)
		end, "gessetto avviso")
		G.after(1.65, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "A CAPO!", c = cC, size = 1.2 })
			local seen = {}
			local last = A + UP * 0.5
			S.anim(0.25, function(a)
				st.pos = A:Lerp(B, a) + UP * 0.2
				local now = st.pos + UP * 0.3
				if u.alive then
					S.sweep(u, last, now, 1.5, 6 * k, { knock = 18, fx = item.fx, bag = w }, seen)
				end
				last = now
			end)
			S.part({ size = Vector3.new(16, 0.1, 0.8), cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + d), color = cC, mat = "Sand", life = 1.6 })
		end, "gessetto riga")
		G.after(2.2, function()
			local p0 = chalk.Position
			if chalk.Parent then
				chalk.Transparency = 1
			end
			for s = -1, 1, 2 do
				local half = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1, 1), cf = CFrame.new(p0), color = cC, mat = "Sand", life = 1 })
				S.fly(half, p0, S.ground(p0 + side * s * 5) + UP * 0.5, 0.5, 3, function()
					S.fade(half, 0.3)
				end, 2)
			end
			S.remove(chalk, 0.1)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "CRAC!", c = cC, size = 1.3 })
			S.show("smoke", P + UP * 2, { c = cC, n = 12 })
			S.show("flash", P, { c = cC, r = 6 })
			S.hit(u, P, 5, 4 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
		end, "gessetto crac")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			dictate(ps, item, w)
		end,
	}
end
