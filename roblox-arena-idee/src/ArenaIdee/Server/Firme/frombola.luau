-- FROMBOLA (stella H, shoot): i sassi ben mirati restano. Al primo tiro e poi ogni quarto fai girare la
-- frombola sopra la testa tre volte, "UNO! DUE! TRE!", e a ogni giro il sasso nella tasca diventa piu'
-- grosso: sassolino, pietra, MACIGNO. Intanto per terra si accende il cerchio dove cadra'. Lo lasci andare:
-- il macigno vola ad arco e piomba giu', "SBADABUM!", stordendo chi c'e' sotto; poi rotola ancora un po'
-- in avanti e si sbriciola in polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(140, 130, 120)
	local LEATHER = Color3.fromRGB(120, 80, 50)

	local function sling(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local stone = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = STONE, mat = "Slate", life = 3.2 })
		local cord = S.part({ size = Vector3.new(0.15, 0.15, 1), color = LEATHER, mat = "Fabric", life = 1 })
		local sizes = { 0.8, 1.6, 2.6, 3.6 }
		local words = { "UNO!", "DUE!", "TRE!" }
		local st = { turn = 0 }
		S.say(u.model, "GIRA!", LEATHER, 0.3)
		-- il bersaglio si blocca appena il cerchio appare
		S.seq({ { 0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			st.P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 30)
			S.warn(st.P, 5, 1.2, c)
		end } })
		S.loop(function(dt, t)
			if not (stone.Parent and u.alive and u.root) then
				S.remove(stone)
				S.remove(cord)
				return false
			end
			local head = u.root.Position + UP * 3.5
			local ang = t / 0.3 * math.pi * 2
			local turn = math.floor(t / 0.3)
			if turn > st.turn and turn <= 3 then
				st.turn = turn
				local sz = sizes[turn + 1]
				stone.Size = Vector3.new(sz, sz, sz)
				S.say(u.model, words[turn], c, 0.3)
			end
			local r = 2.4 + stone.Size.X * 0.5
			local p = head + Vector3.new(math.cos(ang), 0.3, math.sin(ang)) * r
			stone.CFrame = CFrame.new(p)
			cord.Size = Vector3.new(0.15, 0.15, r)
			cord.CFrame = CFrame.lookAt((head + p) / 2, p)
			return t < 0.9
		end, 1)
		-- il lancio
		S.seq({ { 0.9, function()
			S.remove(cord)
			if not (u.alive and stone.Parent and st.P) then
				S.remove(stone)
				return
			end
			local P = st.P
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.5 then
				d = Vector3.new(0, 0, -1)
			end
			S.show("label", stone.Position + UP * 3, { tx = "FIUUU!", c = LEATHER, size = 0.8 })
			S.fly(stone, stone.Position, P + UP * 1.8, 0.55, 10, function()
				if not (u.alive and stone.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBADABUM!", c = c, size = 1.3 })
				S.shake(P, 2)
				S.fx("crater", { pos = P, r = 5 })
				S.hit(u, P, 5, 12 * k, { knock = 25, up = 10, stun = 1, fx = item.fx, bag = w })
				-- rotola avanti e si sbriciola
				local p0 = stone.Position
				local p1 = S.ground(p0 + d * 7) + UP * 1.8
				S.anim(0.6, function(a)
					if stone.Parent then
						stone.CFrame = CFrame.new(p0:Lerp(p1, S.ease.out(a))) * CFrame.Angles(a * 8, 0, 0)
					end
				end, function()
					S.fx("poof", { c = STONE, pos = p1, r = 3 })
					S.show("smoke", p1, { c = STONE, n = 8 })
					S.remove(stone)
				end)
			end, 3)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			sling(ps, item, w)
		end,
	}
end
