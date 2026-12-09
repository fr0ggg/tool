-- TROMBETTA (stella L, strike): l'onda di rumore che stordisce resta. In piu' accanto a te spunta una
-- TROMBETTA DA FESTA gigante puntata sul nemico che si scalda con tre soffiate: "PE!"... "RE!"... e a ogni
-- nota la campana si allarga come un grammofono (il cerchio e' l'avviso). Alla terza: "PEREPEPEEE!", un
-- muro di note e anelli che lo stordisce e lo spinge via. Per finire gli piove in testa un CAPPELLINO DA
-- FESTA a righe con il pompon: "AUGURI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local YELLOW = Color3.fromRGB(255, 220, 50)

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
			local k = S.mul(item)
			local cF = item.colors[1] or FUCHSIA
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cF)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local side0 = G.flatDir(G.pos(u), P)
				if side0.Magnitude < 0.1 then
					side0 = dir
				end
				local O = S.ground(G.pos(u)) + Vector3.new(-side0.Z, 0, side0.X) * 2.5 + UP * 3.5
				local D = ((P + UP * 2) - O).Unit
				local hcf = CFrame.lookAt(O, O + D) * CFrame.Angles(0, math.pi / 2, 0)
				local L = 2.6
				S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.5, 0.5), color = cY, life = L, cf = hcf * CFrame.new(-1.6, 0, 0) })
				S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.8, 0.8), color = cF, life = L, cf = hcf })
				local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = cY, life = L, cf = hcf * CFrame.new(1.5, 0, 0) })
				local function toot(scale, txt, last)
					if not bell.Parent then
						return
					end
					S.anim(0.18, function(a)
						local s = 1.6 * scale * (1 + 0.25 * math.sin(a * math.pi))
						bell.Size = Vector3.new(0.5 + scale * 0.2, s, s)
						bell.CFrame = hcf * CFrame.new(1.5 + scale * 0.1, 0, 0)
					end)
					S.say(bell, txt, cF, last and 0.8 or 0.4)
					S.show("ring", O + D * 2, { c = cY, r = 1.5 * scale, dur = 0.3 })
					S.show("glyphs", O + D * 2, { tx = "♪♫", c = cF, n = last and 10 or 3, mode = "burst" })
				end
				S.warn(P, 4.5, 1.4, c)
				S.seq({
					{ 0.3, function()
						toot(1.4, "PE!")
					end },
					{ 0.8, function()
						toot(2, "RE!")
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						toot(2.8, "PEREPEPEEE!", true)
						S.fx("cone", { c = cY, dir = D, from = O + D * 2, range = (P - O).Magnitude + 3 })
						S.show("label", P + UP * 7, { tx = "PEREPEPEEE!", c = cF, size = 1.4 })
						S.shake(P, 1)
						local _, list = S.hit(u, P, 4.5, 12 * k, { knock = 26, stun = 0.8, fx = item.fx, bag = rec })
						local t = list and list[1] and list[1].u
						if not t then
							return
						end
						-- il cappellino da festa cade in testa al primo colpito
						local hat = {}
						for i = 1, 3 do
							hat[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.5 - i * 0.4, 1.5 - i * 0.4), color = (i % 2 == 1) and cF or cY, life = 1.8 })
						end
						hat[4] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 1), life = 1.8 })
						local drop = 6
						S.anim(0.3, function(a)
							drop = 6 * (1 - S.ease.bounce(a))
						end, function()
							S.say(hat[4], "AUGURI!", cY, 0.7)
							S.show("confetti", G.pos(t) + UP * 3, { c = cF, c2 = cY, n = 12 })
						end)
						S.loop(function()
							if not (hat[1].Parent and t.alive) then
								for i = 1, 4 do
									S.remove(hat[i])
								end
								return false
							end
							local top = G.pos(t) + UP * ((t.height or 4) * 0.5 + 0.6 + drop)
							for i = 1, 3 do
								hat[i].CFrame = CFrame.new(top + UP * (i - 1) * 0.45) * CFrame.Angles(0, 0, math.pi / 2)
							end
							hat[4].CFrame = CFrame.new(top + UP * 1.4)
							return true
						end, 1.8)
					end },
					{ 2.1, function()
						S.fade(bell, 0.3)
					end },
				})
			end, "trombetta")
		end,
	}
end
