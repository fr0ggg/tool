-- TRASFORMAZIONE (stella T, transform): diventi una versione gigante di te stesso, come sempre. In piu' la
-- trasformazione ti scappa di mano e non sta piu' ferma: accanto al nemico piomba un CUBO verde, "CUBO!",
-- poi "PUFF!" diventa una PALLA viola che rotola dritta addosso a lui (il cerchio e' l'avviso), poi
-- "PUFF!" diventa un grande ANELLO che sale da terra attorno a lui e si stringe come una cintura, "STRIZZ!".
-- Alla fine l'anello non sa piu' cosa diventare e scoppia in coriandoli: "E ORA... BOH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 220, 110)
	local VIOLA = Color3.fromRGB(160, 80, 230)
	local N = 10

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cV = item.colors[2] or VIOLA
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = P + sd * 6
		local cube = S.part({ size = Vector3.new(3.4, 3.4, 3.4), color = cG, life = 1 })
		S.anim(0.3, function(a)
			cube.CFrame = S.face(Q + UP * (1.7 + 14 * (1 - a) * (1 - a)), d)
		end, function()
			S.shake(Q, 1)
		end)
		S.say(Q + UP * 5, "CUBO!", cG, 0.6)
		local ball
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				if cube.Parent then
					cube:Destroy()
				end
				S.fx("poof", { c = cV, pos = Q + UP * 1.7, r = 3 })
				S.say(Q + UP * 5, "PALLA!", cV, 0.6)
				P = S.ground(G.pos(e))
				S.warn(P, 3.2, 0.65, c)
				ball = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = cV, life = 1.4, cf = CFrame.new(Q + UP * 1.7) })
			end },
			{ 1.2, function()
				if not (u.alive and ball) then
					return
				end
				local seen = {}
				local A, B = Q + UP * 1.7, P - sd * 7 + UP * 1.7
				local last = A
				S.anim(0.45, function(a)
					local p = A:Lerp(B, a)
					ball.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, -a * 8)
					S.sweep(u, last, p, 2.6, 5 * k, { knock = 20, fx = item.fx, bag = bag }, seen)
					last = p
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				if ball and ball.Parent then
					S.fx("poof", { c = cG, pos = ball.Position, r = 3 })
					ball:Destroy()
				end
				P = S.ground(G.pos(e))
				S.say(P + UP * 6, "ANELLO!", cG, 0.6)
				S.warn(P, 4.8, 0.85, c)
				local ring = {}
				for i = 1, N do
					ring[i] = S.part({ size = Vector3.new(0.9, 0.9, 2.4), color = (i % 2 == 0) and cG or cV, neon = true, life = 1.6 })
				end
				local st = { r = 5, y = -1 }
				S.loop(function(dt, t)
					if not ring[1].Parent then
						return false
					end
					for i = 1, N do
						local a = (i / N) * math.pi * 2 + t * 2
						local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * st.y
						ring[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
					end
					return u.alive
				end, 1.6)
				S.anim(0.4, function(a)
					st.y = -1 + 2.8 * S.ease.out(a)
				end)
				G.after(0.5, function()
					S.anim(0.3, function(a)
						st.r = 5 - 3 * a * a
					end, function()
						if not u.alive then
							return
						end
						S.hit(u, P, 4.8, 7 * k, { stun = 0.8, knock = 4, fx = item.fx, bag = bag })
						S.show("label", P + UP * 6, { tx = "STRIZZ!", c = cV, size = 1.2 })
					end)
				end, "trasformazione anello")
				G.after(1.25, function()
					S.say(P + UP * 6, "E ORA... BOH!", cG, 0.7)
					S.show("confetti", P + UP * 3, { c = cG, c2 = cV, n = 16 })
					S.anim(0.3, function(a)
						st.r = 2 + 8 * a
					end)
					for i = 1, N do
						S.fade(ring[i], 0.3)
					end
				end, "trasformazione fine")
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
				go(ps, item)
			end, "trasformazione")
		end,
	}
end
