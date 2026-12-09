-- GAME OVER (stella D): attorno al nemico cadono dal cielo, una alla volta, le lettere G-A-M-E-O-V-E-R
-- e si piantano in cerchio come un recinto (ognuna col suo cerchietto: chi ci sta sotto viene
-- schiacciato; la G piomba proprio sul nemico e poi saltella al suo posto). Poi sopra il recinto appare
-- "CONTINUA?" con il conto alla rovescia 3... 2... 1...: chi esce in tempo dal cerchio rosso si salva,
-- chi resta dentro quando il conto finisce viene travolto dalle lettere che crollano tutte verso il
-- centro e resta BLOCCATO.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local WORD = { "G", "A", "M", "E", "O", "V", "E", "R" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local R = 6.5
			local letters = {}
			local center
			S.seq({
				-- 1) le lettere cadono una alla volta in cerchio (mira bloccata qui)
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local foe = S.enemy(u, 50)
					center = foe and S.ground(G.pos(foe)) or S.ground(spot + dir * 16)
					local a0 = math.atan2(-dir.Z, -dir.X)
					for i = 1, #WORD do
						local ang = a0 + (i - 1) * (math.pi * 2 / #WORD)
						local p = S.ground(center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
						local cf = CFrame.lookAt(p + UP * 1.7, Vector3.new(center.X, p.Y + 1.7, center.Z))
						G.after((i - 1) * 0.12, function()
							if not S.alive(rec) then
								return
							end
							-- la prima lettera piomba proprio sul nemico, poi saltella al suo posto nel recinto
							local first = i == 1
							local land = first and center or p
							local lcf = first and (cf - cf.Position + center + UP * 1.7) or cf
							local lr = first and 2.6 or 1.8
							S.warn(land, lr, 0.6, c)
							local b = S.part({ size = Vector3.new(2.2, 3.4, 0.8), color = (i <= 4) and c or BLACK, solid = not first, life = 6.5 })
							b.CFrame = lcf + UP * 30
							letters[#letters + 1] = { part = b, cf = cf }
							local bb = S.say(b, WORD[i], WHITE, 5.5)
							if bb then
								bb.StudsOffset = Vector3.new(0, 0, 0)
								bb.Size = UDim2.new(0, 70, 0, 80)
							end
							S.anim(0.6, function(a)
								if b.Parent then
									b.CFrame = lcf + UP * 30 * (1 - a * a)
								end
							end, function()
								if not S.alive(rec) then
									return
								end
								S.fx("thud", { pos = land, r = lr })
								S.hit(u, land, lr, (first and 6 or 4) * k, { knock = 20, fx = item.fx, bag = rec })
								if first then
									S.show("label", land + UP * 5, { tx = "G!", c = c })
									S.anim(0.35, function(a)
										if b.Parent then
											b.CFrame = lcf:Lerp(cf, a) + UP * (4 * a * (1 - a) * 3)
										end
									end, function()
										if b.Parent then
											b.CanCollide = true
										end
									end)
								end
							end)
						end, "game over")
					end
				end },
				-- 2) CONTINUA? 3... 2... 1...
				{ 2.0, function()
					if not (S.alive(rec) and center) then
						return
					end
					S.say(center + UP * 7, "CONTINUA?", WHITE, 1.2)
					S.show("count", center + UP * 2, { n = 3, tx = "GAME OVER", c = c, h = 5 })
					S.warn(center, R - 1, 3.0, c)
					S.show("glitch", center + UP * 2, { c = c, dur = 3 })
				end },
				-- 3) chi e' rimasto dentro: le lettere crollano verso il centro
				{ 5.0, function()
					if not (S.alive(rec) and center) then
						return
					end
					for i = 1, #letters do
						local L = letters[i]
						if L.part.Parent then
							L.part.CanCollide = false
							local base = L.cf
							S.anim(0.25, function(a)
								if L.part.Parent then
									L.part.CFrame = base * CFrame.new(0, -1.7 * a, -2.5 * a) * CFrame.Angles(-math.rad(85) * a, 0, 0)
								end
							end, function()
								if L.part.Parent then
									S.fade(L.part, 0.8)
								end
							end)
						end
					end
					G.after(0.25, function()
						if not S.alive(rec) then
							return
						end
						local n = S.hit(u, center, R - 1, 12 * k, { knock = 10, stun = 1.4, fx = item.fx, bag = rec })
						S.shake(center, 2)
						S.show("label", center + UP * 5, { tx = (n > 0) and "BLOCCATO!" or "SALVO...", c = c })
					end, "game over")
				end },
			})
		end,
	}
end
