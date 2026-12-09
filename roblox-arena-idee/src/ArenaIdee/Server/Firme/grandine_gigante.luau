-- GRANDINE A PALLE DA TENNIS (stella M, strike): i chicconi cadono dal cielo come sempre. In piu' sopra il
-- nemico arriva un CUCCIOLO-NUVOLA tutto batuffoli bianchi, con una pallina da tennis in bocca: "BAU!", la
-- lascia cadere (cerchio d'avviso), la pallina rimbalza ai piedi del nemico e il cucciolo ci si tuffa sopra a
-- zampe avanti: "PRESA!". Lo fa due volte, poi "BAU BAU!": il tuffo piu' grosso, in una nuvolata che stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(240, 245, 252)
	local EAR = Color3.fromRGB(200, 212, 228)
	local TENNIS = Color3.fromRGB(215, 240, 70)
	local NOSE = Color3.fromRGB(60, 60, 75)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[2] or CLOUD
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 210, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.5
				local body = S.part({ shape = "Ball", size = Vector3.new(4.4, 3.2, 5.2), color = cC, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.6, 2.8), color = cC, life = L })
				local earL = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.8, 1), color = EAR, life = L })
				local earR = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.8, 1), color = EAR, life = L })
				local tail = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cC, life = L })
				local nose = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.5, 0.6), color = NOSE, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = TENNIS, mat = "Fabric", life = L })
				local face = G.flatDir(P, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				-- held = la pallina e' in bocca; wag = velocita' della coda
				local st = { pos = P + UP * 12, held = true, wag = 6 }
				S.fx("poof", { c = cC, pos = st.pos, r = 3 })
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local F = CFrame.lookAt(st.pos, st.pos + face)
					local fl = math.sin(t * 8) * 0.2
					body.CFrame = F
					head.CFrame = F * CFrame.new(0, 1.3, -2.7)
					earL.CFrame = F * CFrame.new(-1.2, 2.3, -2.5) * CFrame.Angles(0, 0, 0.5 + fl)
					earR.CFrame = F * CFrame.new(1.2, 2.3, -2.5) * CFrame.Angles(0, 0, -0.5 - fl)
					nose.CFrame = F * CFrame.new(0, 1.3, -4.1)
					tail.CFrame = F * CFrame.new(math.sin(t * st.wag) * 0.9, 1.2, 2.8)
					if st.held then
						ball.CFrame = F * CFrame.new(0, 0.3, -3.9)
					end
					return S.alive(rec)
				end, L)
				local function fetch(at, big)
					local Q
					S.seq({
						{ at, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local t = (e and e.alive) and e or S.enemy(u, 60)
							Q = S.ground(t and G.pos(t) or P)
							local from = st.pos
							S.anim(0.2, function(a)
								st.pos = from:Lerp(Q + UP * 10, a)
							end)
							S.say(head, big and "BAU BAU!" or "BAU!", TENNIS, 0.6)
							S.warn(Q, big and 5 or 3.4, 0.65, c)
						end },
						{ at + 0.2, function()
							if big or not Q then
								return
							end
							st.held = false
							S.fly(ball, ball.Position, Q + UP * 0.7, 0.22, 0, function()
								S.fly(ball, Q + UP * 0.7, Q + UP * 0.7 + face * 1.5, 0.3, 2.5)
							end)
						end },
						{ at + 0.4, function()
							if not Q then
								return
							end
							st.wag = 22
							local from = st.pos
							S.anim(0.25, function(a)
								st.pos = from:Lerp(Q + UP * 1.8, a * a)
							end)
						end },
						{ at + 0.66, function()
							if not (Q and S.alive(rec) and u.alive) then
								return
							end
							if big then
								S.show("smoke", Q + UP, { c = cC, n = 10 })
								S.show("label", Q + UP * 6, { tx = "CHE BEL GIOCO!", c = TENNIS, size = 1.2 })
								S.fx("poof", { c = cC, pos = Q, r = 5 })
								S.hit(u, Q, 5, 8 * k, { knock = 18, up = 10, stun = 0.6, fx = item.fx, bag = rec })
							else
								S.show("label", Q + UP * 5, { tx = "PRESA!", c = TENNIS, size = 1 })
								S.fx("thud", { pos = Q, r = 2.5 })
								S.hit(u, Q, 3.4, 4 * k, { knock = 8, stun = 0.3, fx = item.fx, bag = rec })
							end
							st.held = true
							st.wag = 6
							local from = st.pos
							S.anim(0.3, function(a)
								st.pos = from:Lerp(Q + UP * 9, S.ease.out(a))
							end)
						end },
					})
				end
				fetch(0.15, false)
				fetch(1.05, false)
				fetch(1.95, true)
				S.seq({
					{ 3.0, function()
						for _, p in ipairs({ body, head, earL, earR, tail, nose, ball }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "cucciolo nuvola")
		end,
	}
end
