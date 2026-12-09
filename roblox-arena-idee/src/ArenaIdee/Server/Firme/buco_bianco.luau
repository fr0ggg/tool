-- BUCO BIANCO (stella J, forza): la spinta normale resta. Al primo colpo e poi ogni tre, sopra il nemico si
-- apre un buco bianco che brontola "TROPPO VICINO!" (cerchio bianco). Gli soffia attorno una grossa bolla di
-- luce, "SPAZIO PERSONALE!", e la bolla lo porta via saltellando lontano da te: "BOING! BOING!". All'ultimo
-- salto la bolla scoppia, "PLOP!", e il buco bianco si richiude soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local GLOW = Color3.fromRGB(200, 225, 255)

	local function bolla(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GLOW)
		local P = S.ground(G.pos(e))
		local top = P + UP * 10
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.1, 0.1), color = WHITE, neon = true, life = 3.4 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = c, neon = true, transp = 0.4, life = 3.4 })
		local st = { r = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and hole.Parent) then
				return false
			end
			hole.Size = Vector3.new(0.3, st.r * 2, st.r * 2)
			hole.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			rim.Size = Vector3.new(0.2, st.r * 2.6, st.r * 2.6)
			rim.CFrame = CFrame.new(top + UP * 0.2) * CFrame.Angles(t * 4, 0, math.pi / 2)
			return true
		end, 3.4)
		S.anim(0.4, function(a)
			st.r = 2.5 * S.ease.back(a)
		end)
		S.say(top + UP * 2, "TROPPO VICINO!", WHITE, 0.8)
		S.warn(P, 4.5, 0.7, c)
		local ball
		S.seq({
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				S.fx("beamhit", { pos = P + UP * 2, c = c })
				S.show("label", P + UP * 7, { tx = "SPAZIO PERSONALE!", c = WHITE, size = 1.1 })
				local n, list = S.hit(u, P, 4.5, 4 * k, { knock = 6, up = 12, fx = item.fx, bag = w })
				if n == 0 then
					return
				end
				e = list[1].u
				ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.6, life = 2.4 })
				S.loop(function(dt, t)
					if not (ball.Parent and e.alive) then
						return false
					end
					local s = math.min(1, t / 0.3) * 7
					ball.Size = Vector3.new(s, s * (1 - 0.15 * math.abs(math.sin(t * 5.7))), s)
					ball.CFrame = CFrame.new(G.pos(e) + UP * 0.5)
					return true
				end, 2.4)
			end },
			-- i saltelli: la bolla attorno a lui e' l'avviso
			{ 1.35, function()
				if ball and ball.Parent and u.alive then
					S.show("label", G.pos(e) + UP * 6, { tx = "BOING!", c = c, size = 0.8 })
					S.hitOne(u, e, 3 * k, { knock = 24, up = 12, fx = item.fx, bag = w })
				end
			end },
			{ 1.9, function()
				if ball and ball.Parent and u.alive then
					S.show("label", G.pos(e) + UP * 6, { tx = "BOING!", c = c, size = 1 })
					S.hitOne(u, e, 3 * k, { knock = 24, up = 12, fx = item.fx, bag = w })
				end
			end },
			{ 2.45, function()
				st.on = false
				S.fade(hole, 0.3)
				S.fade(rim, 0.3)
				if not (ball and ball.Parent and u.alive) then
					return
				end
				local Q = G.pos(e)
				S.remove(ball)
				S.show("label", Q + UP * 6, { tx = "PLOP!", c = WHITE, size = 1.3 })
				S.fx("pop", { pos = Q, r = 4, c = c })
				S.show("sparkle", Q, { c = WHITE, n = 12 })
				S.hitOne(u, e, 6 * k, { knock = 32, up = 8, stun = 0.5, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			bolla(ps, item, w)
		end,
	}
end
