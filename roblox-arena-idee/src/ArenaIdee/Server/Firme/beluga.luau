-- BELUGA (stella H, colpo): il canto che stordisce parte come sempre. In piu' accanto a te nuota nell'aria
-- un beluga: la sua fronte tonda si gonfia e ballonzola ("UIII-UUU!") e lui soffia un ANELLO DI BOLLE che
-- vola verso il nemico e gli cade attorno come un cerchio da lancio. L'anello si stringe "STRIZZ!" e lo
-- blocca; poi il beluga fa la nota piu' acuta e tutte le bolle scoppiano insieme: "POP-POP-POP!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local BUBBLE = Color3.fromRGB(170, 225, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 15) }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, BUBBLE)
			local body = S.model(item, { height = 2.6 })
			S.remove(body, 3.8)
			local side = u.root.CFrame.RightVector
			local st = { look = dir, melon = 1, R = 1, ring = nil, P = nil }
			local melon = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = item.colors[1] or WHITE, life = 3.8 })
			local bubbles = {}
			for i = 1, 8 do
				bubbles[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, transp = 0.45, life = 3.6 })
			end
			S.loop(function(dt, t)
				if not (body.Parent and S.alive(rec)) or t > 3.6 then
					return false
				end
				local base = G.pos(u) + side * 4 + UP * (3 + math.sin(t * 3) * 0.4)
				local cf = S.face(base, st.look)
				S.place(body, cf)
				local s = 1.4 * st.melon
				melon.Size = Vector3.new(s, s * 0.9, s)
				melon.CFrame = cf * CFrame.new(0, 0.9, -1.4)
				local ctr = st.ring or (cf * CFrame.new(0, 0.3, -2.4)).Position
				for i = 1, 8 do
					local a = i * math.pi / 4 + t
					if bubbles[i].Parent then
						bubbles[i].CFrame = CFrame.new(ctr + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R)
					end
				end
				return true
			end, 3.7)
			S.seq({
				-- la fronte si gonfia: mira bloccata
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					st.P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 16)
					st.look = G.flatDir(G.pos(u) + side * 4, st.P)
					S.say(body, "UIII-UUU!", c, 0.7)
					S.anim(0.6, function(a)
						st.melon = 1 + 0.6 * math.sin(a * math.pi) + math.sin(a * 40) * 0.08
					end)
					S.warn(st.P, 4, 1.7, c)
				end },
				-- soffia l'anello
				{ 0.85, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					local from = (S.cf(body) * CFrame.new(0, 0.3, -2.4)).Position
					local to = st.P + UP * 1
					S.anim(0.6, function(a)
						st.ring = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 4
						st.R = 1 + 3 * a
					end)
					S.show("ring", from, { c = c, r = 2 })
				end },
				-- STRIZZ!
				{ 1.6, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.3, function(a)
						st.R = 4 - 2.4 * S.ease.back(a)
					end)
					S.show("label", st.P + UP * 5, { tx = "STRIZZ!", c = c, size = 0.9 })
					S.hit(u, st.P, 4, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
					S.warn(st.P, 4.5, 0.6, WHITE)
				end },
				-- la nota acuta: scoppiano tutte
				{ 2.25, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.say(body, "IIIIII!", WHITE, 0.6)
					S.show("ring", st.P + UP, { c = WHITE, r = 5 })
					S.show("label", st.P + UP * 6, { tx = "POP-POP-POP!", c = c, size = 1.1 })
					for i = 1, 8 do
						if bubbles[i].Parent then
							S.fx("pop", { c = c, pos = bubbles[i].Position, r = 1 })
							S.remove(bubbles[i])
						end
					end
					S.hit(u, st.P, 4.5, 8 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					if body.Parent then
						S.say(body, "CLIK!", c, 0.5)
						S.fade(body, 0.6)
						S.fade(melon, 0.6)
					end
				end },
			})
		end,
	}
end
