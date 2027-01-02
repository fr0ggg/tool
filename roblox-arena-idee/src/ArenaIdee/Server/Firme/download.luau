-- DOWNLOAD (stella L, strike): la pioggia di file sui nemici resta. In piu' sopra il nemico compare una
-- FRECCIA gigante a blocchetti che punta in giu', e sotto di lui un vassoio luminoso (il cerchio e' l'avviso).
-- La freccia pompa tre volte, "33%"... "66%"... "99%"..., e a ogni spinta gli cade in testa un foglio.
-- Poi "SCARICATO!": la freccia intera si pianta nel vassoio e lo fa saltare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 210, 110)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(60, 70, 90)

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
			local cA = item.colors[1] or GREEN
			local cB = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local base = S.face(P, d)
				-- vassoio: fondo + due sponde
				local tray = {
					S.part({ size = Vector3.new(7, 0.3, 7), color = c, neon = true, transp = 0.45, life = L, cf = base * CFrame.new(0, 0.15, 0) }),
					S.part({ size = Vector3.new(0.5, 1.4, 7), color = c, neon = true, transp = 0.3, life = L, cf = base * CFrame.new(-3.5, 0.7, 0) }),
					S.part({ size = Vector3.new(0.5, 1.4, 7), color = c, neon = true, transp = 0.3, life = L, cf = base * CFrame.new(3.5, 0.7, 0) }),
				}
				-- freccia a blocchetti: asta + tre righe della punta
				local arrow = {
					{ S.part({ size = Vector3.new(1.6, 4, 1.6), color = cA, life = L }), 4.2 },
					{ S.part({ size = Vector3.new(5, 1, 1.6), color = cA, life = L }), 1.7 },
					{ S.part({ size = Vector3.new(3.2, 1, 1.6), color = cA, life = L }), 0.7 },
					{ S.part({ size = Vector3.new(1.4, 1, 1.6), color = cA, life = L }), -0.3 },
				}
				local st = { y = 22, push = 0 }
				S.loop(function(dt, t)
					if not arrow[1][1].Parent then
						return false
					end
					local bob = math.sin(t * 5) * 0.3
					for i = 1, #arrow do
						arrow[i][1].CFrame = base * CFrame.new(0, st.y - st.push + arrow[i][2] + bob, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.y = 22 - 10 * S.ease.out(a)
				end)
				S.warn(P, 3.5, 1.5, c)
				S.say(P + UP * 16, "DOWNLOAD...", cA, 0.8)
				local function sheet(n)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (14 + n), { tx = tostring(n * 33) .. "%", c = cA, size = 0.8 + n * 0.2 })
					S.anim(0.12, function(a)
						st.push = math.sin(a * math.pi) * 2
					end)
					local f = S.part({ size = Vector3.new(1.8, 0.12, 2.4), color = cB, life = 0.8 })
					local line = S.part({ size = Vector3.new(1.2, 0.14, 0.25), color = INK, life = 0.8 })
					S.anim(0.3, function(a)
						local cf = CFrame.new(P + UP * (9 - 8 * a * a)) * CFrame.Angles(a * 3, a * 5, 0)
						f.CFrame = cf
						line.CFrame = cf * CFrame.new(0, 0.02, -0.5)
					end, function()
						S.hit(u, P, 3.5, 3 * k, { knock = 4, fx = item.fx, bag = rec })
						S.fade(f, 0.3)
						S.fade(line, 0.3)
					end)
				end
				S.seq({
					{ 0.5, function()
						sheet(1)
					end },
					{ 0.85, function()
						sheet(2)
					end },
					{ 1.2, function()
						sheet(3)
					end },
					{ 1.4, function()
						S.warn(P, 4.5, 0.65, c)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.y = 12 - 12 * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 8, { tx = "SCARICATO!", c = cA, size = 1.4 })
							S.show("ring", P + UP * 0.5, { c = cA, r = 4.5, n = 3 })
							S.fx("thud", { pos = P, r = 4.5 })
							S.shake(P, 0.5)
							S.hit(u, P, 4.5, 9 * k, { knock = 12, up = 16, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.4, function()
						S.anim(0.45, function(a)
							st.y = 24 * a * a
						end)
						for i = 1, #tray do
							S.fade(tray[i], 0.5)
						end
					end },
					{ 2.8, function()
						for i = 1, #arrow do
							if arrow[i][1].Parent then
								S.fade(arrow[i][1], 0.3)
							end
						end
					end },
				})
			end, "download")
		end,
	}
end
