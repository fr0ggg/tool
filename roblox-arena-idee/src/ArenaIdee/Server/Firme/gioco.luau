-- GIOCO (stella T, throw): giochiamo! la palla rimbalza da un nemico all'altro, come sempre. In piu' accanto
-- al nemico salta fuori un amichetto tondo che gioca alle BELLE STATUINE: canticchia "LA LA LA..." (il
-- cerchio e' l'avviso) e poi grida "STATUINE!": il nemico resta di pietra, grigio e immobile, su un
-- piedistallo che gli spunta sotto i piedi. L'amichetto gli gira davanti e lo osserva, "MMM... BELLA!",
-- poi "HAI RESPIRATO! FUORI!": da' una spinta al piedistallo, che parte di scatto e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 60)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local BLUE = Color3.fromRGB(60, 120, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local STONE = Color3.fromRGB(170, 170, 175)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.5
			rec.expires = G.now() + 3.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cols = { item.colors[1] or RED, item.colors[2] or YELLOW, item.colors[3] or BLUE }
				local c = G.fxColor(item.fx, cols[1])
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local plinth = S.part({ size = Vector3.new(3.6, 1.4, 3.6), color = STONE, mat = "Marble", life = L })
				local band = S.part({ size = Vector3.new(3.9, 0.3, 3.9), color = cols[3], life = L })
				local kid = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cols[2], life = L })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L }),
				}
				-- y: salita del piedistallo; push: piedistallo spinto via; ka: angolo dell'amichetto attorno al nemico
				local st = { y = -1.5, push = 0, ka = 0, hop = 1 }
				S.loop(function(dt, t)
					if not kid.Parent then
						return false
					end
					local B = P + d * (st.push * 10) + UP * (0.7 + st.y)
					plinth.CFrame = S.face(B, d)
					band.CFrame = S.face(B + UP * 0.55, d)
					local a = st.ka
					local K = P + (side * math.cos(a) - d * math.sin(a)) * 6
					local hop = math.abs(math.sin(t * 7)) * 0.7 * st.hop
					local C = CFrame.lookAt(K + UP * (1.1 + hop), P + UP * (1.1 + hop))
					kid.CFrame = C
					eyes[1].CFrame = C * CFrame.new(-0.4, 0.35, -1)
					eyes[2].CFrame = C * CFrame.new(0.4, 0.35, -1)
					return S.alive(rec)
				end, L)
				S.say(kid, "LA LA LA...", cols[2], 0.8)
				S.show("glyphs", kid, { tx = "♪♫", c = cols[3], n = 5, mode = "orbit", r = 2 })
				S.warn(P, 3.5, 0.6, c)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.hop = 0
						S.show("label", P + UP * 7, { tx = "STATUINE!", c = cols[1], size = 1.3 })
						S.anim(0.2, function(a)
							st.y = -1.5 + 1.5 * a
						end)
						local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "freeze", 1.4, 1, u)
							S.show("tint", list[j].u, { c = STONE, dur = 1.3 })
						end
					end },
					{ 0.85, function()
						st.hop = 1
						S.anim(0.45, function(a)
							st.ka = 1.2 * S.ease.inOut(a)
						end)
						S.say(kid, "MMM... BELLA!", cols[2], 0.6)
					end },
					{ 1.3, function()
						-- se nel frattempo e' stato spinto via, il gioco lo segue
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.say(kid, "HAI RESPIRATO! FUORI!", cols[1], 0.7)
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.35, function(a)
							st.push = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "FUORI!", c = cols[3], size = 1.4 })
						S.shake(P, 0.3)
						local opts = { knock = 22, up = 8, stun = 0.3, fx = item.fx, bag = rec }
						-- la statuina era bloccata sul piedistallo: se e' scivolata un po' via, la spinta la trova lo stesso
						if S.hit(u, P, 3.5, 10 * k, opts) == 0 and e and e.alive and (G.pos(e) - P).Magnitude < 12 then
							S.hitOne(u, e, 10 * k, opts)
						end
					end },
					{ 2.4, function()
						S.show("confetti", kid, { n = 14 })
						S.say(kid, "RIGIOCHIAMO?", cols[2], 0.6)
					end },
					{ 2.8, function()
						for _, p in ipairs({ plinth, band, kid, eyes[1], eyes[2] }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "gioco")
		end,
	}
end
