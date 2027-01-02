-- PANE CARASAU (stella P, throw): la sfoglia croccante che vola curva resta. In piu' sopra il nemico si
-- impila una torre di tre SFOGLIE GIGANTI, sottili come carta: "CARTA DA MUSICA!". E infatti suonano: una
-- dopo l'altra gli cadono in testa (ogni sfoglia ha il suo cerchio) e si frantumano in briciole, ogni
-- schianto una nota piu' alta: "CRIC! DO", "CROC! MI", "CRUNCH! SOL". Accordo finito, dal nulla un
-- applauso di briciole: "BIS!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 190, 130)
	local TOAST = Color3.fromRGB(190, 140, 80)
	local NOTES = { { "CRIC! DO", 3 }, { "CROC! MI", 3 }, { "CRUNCH! SOL", 8 } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BREAD
			local cT = item.colors[2] or TOAST
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 160))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.2
				local sheets = {}
				for i = 1, 3 do
					local D = 5 + i
					sheets[i] = {
						p = S.part({ shape = "Cylinder", size = Vector3.new(0.3, D, D), color = cB, mat = "Sand", life = L }),
						spot = S.part({ shape = "Cylinder", size = Vector3.new(0.34, D * 0.35, D * 0.35), color = cT, mat = "Sand", life = L }),
						y = 11 + (3 - i) * 1.2, r = D / 2, drop = false,
					}
				end
				S.loop(function(dt, t)
					if not sheets[3].p.Parent then
						return false
					end
					for i = 1, 3 do
						local s = sheets[i]
						if s.p.Parent then
							local cf = CFrame.new(P + UP * s.y) * CFrame.Angles(0, t * (1 + i * 0.3), math.pi / 2) * CFrame.Angles(math.sin(t * 3 + i) * 0.06, 0, 0)
							s.p.CFrame = cf
							s.spot.CFrame = cf * CFrame.new(0, s.r * 0.35, s.r * 0.2)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 16, "CARTA DA MUSICA!", cT, 0.7)
				S.show("glyphs", P + UP * 12, { tx = "♪♫", c = cT, mode = "orbit", n = 6, r = 4, dur = 0.8 })
				for i = 1, 3 do
					local s = sheets[i]
					local T = 0.7 + (i - 1) * 0.6
					S.seq({
						{ T - 0.6, function()
							S.warn(P, s.r * 0.8, 0.6, c)
						end },
						{ T - 0.25, function()
							local from = s.y
							S.anim(0.25, function(a)
								s.y = from + (0.5 - from) * a * a
							end)
						end },
						{ T, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (5 + i), { tx = NOTES[i][1], c = cT, size = 0.8 + i * 0.15 })
							S.show("glyphs", P + UP * 2, { tx = "♪", c = cB, mode = "rise", n = 2 + i, r = 2, dur = 0.6 })
							S.show("props", P + UP, { c = cB, n = 6 + i * 2, mode = "wedge", size = 0.6 })
							S.fx("thud", { pos = P, r = s.r * 0.8 })
							local last = i == 3
							S.hit(u, P, s.r * 0.8, NOTES[i][2] * k, { knock = last and 14 or 3, up = last and 10 or 0, stun = last and nil or 0.25, fx = item.fx, bag = rec })
							s.p:Destroy()
							s.spot:Destroy()
						end },
					})
				end
				S.seq({
					{ 2.4, function()
						S.show("label", P + UP * 8, { tx = "BIS!", c = cB, size = 1.1 })
						S.show("confetti", P + UP * 4, { c = cB, c2 = cT, n = 12 })
					end },
				})
			end, "pane_carasau")
		end,
	}
end
