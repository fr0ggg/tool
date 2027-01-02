-- BAGNO CHIMICO (stella J, trappola): la trappola appiccicosa resta. In piu' sul nemico piomba dal cielo una
-- cabina di plastica azzurra (cerchio d'avviso): la porta sbatte "SBAM!" e il cartellino diventa rosso,
-- "OCCUPATO!". La cabina trema e gorgoglia "BLUB... BLUB...", dal tubo sul tetto esce vapore verde e poi
-- parte come un razzo su un getto verde: "SCARICO RAPIDO!", chi c'era dentro vola in aria tutto confuso.
-- La cabina ricade, la porta si apre e ne esce solo un deodorante a forma di alberello: "PROFUMINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 150, 230)
	local GREEN = Color3.fromRGB(120, 220, 80)
	local RED = Color3.fromRGB(230, 50, 50)
	local WHITE = Color3.fromRGB(235, 240, 245)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local blue = item.colors[1] or BLUE
			local c = G.fxColor(item.fx, GREEN)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local W, H, R = 4 * sz, 7 * sz, 3.4 * sz
				local st = { y = 30, shake = 0, door = 1.8, jet = false }
				local function mk(x, y, z, col)
					return S.part({ size = Vector3.new(x, y, z), color = col, life = 4 })
				end
				local shell = {
					{ mk(W, H, 0.3, blue), CFrame.new(0, H / 2, W / 2) },
					{ mk(0.3, H, W, blue), CFrame.new(-W / 2, H / 2, 0) },
					{ mk(0.3, H, W, blue), CFrame.new(W / 2, H / 2, 0) },
					{ mk(W + 0.6, 0.5, W + 0.6, WHITE), CFrame.new(0, H + 0.25, 0) },
					{ mk(0.6, 1.4, 0.6, WHITE), CFrame.new(W * 0.25, H + 1.2, W * 0.2) },
				}
				local door = mk(W, H, 0.3, blue)
				local sign = mk(1.4, 0.6, 0.1, GREEN)
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(8, W * 0.8, W * 0.8), color = c, neon = true, transp = 1, life = 4 })
				S.loop(function(dt, t)
					if not door.Parent then
						return false
					end
					local B = S.face(P + UP * st.y, d) * CFrame.new(math.sin(t * 55) * 0.25 * st.shake, 0, 0)
					for i = 1, #shell do
						shell[i][1].CFrame = B * shell[i][2]
					end
					local D = B * CFrame.new(-W / 2, H / 2, -W / 2) * CFrame.Angles(0, st.door, 0) * CFrame.new(W / 2, 0, 0)
					door.CFrame = D
					sign.CFrame = D * CFrame.new(W * 0.2, H * 0.15, -0.2)
					jet.Transparency = st.jet and (0.25 + 0.2 * math.sin(t * 40)) or 1
					jet.CFrame = B * CFrame.new(0, -4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					return t < 3.8
				end, 3.9)
				S.warn(P, R, 0.7, c)
				S.anim(0.6, function(a)
					st.y = 30 * (1 - a * a)
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.door = 1.8 * (1 - a)
						end)
						sign.Color = RED
						S.say(sign, "OCCUPATO!", RED, 1)
						S.show("label", P + UP * (H + 2), { tx = "SBAM!", c = blue, size = 1.2 })
						S.shake(P, 0.6)
						local _, list = S.hit(u, P, R, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "glue", 1.2)
						end
						st.shake = 1
					end },
					{ 0.9, function()
						S.say(P + UP * (H + 3), "BLUB... BLUB...", c, 0.8)
						S.show("smoke", P + UP * (H + 2), { c = c, n = 6, dur = 1.2 })
						S.warn(P, R + 0.6, 0.9, c)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0.3
						st.jet = true
						S.show("label", P + UP * (H + 3), { tx = "SCARICO RAPIDO!", c = c, size = 1.3 })
						S.fx("geyser", { c = c, pos = P, r = R })
						local _, list = S.hit(u, P, R + 0.6, 9 * k, { knock = 6, up = 38, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5)
						end
						S.anim(0.6, function(a)
							st.y = 24 * S.ease.out(a)
						end)
					end },
					{ 2.6, function()
						st.jet = false
						st.shake = 0
						S.anim(0.4, function(a)
							st.y = 24 * (1 - a * a)
						end, function()
							S.show("label", P + UP * 3, { tx = "TUMP!", c = blue, size = 0.9 })
							S.anim(0.3, function(a)
								st.door = 1.8 * a
							end)
							local tree = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.6, 1), color = GREEN, life = 1.2 })
							S.fly(tree, P + UP * 2, S.ground(P - d * 4) + UP * 0.8, 0.4, 2)
							S.say(P - d * 4 + UP * 2, "PROFUMINO!", GREEN, 0.9)
							S.show("sparkle", P - d * 4, { c = GREEN, n = 8 })
						end)
					end },
					{ 3.4, function()
						for i = 1, #shell do
							S.fade(shell[i][1], 0.4)
						end
						S.fade(door, 0.4)
						S.fade(sign, 0.4)
					end },
				})
			end, "bagno chimico")
		end,
	}
end
