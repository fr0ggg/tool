-- TOFU (stella P, build): il muro di cubi tremolanti che fa rimbalzare i colpi resta. In piu' un CUBO DI
-- TOFU gigante con gli occhietti si mette in marcia verso il nemico tremolando come una gelatina: non ha
-- gambe, quindi avanza a forza di ballonzoli, "BLOB... BLOB...". Arrivato prende la rincorsa e gli si
-- siede addosso (il cerchio e' l'avviso): "SPLAT!". Poi trema cosi' forte che si taglia da solo "A
-- CUBETTI!": otto cubetti schizzano via rimbalzando tutto attorno (anello d'avviso) e colpiscono chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 248, 235)
	local CREAM = Color3.fromRGB(235, 225, 195)
	local INK = Color3.fromRGB(30, 30, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cC = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 240, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 3)
				local Q = P - d * 4.5
				local L = 3.4
				local Z = 4.4
				local cube = S.part({ size = Vector3.new(Z, Z, Z), color = cW, mat = "SmoothPlastic", life = L })
				local e1 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = INK, life = L })
				local e2 = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = INK, life = L })
				local mouth = S.part({ size = Vector3.new(1, 0.2, 0.1), color = INK, life = L })
				local st = { pos = A, y = 0, sq = 1, jig = 0.18, show = true }
				S.loop(function(dt, t)
					if not cube.Parent then
						return false
					end
					local s = st.sq + math.sin(t * 14) * st.jig
					local h = Z / s
					cube.Size = Vector3.new(Z * s, h, Z * s)
					local F = S.face(st.pos + UP * (h / 2 + st.y), d)
					cube.CFrame = F
					e1.CFrame = F * CFrame.new(-0.8, h * 0.18, -Z * s / 2)
					e2.CFrame = F * CFrame.new(0.8, h * 0.18, -Z * s / 2)
					mouth.CFrame = F * CFrame.new(0, -h * 0.1, -Z * s / 2)
					return S.alive(rec)
				end, L)
				S.fx("build", { c = cW, pos = A, r = 3 })
				S.say(A + UP * 6, "BLOB... BLOB...", cC, 0.8)
				S.anim(1.05, function(a)
					st.pos = A:Lerp(Q, a)
					st.y = math.abs(math.sin(a * math.pi * 4)) * 0.6
				end)
				S.seq({
					{ 0.9, function()
						S.warn(P, 3.8, 0.75, c)
						st.jig = 0.05
						S.anim(0.2, function(a)
							st.sq = 1 + 0.35 * a
						end)
					end },
					{ 1.1, function()
						S.anim(0.5, function(a)
							st.sq = 1.35 - 0.6 * math.sin(a * math.pi)
							st.pos = Q:Lerp(P, a)
							st.y = 6 * math.sin(a * math.pi)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLAT!", c = cC, size = 1.2 })
						S.fx("thud", { pos = P, r = 3.8 })
						S.hit(u, P, 3.8, 8 * k, { stun = 0.6, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.sq = 1 + 0.5 * (1 - S.ease.elastic(a))
						end)
						st.jig = 0.3
					end },
					{ 1.75, function()
						S.say(P + UP * 7, "A CUBETTI!", cC, 0.6)
						S.warn(P, 6.5, 0.6, c)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, p in ipairs({ cube, e1, e2, mouth }) do
							p:Destroy()
						end
						for i = 1, 8 do
							local a = i * math.pi / 4
							local b = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = (i % 2 == 0) and cC or cW, mat = "SmoothPlastic", cf = CFrame.new(P + UP * 1.5), life = 1.2 })
							S.fly(b, P + UP * 1.5, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5) + UP * 0.8, 0.35, 3, nil, 1)
							S.fade(b, 1.1)
						end
						S.hit(u, P, 6.5, 4 * k, { knock = 12, fx = item.fx, bag = rec })
					end },
				})
			end, "tofu")
		end,
	}
end
