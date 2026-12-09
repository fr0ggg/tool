-- PC DA GAMING (stella O, build): la torre che spara aria bollente si monta come sempre. In piu' accanto al
-- nemico sale un CASE da gaming: "MODALITA' GAMING!", il pannello di vetro si spalanca e ne schizza fuori la
-- striscia di lucine RGB, che si stende in cerchio attorno a lui (e' l'avviso) e fa girare l'arcobaleno
-- sempre piu' veloce: "RGB 100%"... "RGB 9000%!". Poi tutte le luci diventano bianche insieme: "ACCECATO
-- DAI COLORI!". Le lucine tornano nel case, che saluta con un "GG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local GLASS = Color3.fromRGB(150, 160, 200)
	local WHITE = Color3.fromRGB(255, 255, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cN = item.colors[2] or Color3.fromRGB(170, 80, 255)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = P + side * 6.5
				local L = 3.9
				local body = S.part({ size = Vector3.new(2.6, 5, 5), color = cB, mat = "Metal", life = L })
				local front = S.part({ size = Vector3.new(0.2, 4.4, 0.25), color = cN, neon = true, life = L })
				local panel = S.part({ size = Vector3.new(0.15, 4.6, 4.6), color = GLASS, transp = 0.4, life = L })
				local N = 10
				local leds = {}
				for i = 1, N do
					leds[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = cN, neon = true, transp = 1, life = L })
				end
				local st = { sink = 5.5, door = 0, ring = false, R = 4.2, spin = 0, speed = 1, white = false }
				local F = CFrame.lookAt(C, C - side)
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local B = F * CFrame.new(0, 2.5 - st.sink, 0)
					body.CFrame = B
					front.CFrame = B * CFrame.new(1.1, 0, -2.55)
					panel.CFrame = B * CFrame.new(0, 0, -2.5) * CFrame.Angles(0, -st.door, 0) * CFrame.new(0, 0, 2.3) * CFrame.new(-1.38, 0, 0)
					front.Color = Color3.fromHSV((t * 0.7) % 1, 1, 1)
					if st.ring then
						st.spin = st.spin + dt * st.speed
						for i = 1, N do
							local a = st.spin + i * math.pi * 2 / N
							leds[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R + UP * 0.5)
							leds[i].Color = st.white and WHITE or Color3.fromHSV((t * st.speed * 0.15 + i / N) % 1, 1, 1)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.sink = 5.5 * (1 - S.ease.back(a))
				end)
				S.say(C + UP * 7, "MODALITA' GAMING!", cN, 0.8)
				S.seq({
					{ 0.35, function()
						S.anim(0.3, function(a)
							st.door = 1.7 * S.ease.out(a)
						end)
					end },
					{ 0.5, function()
						for i = 1, N do
							local a = i * math.pi * 2 / N
							leds[i].Transparency = 0
							S.fly(leds[i], C + UP * 2.5, P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.R + UP * 0.5, 0.35, 3)
						end
						S.warn(P, 4.2, 1.5, cN)
					end },
					{ 0.88, function()
						st.ring = true
						S.anim(1.1, function(a)
							st.speed = 1 + 11 * a
						end)
						S.show("label", P + UP * 6, { tx = "RGB 100%", c = cN, size = 0.8 })
					end },
					{ 1.2, function()
						if S.alive(rec) and u.alive then
							S.show("rainbow", P, { r = 5 })
							S.hit(u, P, 4.2, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						end
					end },
					{ 1.5, function()
						S.show("label", P + UP * 7, { tx = "RGB 9000%!", c = WHITE, size = 1 })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.white = true
						S.flash(P, WHITE, 7)
						S.show("label", P + UP * 7, { tx = "ACCECATO DAI COLORI!", c = WHITE, size = 1.2 })
						S.show("confetti", P + UP * 2, { n = 14 })
						S.hit(u, P, 4.2, 10 * k, { knock = 18, up = 6, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						st.ring = false
						st.white = false
						for i = 1, N do
							S.fly(leds[i], leds[i].Position, C + UP * 2.5, 0.3, 3, function()
								leds[i].Transparency = 1
							end)
						end
						S.anim(0.3, function(a)
							st.door = 1.7 * (1 - a)
						end)
						S.say(C + UP * 7, "GG!", cN, 0.6)
					end },
					{ 3.3, function()
						S.anim(0.4, function(a)
							st.sink = 5.5 * a
						end)
					end },
				})
			end, "pc_gaming")
		end,
	}
end
