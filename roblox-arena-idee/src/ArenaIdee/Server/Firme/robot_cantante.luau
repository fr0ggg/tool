-- ROBOT CANTANTE (stella R, aura): la voce metallica e stonata che fa male alle orecchie resta. In piu'
-- accanto a te si accende lo SCHERMO DEL KARAOKE con la canzone del robot, "LA - LA - LA - LAAA", e la
-- PALLINA che segna le parole rimbalza sillaba dopo sillaba... poi salta giu' dallo schermo e continua a
-- rimbalzare fino in testa al nemico (il cerchio e' l'avviso): "LA!", "LA!", e sull'ultima nota si gonfia
-- enorme, "LAAAA!", e scoppia in un'onda di suono. Il robot si inchina: "GRAZIE, GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 200)
	local SCREEN = Color3.fromRGB(30, 30, 80)
	local BALL = Color3.fromRGB(255, 240, 90)

	local function karaoke(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, BALL)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(G.pos(u) - side * 4)
		local L = 3.2
		local bot = S.model(item, { height = 3 })
		S.place(bot, S.face(R + UP * 1.5, d))
		S.remove(bot, L)
		local SC = R + d * 3 + UP * 6
		local scr = S.part({ size = Vector3.new(7, 2.6, 0.3), color = SCREEN, neon = true, cf = CFrame.lookAt(SC, SC - d), life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = L })
		S.say(scr, "LA - LA - LA - LAAA", cP, 2)
		S.say(bot, "UN, DUE, TRE... CANTO!", cP, 0.7)
		local a0 = SC - side * 3 + UP * 1.6
		S.anim(0.8, function(a)
			local hop = math.abs(math.sin(a * math.pi * 4)) * 1.2
			ball.CFrame = CFrame.new(a0 + side * (6 * a) + UP * hop)
		end)
		S.warn(P, 3.5, 0.8, c)
		local function hop(t0, from, to, dmg, tx, size)
			G.after(t0, function()
				if not (u.alive and ball.Parent) then
					return
				end
				local a = from or ball.Position
				S.anim(0.3, function(x)
					ball.CFrame = CFrame.new(a:Lerp(to, x) + UP * (6 * x * (1 - x)))
				end, function()
					S.show("label", P + UP * 5, { tx = tx, c = cP, size = size })
					S.show("glyphs", P + UP * 2, { tx = "~", c = cP, n = 5, r = 2, dur = 0.6, mode = "burst" })
					S.hit(u, P, 3.5, dmg * k, { knock = 4, fx = item.fx, bag = bag })
				end)
			end, "karaoke salto")
		end
		hop(0.8, nil, P + UP * 0.5, 2, "LA!", 0.8)
		hop(1.15, P + UP * 0.5, P + UP * 0.5, 3, "LA!", 0.95)
		S.seq({
			{ 1.5, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.warn(P, 5, 0.65, cP)
				S.say(bot, "ULTIMA NOTA...", cP, 0.6)
				S.anim(0.55, function(a)
					local s = 0.7 + 3.8 * a
					ball.Size = Vector3.new(s, s, s)
					ball.CFrame = CFrame.new(P + UP * (1 + 5 * S.ease.out(a)))
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					ball.CFrame = CFrame.new(P + UP * (6 - 4 * a))
				end, function()
					S.remove(ball)
					S.show("label", P + UP * 7, { tx = "LAAAA!", c = cP, size = 1.4 })
					S.show("ring", P + UP, { c = cP, r = 6 })
					S.fx("pulse", { c = cP, pos = P + UP, r = 6 })
					local _, list = S.hit(u, P, 5, 7 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.2, 1, u)
					end
				end)
			end },
			{ 2.6, function()
				S.say(bot, "GRAZIE, GRAZIE!", c, 0.6)
				S.show("confetti", bot, { c = cP, c2 = c, n = 10 })
				S.fade(scr, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			karaoke(ps, item)
		end,
	}
end
