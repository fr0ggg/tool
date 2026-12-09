-- BLOCCO DI CEMENTO (stella Q, throw): il blocco pesante coi buchi che vola sul nemico resta. In piu' parte
-- un secondo blocchetto di piatto, rasoterra, e fa il "RIMBALZELLO!" sul pavimento come un sasso sull'acqua:
-- "TIC!", "TIC!", con gli anelli che si allargano a ogni rimbalzo (ogni punto ha il suo cerchio), e l'ultimo
-- balzo gli arriva addosso, "TONK!". Poi il blocco si gira, i due buchi lo guardano come occhioni: "3 RIMBALZI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 145)
	local DARK = Color3.fromRGB(45, 45, 48)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or GREY
				local c = G.fxColor(item.fx, Color3.fromRGB(110, 190, 255))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				O = O + d * 3
				local A1 = O:Lerp(P, 0.42)
				local A2 = O:Lerp(P, 0.74)
				local L = 3.3
				local blk = S.part({ size = Vector3.new(2.6, 1.3, 1.3), color = cB, mat = "Concrete", life = L })
				local h1 = S.part({ size = Vector3.new(0.8, 0.06, 0.8), color = DARK, life = L })
				local h2 = S.part({ size = Vector3.new(0.8, 0.06, 0.8), color = DARK, life = L })
				S.loop(function()
					if not blk.Parent then
						return false
					end
					h1.CFrame = blk.CFrame * CFrame.new(-0.6, 0.66, 0)
					h2.CFrame = blk.CFrame * CFrame.new(0.6, 0.66, 0)
					return true
				end, L)
				S.say(O + UP * 4, "RIMBALZELLO!", c, 0.7)
				S.warn(A1, 2.6, 0.6, c)
				S.warn(A2, 2.6, 1.0, c)
				S.warn(P, 3.2, 1.45, c)
				local function skip(at, n)
					if not (S.alive(rec) and u.alive) then
						return false
					end
					S.show("ring", at + UP * 0.2, { c = c, n = n, r = 3 })
					S.show("label", at + UP * 4, { tx = "TIC!", c = cB, size = 0.7 })
					S.hit(u, at, 2.6, 2 * k, { knock = 6, fx = item.fx, bag = rec })
					return true
				end
				blk.CFrame = CFrame.new(O + UP * 1.2)
				S.fly(blk, O + UP * 1.2, A1 + UP * 0.7, 0.6, 2.5, function()
					if not skip(A1, 1) then
						return
					end
					S.fly(blk, A1 + UP * 0.7, A2 + UP * 0.7, 0.4, 1.8, function()
						if not skip(A2, 2) then
							return
						end
						S.fly(blk, A2 + UP * 0.7, P + UP * 0.7, 0.45, 2.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5.5, { tx = "TONK!", c = cB, size = 1.2 })
							S.show("ring", P + UP * 0.2, { c = c, n = 3, r = 5 })
							S.fx("thud", { pos = P, r = 3 })
							S.hit(u, P, 3.2, 9 * k, { knock = 20, up = 6, stun = 0.5, fx = item.fx, bag = rec })
							-- si alza in piedi: i due buchi diventano occhioni che guardano chi l'ha lanciato
							local look = CFrame.lookAt(P + UP * 1.3, P + UP * 1.3 - d) * CFrame.Angles(-math.pi / 2, 0, 0)
							S.anim(0.3, function(a)
								blk.CFrame = CFrame.new(P + UP * (0.7 + 0.6 * a)):Lerp(look, S.ease.back(a))
							end, function()
								S.say(blk, "3 RIMBALZI!", c, 0.8)
								S.anim(0.5, function(a)
									blk.CFrame = look + UP * (1.2 * math.abs(math.sin(a * math.pi * 2)))
								end)
								S.fade(blk, 1.2)
								S.fade(h1, 1.2)
								S.fade(h2, 1.2)
							end)
						end, 1)
					end)
				end)
			end, "blocco_cemento")
		end,
	}
end
