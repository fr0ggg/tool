-- PORTAEREI (stella F, evocazione): davanti a te emerge dal prato il ponte grigio di una portaerei, con la
-- torretta e la striscia di lancio accesa. I tre caccia si mettono in fila in fondo alla pista e partono
-- uno alla volta con uno sbuffo di vapore della catapulta ("LANCIO!"): ognuno, appena decollato, sgancia
-- una bomba sul cerchio rosso che si e' acceso sotto il nemico, poi resta in cielo a combattere per te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(130, 135, 145)
	local DARK = Color3.fromRGB(80, 85, 95)
	local STEAM = Color3.fromRGB(235, 240, 245)
	local DECK_H = 1.2

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 14
			rec.expires = G.now() + 14
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local L = 22
			local back = S.ground(G.pos(u) + dir * 3 + Vector3.new(-dir.Z, 0, dir.X) * 5)
			local front = back + dir * L
			local mid = (back + front) / 2
			local deck = S.part({ size = Vector3.new(7, DECK_H, L), color = cols[1] or GREY, mat = "Metal", life = 5 })
			local stripe = S.part({ size = Vector3.new(0.4, 0.1, L - 2), color = cols[3] or Color3.new(1, 1, 1), neon = true, life = 5 })
			local tower = S.part({ size = Vector3.new(2, 4, 4), color = cols[2] or DARK, mat = "Metal", life = 5 })
			local function place(sink)
				local base = S.face(mid - UP * sink, dir)
				deck.CFrame = base * CFrame.new(0, DECK_H / 2, 0)
				stripe.CFrame = base * CFrame.new(0, DECK_H + 0.05, 0)
				tower.CFrame = base * CFrame.new(3.2, DECK_H + 2, 2)
			end
			place(DECK_H + 4.5)
			S.anim(0.4, function(a)
				place((DECK_H + 4.5) * (1 - S.ease.out(a)))
			end)
			S.shake(mid, 0.6)
			S.fx("geyser", { pos = mid, r = 4, c = Color3.fromRGB(90, 160, 230) })
			local jets = {}
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				for i = 1, 3 do
					local j = S.summon(u, item, { pos = back - dir * (i - 1) * 2.5, atk = "fly", life = 12, rec = rec })
					if j then
						S.hold(j, 3.5)
						j.hover = DECK_H
						j.facing = dir
						jets[i] = j
					end
				end
				S.say(tower, "PRONTI AL LANCIO!", Color3.new(1, 1, 1), 1)
			end, "portaerei caccia")
			local function launch(i)
				local j = jets[i]
				if not (S.alive(rec) and u.alive and j and j.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = e and S.ground(G.pos(e)) or S.ground(front + dir * 14)
				S.warn(E, 5, 1, Color3.fromRGB(255, 70, 50))
				S.show("smoke", back + UP * 1.5, { c = STEAM, n = 6 })
				S.show("label", back + UP * 4, { tx = "LANCIO!", c = STEAM, size = 0.9 })
				local p0 = back
				S.anim(0.45, function(a)
					if j.alive then
						j.pos = p0:Lerp(front, a * a)
					end
				end, function()
					if not j.alive then
						return
					end
					if j.model then
						S.fx("jet", { model = j.model, time = 0.6 })
					end
					local from = front
					S.anim(0.5, function(a)
						if j.alive then
							j.pos = S.ground(from:Lerp(E, a))
							j.hover = DECK_H + a * 7
							j.facing = G.flatDir(from, E)
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.boom(u, E, 5, 6 * k, { knock = 35, up = 15, fx = item.fx, bag = rec })
						S.release(j)
					end)
				end)
			end
			S.seq({
				{ 0.6, function() launch(1) end },
				{ 1.3, function() launch(2) end },
				{ 2.0, function() launch(3) end },
				{ 3.6, function()
					S.anim(0.8, function(a)
						if deck.Parent then
							place((DECK_H + 4.5) * a)
						end
					end, function()
						S.remove(deck)
						S.remove(stripe)
						S.remove(tower)
					end)
				end },
			})
		end,
	}
end
