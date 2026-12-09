-- LANCIO DEGLI ANELLI (stella O, throw): l'anello che incastra il nemico resta. In piu' il nemico diventa il
-- paletto del gioco: dal cielo cadono TRE ANELLI giganti uno dopo l'altro e gli si infilano attorno, "+10!",
-- "+20!", "+50!" (ogni anello lo rallenta, il cerchio e' l'avviso). La pila si schiaccia come una molla,
-- "SCHHH...", e poi "BOIIING!": scatta su e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SIDES = 6
	local R = 2.6
	local SCORE = { "+10!", "+20!", "+50!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(230, 40, 50), item.colors[2] or Color3.fromRGB(245, 245, 245), G.fxColor(item.fx, Color3.fromRGB(255, 200, 40)) }
			local c = cols[3]
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local L = 3.2
				local rings, h = {}, {}
				local len = 2 * R * math.tan(math.pi / SIDES) + 0.1
				for i = 1, 3 do
					rings[i] = {}
					for j = 1, SIDES do
						rings[i][j] = S.part({ size = Vector3.new(0.45, 0.45, len), color = cols[i], neon = (i == 3), life = L })
					end
					h[i] = 30
				end
				local st = { spin = 0, rise = 0 }
				S.loop(function(dt)
					if not rings[1][1].Parent then
						return false
					end
					st.spin = st.spin + dt * 2
					for i = 1, 3 do
						local y = h[i] + st.rise * (1 + i * 0.6)
						for j = 1, SIDES do
							local a = st.spin * ((i % 2 == 0) and -1 or 1) + j * 2 * math.pi / SIDES
							local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * y
							rings[i][j].CFrame = CFrame.lookAt(pos, pos + Vector3.new(-math.sin(a), 0, math.cos(a)))
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 9, "IL PALETTO SEI TU!", cols[1], 0.7)
				S.warn(P, 2.9, 0.75, c)
				for i = 1, 3 do
					local tLand = 0.75 + (i - 1) * 0.42
					local rest = 0.6 + (i - 1) * 1.1
					G.after(tLand - 0.25, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.25, function(a)
							h[i] = 30 + (rest - 30) * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (4 + i), { tx = SCORE[i], c = cols[i], size = 0.7 + i * 0.15 })
							S.fx("thud", { pos = P, r = 2 })
							S.hit(u, P, 2.9, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
							if i < 3 then
								S.warn(P, 2.9, 0.42, c)
							end
						end)
					end, "anello giu'")
				end
				S.seq({
					{ 1.95, function()
						S.say(P + UP * 7, "SCHHH...", cols[2], 0.5)
						S.warn(P, 3.4, 0.6, c)
						S.anim(0.5, function(a)
							for i = 1, 3 do
								h[i] = (0.6 + (i - 1) * 1.1) * (1 - 0.55 * a)
							end
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "BOIIING!", c = c, size = 1.5 })
						S.show("ring", P + UP, { c = c, r = 3.4, dur = 0.4 })
						S.hit(u, P, 3.4, 7 * k, { knock = 6, up = 26, stun = 0.5, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.rise = 10 * S.ease.out(a)
						end)
					end },
					{ 2.85, function()
						for i = 1, 3 do
							for j = 1, SIDES do
								S.fade(rings[i][j], 0.3)
							end
						end
					end },
				})
			end, "lancio_anelli")
		end,
	}
end
