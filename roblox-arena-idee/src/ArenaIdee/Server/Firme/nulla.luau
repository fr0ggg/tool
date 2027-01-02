-- NULLA (stella T, trap): il buco nel nulla che ti fa riapparire chissa' dove resta. In piu' sotto il nemico
-- si apre un CERCHIO tutto vuoto, nero col bordo bianco, con accanto un cartello: "QUI NON SUCCEDE NULLA".
-- E infatti... "...". Silenzio. Un grillo: "cri cri". Rotola di traverso un cespuglietto secco, "TUMP", e il
-- cartello si gira tutto fiero: "VISTO? NULLA.". Ma appena tutti si rilassano, il vuoto si riempie di colpo:
-- dal cerchio schizza su una fontana di cubetti bianchi e neri, "...E INVECE TUTTO!", che lo lancia in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NERO = Color3.fromRGB(20, 20, 25)
	local BIANCO = Color3.fromRGB(245, 245, 245)
	local SECCO = Color3.fromRGB(170, 140, 80)
	local R, NC = 4.2, 12

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or NERO
		local cB = item.colors[2] or BIANCO
		local c = G.fxColor(item.fx, cB)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.2
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2 + 0.8, R * 2 + 0.8), color = cB, life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.24, R * 2, R * 2), color = cN, life = L })
		rim.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
		hole.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
		local SP = S.ground(P - side * (R + 2)) + d * 1
		local post = S.part({ size = Vector3.new(0.3, 4, 0.3), color = SECCO, mat = "Wood", life = L, pos = SP + UP * 2 })
		local board = S.part({ size = Vector3.new(3.4, 1.8, 0.2), color = cB, mat = "Wood", life = L })
		local st = { turn = 0 }
		S.loop(function()
			if not board.Parent then
				return false
			end
			board.CFrame = CFrame.lookAt(SP + UP * 4.2, SP + UP * 4.2 - d) * CFrame.Angles(0, st.turn, 0)
			return S.alive(rec)
		end, L)
		S.say(board, "QUI NON SUCCEDE NULLA", cN, 1.2)
		S.warn(P, R, 1.5, c)
		local weed = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = SECCO, mat = "Grass", transp = 0.25, life = L })
		weed.CFrame = CFrame.new(P - side * 14 + UP * 1.1)
		local seen = {}
		S.seq({
			{ 0.5, function()
				S.show("label", P + UP * 5, { tx = "...", c = cB, size = 1 })
			end },
			{ 0.9, function()
				S.show("label", P + side * 3 + UP * 2, { tx = "cri cri", c = Color3.fromRGB(120, 200, 90), size = 0.6 })
				local last = weed.Position
				S.anim(1.3, function(a)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local p = P + side * (-14 + 28 * a) + UP * (1.1 + math.abs(math.sin(a * math.pi * 5)) * 0.8)
					weed.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, -a * 14)
					S.sweep(u, last, p, 1.4, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.fade(weed, 0.2)
				end)
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.turn = math.pi * 2 * a
				end)
				S.say(board, "VISTO? NULLA.", cN, 0.9)
				S.warn(P, R, 0.75, c)
			end },
			{ 2.75, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 9, { tx = "...E INVECE TUTTO!", c = cB, size = 1.4 })
				S.shake(P, 0.5)
				S.hit(u, P, R, 9 * k, { knock = 6, up = 36, fx = item.fx, bag = rec })
				for i = 1, NC do
					local an = i * 2 * math.pi / NC
					local v = Vector3.new(math.cos(an) * (3 + i % 3 * 2), 26 + (i % 4) * 5, math.sin(an) * (3 + i % 3 * 2))
					local b = S.part({ size = Vector3.new(1, 1, 1), color = i % 2 == 0 and cN or cB, life = 1.6 })
					local p0 = P + UP * 0.5
					S.anim(1.4, function(a)
						local t = a * 1.4
						b.CFrame = CFrame.new(p0 + v * t - UP * 30 * t * t) * CFrame.Angles(t * 5, t * 3, 0)
					end, function()
						S.remove(b)
					end)
				end
			end },
			{ 3.6, function()
				S.fade(rim, 0.4)
				S.fade(hole, 0.4)
				S.fade(post, 0.4)
				S.fade(board, 0.4)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "nulla")
		end,
	}
end
