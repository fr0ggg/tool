-- UNCINO (stella G, lancio): fai roteare l'uncino arrugginito sopra la testa ("ZING ZING!") e lo lanci
-- accanto al nemico: si tuffa nel pavimento come in uno stagno, "PLUF!", e si allargano i cerchi d'acqua
-- (l'avviso). "TIRA!": abbocca un PESCIONE enorme che resta appeso all'uncino e si dimena come un matto,
-- "SCIAF! SCIAF!", schiaffeggiando il nemico con la coda. Poi si sgancia e si rituffa con uno spruzzo: "PLUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(150, 80, 40)
	local ROPE = Color3.fromRGB(170, 140, 90)
	local WATER = Color3.fromRGB(70, 150, 220)
	local FISH = Color3.fromRGB(120, 170, 200)
	local FIN = Color3.fromRGB(255, 150, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.2
			rec.expires = G.now() + 3.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RUST)
			local L = 3
			local hook = S.model(item, { height = 1.6 })
			S.remove(hook, L)
			local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, mat = "Fabric", life = L })
			local fish = {
				body = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = FISH, transp = 1, life = L }),
				tail = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.6, 1.4), color = item.colors[2] or FIN, transp = 1, life = L }),
				eye = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 1), transp = 1, life = L }),
			}
			local st = { mode = "whirl", hpos = G.pos(u) + UP * 4, fishOn = false, fpos = nil }
			S.say(u.model, "ZING ZING!", c, 0.6)
			S.loop(function(dt, t)
				if not (rope.Parent and u.alive) then
					return false
				end
				local hand = G.pos(u) + UP * 1.5
				if st.mode == "whirl" then
					local ang = t * 14
					st.hpos = G.pos(u) + UP * 4 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5
				end
				if hook.Parent then
					S.place(hook, CFrame.lookAt(st.hpos, st.hpos + G.flatDir(hand, st.hpos) + Vector3.new(0, 0.01, 0)))
				end
				local len = (st.hpos - hand).Magnitude
				rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, len))
				rope.CFrame = CFrame.lookAt((hand + st.hpos) / 2, st.hpos)
				if st.fishOn and st.fpos then
					local ax = st.hpos - st.fpos
					ax = ax.Magnitude > 0.1 and ax.Unit or UP
					local wig = math.sin(t * 30) * 0.4
					local cf = CFrame.lookAt(st.fpos, st.fpos + ax) * CFrame.Angles(0, wig, 0)
					fish.body.CFrame = cf
					fish.tail.CFrame = cf * CFrame.new(0, 0, 1.9) * CFrame.Angles(0, math.pi / 2, 0)
					fish.eye.CFrame = cf * CFrame.new(0.9, 0.3, -0.6)
				end
				return true
			end, L)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or S.dir(u)) * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Pd = P + side * 2.5
				local H = P + UP * 6.5
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = WATER, transp = 0.2, life = 2.7 })
				st.mode = "throw"
				local from = st.hpos
				S.anim(0.3, function(a)
					st.hpos = from:Lerp(Pd + UP * 0.3, a) + UP * (5 * 4 * a * (1 - a))
				end, function()
					S.show("label", Pd + UP * 3, { tx = "PLUF!", c = WATER, size = 1 })
					S.show("ring", Pd + UP * 0.2, { c = WATER, r = 4, n = 3 })
					S.anim(0.3, function(a)
						pond.Size = Vector3.new(0.12, 5 * a, 5 * a)
						pond.CFrame = CFrame.new(Pd + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					end)
					S.warn(P, 3.2, 0.8, c)
				end)
				local function swingPos(phi)
					return H + (side * math.sin(phi) - UP * math.cos(phi)) * 3.4
				end
				S.seq({
					{ 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(u.model, "TIRA!", c, 0.5)
						st.fishOn = true
						for _, p in pairs(fish) do
							p.Transparency = 0
						end
						S.show("label", Pd + UP * 5, { tx = "UN PESCIONE!", c = FISH, size = 1 })
						local f0 = Pd
						S.anim(0.25, function(a)
							st.hpos = (Pd + UP * 0.3):Lerp(H, a)
							st.fpos = f0:Lerp(swingPos(1.1), a)
						end, function()
							-- si dimena a pendolo: ogni passaggio in basso e' uno schiaffo
							local slaps = 0
							S.anim(0.8, function(a)
								st.fpos = swingPos(1.1 * math.cos(a * math.pi * 2))
								local want = (a > 0.25 and 1 or 0) + (a > 0.75 and 1 or 0)
								if want > slaps and S.alive(rec) and u.alive then
									slaps = want
									local sgn = (slaps == 1) and 1 or -1
									S.show("label", P + UP * 5, { tx = "SCIAF!", c = FIN, size = 1.1 })
									S.hit(u, P + side * sgn * 1.5, 3.2, 5 * k, { knock = 14, stun = 0.25, fx = item.fx, bag = rec })
								end
							end)
						end)
					end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(Pd + UP * 6, "MI LIBERO!", FISH, 0.5)
						S.warn(Pd, 4, 0.55, WATER)
						local f1 = st.fpos or H
						S.anim(0.45, function(a)
							st.fpos = f1:Lerp(Pd, a) + UP * (3 * 4 * a * (1 - a))
						end, function()
							st.fishOn = false
							for _, p in pairs(fish) do
								S.fade(p, 0.15)
							end
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Pd + UP * 4, { tx = "PLUF!", c = WATER, size = 1.3 })
							S.fx("geyser", { c = WATER, pos = Pd, r = 3 })
							S.hit(u, Pd, 4, 4 * k, { knock = 18, up = 12, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.4, function()
						S.fade(pond, 0.3)
						local f2 = st.hpos
						S.anim(0.3, function(a)
							st.hpos = f2:Lerp(G.pos(u) + UP * 2, a)
						end)
					end },
				})
			end, "uncino")
		end,
	}
end
