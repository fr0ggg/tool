-- COLLANA DI PERLE (stella S, trap): il filo che si rompe e sparge perle scivolose resta. In piu' due
-- PERLONE con gli occhietti prendono i capi di una collana lunghissima ai lati del nemico e giocano a
-- SALTARE LA CORDA con lui in mezzo: "UNO!"... "DUE!", la corda di perle gira e gli passa sotto i piedi
-- (ogni volta il cerchio avvisa). Poi "DOPPIO GIRO!": la corda gira velocissima, lo sgambetta e lo fa
-- volare, e i due perloni saltellano contenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PEARL = Color3.fromRGB(245, 240, 230)
	local CREAM = Color3.fromRGB(240, 225, 195)
	local EYE = Color3.fromRGB(30, 30, 35)
	local M = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PEARL
				local cC = item.colors[2] or CREAM
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4.6
				local ends, eyes, rope = {}, {}, {}
				for i = 1, 2 do
					ends[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cP, mat = "Glass", life = L })
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L })
					eyes[i + 2] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = EYE, life = L })
				end
				for i = 1, M do
					rope[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (i % 2 == 0) and cC or cP, mat = "Glass", life = L })
				end
				local base = { P - side * 6, P + side * 6 }
				-- th = giro della corda (0 in alto, pi sotto i piedi), drop = perlone in arrivo dal cielo, hop = saltelli
				local st = { th = 0, drop = 10, hop = 0 }
				S.loop(function(dt, t)
					if not rope[1].Parent then
						return false
					end
					local hand = {}
					for i = 1, 2 do
						local bob = math.abs(math.sin(t * 6 + i)) * 0.3 + st.hop * math.abs(math.sin(t * 10 + i * 1.5))
						local p = base[i] + UP * (1.3 + st.drop + bob)
						ends[i].CFrame = CFrame.new(p)
						local f = -side * (i == 1 and -1 or 1)
						eyes[i].CFrame = CFrame.new(p + f * 1.15 + UP * 0.4 - d * 0.45)
						eyes[i + 2].CFrame = CFrame.new(p + f * 1.15 + UP * 0.4 + d * 0.45)
						hand[i] = p + UP * 1.2
					end
					for i = 1, M do
						local s = i / (M + 1)
						local h = 3.2 * math.sin(math.pi * s)
						local off = (UP * math.cos(st.th) + d * math.sin(st.th)) * h
						rope[i].CFrame = CFrame.new(hand[1]:Lerp(hand[2], s) + off)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.drop = 10 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P, r = 3 })
				end)
				S.say(P + UP * 7, "SALTIAMO LA CORDA!", cP, 0.8)
				local function turn(t0, tx, dmg)
					S.seq({
						{ t0, function()
							S.warn(P, 3.2, 0.6, c)
							S.anim(1.2, function(a)
								st.th = a * math.pi * 2
							end)
						end },
						{ t0 + 0.6, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 6, { tx = tx, c = cC, size = 0.9 })
								S.hit(u, P, 3.2, dmg, { knock = 0, slow = 1, fx = item.fx, bag = rec })
							end
						end },
					})
				end
				turn(0.5, "UNO!", 3 * k)
				turn(1.7, "DUE!", 3 * k)
				S.seq({
					{ 2.9, function()
						S.say(P + UP * 7, "DOPPIO GIRO!", c, 0.8)
						S.warn(P, 3.6, 0.8, c)
					end },
					{ 3.2, function()
						S.anim(0.9, function(a)
							st.th = a * a * math.pi * 4
						end)
					end },
					{ 3.98, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SGAMBETTO!", c = cP, size = 1.2 })
						S.show("props", P + UP, { mode = "ball", c = cP, n = 8, size = 0.5 })
						S.hit(u, P, 3.6, 9 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
						st.hop = 1.2
					end },
					{ 4.2, function()
						for i = 1, M do
							S.fade(rope[i], 0.3)
						end
						for i = 1, 4 do
							S.fade(eyes[i], 0.3)
						end
						S.fade(ends[1], 0.3)
						S.fade(ends[2], 0.3)
					end },
				})
			end, "collana_perle")
		end,
	}
end
