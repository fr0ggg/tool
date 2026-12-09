-- PALLINA DA TENNIS (stella G, lancio): tra te e il nemico si stende una rete bianca. "SERVIZIO!": la
-- pallina sale, parte e cade sul cerchio giallo ai piedi del nemico, rimbalza, torna da te e la ribatti
-- ("TOC!"). Ogni scambio e' piu' veloce e sopra il campo compare il punteggio: "15-0", "30-0", "40-0".
-- Al quarto colpo la pallina diventa enorme e arriva la schiacciata: "ACE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local LIME = Color3.fromRGB(210, 240, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.4
			rec.expires = G.now() + 5.4
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or LIME)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, color = item.colors[1] or LIME, mat = "Fabric", life = 5.3,
				cf = CFrame.new(G.pos(u) + UP * 3) })
			local net, tape
			local P, d
			local function hand()
				return G.pos(u) + d * 1.5 + UP * 1.5
			end
			local SHOTS = {
				{ t = 0.8, arc = 7, dmg = 4, score = "15-0" },
				{ t = 0.7, arc = 5, dmg = 4, score = "30-0" },
				{ t = 0.6, arc = 4, dmg = 5, score = "40-0" },
				{ t = 0.55, arc = 12, dmg = 11, score = "ACE!", smash = true },
			}
			local shot
			shot = function(i)
				local s = SHOTS[i]
				if not (s and S.alive(rec) and u.alive and ball.Parent) then
					S.fade(ball, 0.3)
					return
				end
				local e = S.enemy(u, 55)
				local T = e and S.ground(G.pos(e)) or P
				local R = s.smash and 4.5 or 3
				S.warn(T, R, s.t, c)
				if s.smash then
					ball.Size = Vector3.new(3.5, 3.5, 3.5) * sz
					S.show("label", hand() + UP * 3, { tx = "SCHIACCIATA!", c = c, size = 0.9 })
				else
					S.say(u.model, "TOC!", WHITE, 0.5)
				end
				S.fly(ball, hand(), T + UP * (R * 0.25 + 0.4), s.t, s.arc, function()
					if not S.alive(rec) then
						return
					end
					S.fx("thud", { pos = T, r = R })
					S.show("label", T + UP * 6, { tx = s.score, c = s.smash and c or WHITE, size = s.smash and 1.4 or 0.8 })
					S.hit(u, T, R, s.dmg * k, { knock = s.smash and 45 or 10, up = s.smash and 25 or 0, fx = item.fx, bag = rec })
					if s.smash then
						S.shake(T, 1)
						S.show("confetti", T + UP * 2, { c = c, c2 = WHITE, n = 12 })
						S.fade(ball, 0.4)
						return
					end
					-- rimbalza e torna da te
					S.fly(ball, ball.Position, hand(), 0.35, 4, function()
						shot(i + 1)
					end)
				end, 2)
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
					d = G.flatDir(G.pos(u), P)
					local mid = S.ground((G.pos(u) + P) / 2)
					net = S.part({ size = Vector3.new(12, 2.4, 0.15), color = WHITE, mat = "Fabric", transp = 0.45, life = 5.2,
						cf = S.face(mid + UP * 1.2, d) })
					tape = S.part({ size = Vector3.new(12.2, 0.3, 0.25), color = WHITE, life = 5.2, cf = S.face(mid + UP * 2.5, d) })
					S.fx("build", { pos = mid, r = 4, c = WHITE })
					ball.CFrame = CFrame.new(hand())
				end },
				-- servizio: la pallina sale sopra la testa
				{ 0.3, function()
					S.say(u.model, "SERVIZIO!", c, 0.7)
					local h = hand()
					S.fly(ball, h, h + UP * 5, 0.35, 0)
				end },
				{ 0.7, function()
					shot(1)
				end },
				{ 5, function()
					if net then
						S.fade(net, 0.3)
						S.fade(tape, 0.3)
					end
				end },
			})
		end,
	}
end
