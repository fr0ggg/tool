-- FIOCCO (stella L, strike): il nastro gigante che impacchetta i nemici come regali resta. In piu' un
-- FIOCCO enorme cala in testa al nemico (il cerchio avvisa): "PER TE!", resta impacchettato. Poi le due
-- asole del fiocco si piegano in orizzontale e prendono a girare come le pale di un elicottero, "FRRR!",
-- e lo sollevano in aria: "DECOLLO!". Alla fine il fiocco si scioglie e lui ricade giu': "SFIOCCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 120, 180)
	local FUCHSIA = Color3.fromRGB(220, 40, 140)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or PINK
			local cB = item.colors[2] or FUCHSIA
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local knot = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cB, mat = "Fabric", life = L })
				local loops, tails = {}, {}
				for i = 1, 2 do
					loops[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 3.2), color = cA, mat = "Fabric", life = L })
					tails[i] = S.part({ size = Vector3.new(0.6, 2.4, 0.15), color = cA, mat = "Fabric", life = L })
				end
				local bands = {}
				for i = 1, 2 do
					bands[i] = S.part({ size = Vector3.new(0.5, 6, 3.6), color = cB, mat = "Fabric", transp = 1, life = L })
				end
				local st = { y = 18, rot = 0, flat = 0, speed = 0, open = 0 }
				local cfE = S.face(E, d)
				S.loop(function(dt, t)
					if not knot.Parent then
						return false
					end
					st.rot = st.rot + st.speed * dt
					local base = cfE * CFrame.new(0, 6.2 + st.y, 0)
					knot.CFrame = base
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						loops[i].CFrame = base * CFrame.Angles(0, st.rot + (i - 1) * math.pi, 0) * CFrame.new(1.6 + st.open, 0, 0) * CFrame.Angles(st.flat * math.pi / 2, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						if tails[i].Parent then
							tails[i].CFrame = base * CFrame.new(s * (0.5 + st.open), -1.4 - st.open * 2, -0.6) * CFrame.Angles(0, 0, s * 0.35)
						end
						bands[i].CFrame = cfE * CFrame.new(0, 3, 0) * CFrame.Angles(0, (i - 1) * math.pi / 2, 0)
					end
					return true
				end, L)
				S.warn(E, 3, 0.7, c)
				S.anim(0.7, function(a)
					st.y = 18 * (1 - a * a)
				end)
				S.seq({
					{ 0.7, function()
						for i = 1, 2 do
							bands[i].Transparency = 0.15
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 9, { tx = "PER TE!", c = cA, size = 1 })
						S.hit(u, E, 3, 3 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 0.9, function()
						S.say(knot, "FRRR!", c, 0.7)
						S.warn(E, 3.5, 0.6, c)
						S.anim(0.6, function(a)
							st.flat = a
							st.speed = 30 * a
						end)
					end },
					{ 1.5, function()
						for i = 1, 2 do
							S.fade(bands[i], 0.2)
						end
						S.anim(0.8, function(a)
							st.y = 9 * S.ease.out(a)
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", E + UP * 10, { tx = "DECOLLO!", c = cB, size = 1.1 })
						S.show("smoke", E, { c = Color3.fromRGB(255, 230, 240), n = 6 })
						local _, list = S.hit(u, E, 3.5, 4 * k, { knock = 0, up = 30, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 1, 1, u)
						end
					end },
					{ 2.0, function()
						local T = S.ground(e and e.alive and G.pos(e) or E)
						S.warn(T, 3.5, 0.6, c)
						G.after(0.6, function()
							st.speed = 0
							S.anim(0.3, function(a)
								st.open = 2 * a
								st.flat = 1 - a
							end, function()
								S.fade(knot, 0.3)
								for i = 1, 2 do
									S.fade(loops[i], 0.3)
									S.fade(tails[i], 0.3)
								end
							end)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 6, { tx = "SFIOCCATO!", c = c, size = 1.3 })
							S.fx("thud", { pos = T, r = 3.5 })
							S.show("confetti", T + UP * 3, { c = cA, c2 = cB, n = 10 })
							S.hit(u, T, 3.5, 5 * k, { knock = 12, fx = item.fx, bag = rec })
						end, "fiocco giu")
					end },
				})
			end, "fiocco")
		end,
	}
end
