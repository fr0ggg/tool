-- TAVOLO DA PICNIC (stella J, build): il tavolo che fa recuperare vita resta. In piu' accanto al nemico
-- cade un tavolo da picnic con la tovaglia a quadretti e la panca lunga: lui ci sta proprio sopra
-- un'estremita'. "PAUSA PRANZO!": dal cielo arriva un cesto da picnic pesantissimo (le ombre sono l'avviso)
-- che piomba sull'altro capo della panca, "TUMP!": la panca fa da altalena e lo catapulta in aria insieme
-- a panini e mele, "OPLA'!". Poi gli piovono addosso piatti e posate: "BUON APPETITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local WICKER = Color3.fromRGB(200, 160, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local c = G.fxColor(item.fx, RED)
			local L = 3.8
			local top = S.part({ size = Vector3.new(3.6, 0.4, 8), color = cW, mat = "Wood", life = L })
			local cloth = S.part({ size = Vector3.new(3.8, 0.1, 8.2), color = RED, mat = "Fabric", life = L })
			local stripe1 = S.part({ size = Vector3.new(3.85, 0.12, 0.8), color = WHITE, mat = "Fabric", life = L })
			local stripe2 = S.part({ size = Vector3.new(3.85, 0.12, 0.8), color = WHITE, mat = "Fabric", life = L })
			local legA = S.part({ size = Vector3.new(3, 2.6, 0.4), color = cW, mat = "Wood", life = L })
			local legB = S.part({ size = Vector3.new(3, 2.6, 0.4), color = cW, mat = "Wood", life = L })
			local plank = S.part({ size = Vector3.new(1.4, 0.4, 9), color = cW, mat = "Wood", life = L })
			local pivot = S.part({ size = Vector3.new(1, 0.9, 0.9), color = item.colors[2] or WOOD, mat = "Wood", life = L })
			local basket = S.part({ size = Vector3.new(2.4, 1.6, 1.8), color = WICKER, mat = "Fabric", transp = 1, life = L })
			local handle = S.part({ size = Vector3.new(0.3, 1.2, 1.9), color = WICKER, mat = "Fabric", transp = 1, life = L })
			local st = { M = nil, d = dir, side = dir, y = 10, th = -0.2, bpos = nil }
			S.loop(function()
				if not top.Parent then
					return false
				end
				if not st.M then
					return true
				end
				local tcf = S.face(st.M + st.side * 2.6 + UP * (2.8 + st.y), st.d)
				top.CFrame = tcf
				cloth.CFrame = tcf * CFrame.new(0, 0.25, 0)
				stripe1.CFrame = tcf * CFrame.new(0, 0.27, -2)
				stripe2.CFrame = tcf * CFrame.new(0, 0.27, 2)
				legA.CFrame = tcf * CFrame.new(0, -1.5, -3)
				legB.CFrame = tcf * CFrame.new(0, -1.5, 3)
				local pcf = S.face(st.M + UP * (0.45 + st.y), st.d)
				pivot.CFrame = pcf
				plank.CFrame = pcf * CFrame.new(0, 0.6, 0) * CFrame.Angles(st.th, 0, 0)
				if st.bpos then
					basket.CFrame = S.face(st.bpos, st.d)
					handle.CFrame = basket.CFrame * CFrame.new(0, 1.2, 0)
				end
				return true
			end, L)
			local P, F
			S.seq({
				{ 0.15, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.d = d
					st.side = Vector3.new(-d.Z, 0, d.X)
					st.M = S.ground(P - d * 4)
					F = S.ground(P - d * 8)
					S.anim(0.35, function(a)
						st.y = 10 * (1 - S.ease.bounce(a))
					end, function()
						S.fx("thud", { pos = st.M, r = 3 })
					end)
					S.say(st.M + st.side * 2.6 + UP * 5, "PAUSA PRANZO!", c, 0.9)
				end },
				{ 0.55, function()
					if not (P and S.alive(rec)) then
						return
					end
					basket.Transparency = 0
					handle.Transparency = 0
					local A = F + UP * 16
					st.bpos = A
					S.warn(P, 3, 0.9, c)
					S.warn(F, 2, 0.9, WICKER)
					S.say(basket, "CESTO IN ARRIVO!", WICKER, 0.7)
					S.anim(0.85, function(a)
						st.bpos = A:Lerp(F + UP * 2.2, a * a)
					end)
				end },
				{ 1.45, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", F + UP * 5, { tx = "TUMP!", c = WICKER, size = 1 })
					S.anim(0.12, function(a)
						st.th = -0.2 + 0.75 * a
					end)
					S.show("label", P + UP * 6, { tx = "OPLA'!", c = c, size = 1.2 })
					S.show("props", P + UP * 3, { mode = "ball", c = RED, c2 = Color3.fromRGB(240, 200, 120), n = 10, size = 0.7 })
					S.hit(u, P, 3, 9 * k, { knock = 6, up = 45, fx = item.fx, bag = rec })
					S.warn(P, 4, 0.8, WHITE)
				end },
				{ 2.3, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("props", P + UP * 8, { c = WHITE, c2 = Color3.fromRGB(190, 190, 200), n = 12, size = 0.6 })
					S.show("label", P + UP * 6, { tx = "BUON APPETITO!", c = WHITE, size = 1.1 })
					S.hit(u, P, 4, 4 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
					S.anim(0.3, function(a)
						st.th = 0.55 - 0.75 * a
					end)
				end },
				{ 3.0, function()
					S.anim(0.6, function(a)
						st.y = -6 * a * a
						if st.bpos then
							st.bpos = st.bpos - UP * 0.15
						end
					end)
				end },
			})
		end,
	}
end
