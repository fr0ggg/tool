-- BANCALE (stella T, build): la rampa al volo per saltare sopra a tutti resta. In piu' sotto il nemico cade
-- un BANCALE gigante di legno chiaro: "CONSEGNA!". Ma il legno e' pieno di TARLI: quattro vermetti tondi
-- spuntano dalle assi, "GNAM GNAM!", e le riempiono di buchi come un colabrodo (il cerchio e' l'avviso).
-- "CRIC... CRAC...": il bancale si sbriciola tutto insieme in una nuvola di segatura e il nemico ci cade
-- dentro: "SBRICIOLATO!". I tarli se ne vanno belli pieni: "SCUSATE IL DISTURBO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(225, 190, 135)
	local DARKW = Color3.fromRGB(160, 115, 70)
	local WORM = Color3.fromRGB(250, 220, 200)
	local HOLE = Color3.fromRGB(60, 40, 25)
	local NS = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cD = item.colors[2] or DARKW
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local L = 3.6
				local F = S.face(P, d)
				local beams, slats, holes, worms = {}, {}, {}, {}
				for i = 1, 3 do
					beams[i] = S.part({ size = Vector3.new(0.8, 0.8, 8), color = cD, mat = "Wood", life = L })
				end
				for i = 1, NS do
					slats[i] = S.part({ size = Vector3.new(8, 0.35, 1.1), color = cW, mat = "WoodPlanks", life = L })
				end
				-- st.drop: altezza di caduta; st.crumble: 0 intero, 1 sbriciolato; st.worm: quanto sono fuori i tarli
				local st = { drop = 8, crumble = 0, worm = 0 }
				S.loop(function(dt, t)
					if not slats[1].Parent then
						return false
					end
					local cr = st.crumble
					for i = 1, 3 do
						beams[i].CFrame = F * CFrame.new((i - 2) * 3.4, 0.4 + st.drop - cr * 0.2, 0) * CFrame.Angles(0, 0, cr * (i - 2) * 0.6)
					end
					for i = 1, NS do
						local off = (i - (NS + 1) / 2) * 1.35
						local y = 0.98 + st.drop - cr * (0.7 + (i % 3) * 0.1)
						slats[i].CFrame = F * CFrame.new(cr * ((i % 2) * 2 - 1) * 0.6, y, off) * CFrame.Angles(cr * ((i % 3) - 1) * 0.5, 0, cr * ((i % 2) * 2 - 1) * 0.35)
					end
					for i = 1, #worms do
						local w = worms[i]
						if w.h.Parent then
							local base = F * CFrame.new(w.x, 1.2 + st.drop, w.z)
							local bob = math.abs(math.sin(t * 9 + i)) * 0.3
							w.b.CFrame = base * CFrame.new(0, 0.2 * st.worm, 0)
							w.h.CFrame = base * CFrame.new(0, (0.6 + bob) * st.worm, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 4.2, 0.55, c)
				S.anim(0.5, function(a)
					st.drop = 8 * (1 - a * a)
				end, function()
					st.drop = 0
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = P, r = 4 })
					S.say(P + UP * 6, "CONSEGNA!", cW, 0.6)
					S.hit(u, P, 4.2, 3 * k, { knock = 4, fx = item.fx, bag = rec })
				end)
				S.seq({
					{ 0.75, function()
						for i = 1, 4 do
							local w = { x = ((i % 2) * 2 - 1) * (1 + i * 0.5), z = (i - 2.5) * 1.35 }
							w.b = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WORM, life = L - 0.75 })
							w.h = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = WORM, life = L - 0.75 })
							worms[i] = w
						end
						S.anim(0.25, function(a)
							st.worm = S.ease.back(a)
						end)
						S.show("label", P + UP * 5, { tx = "GNAM GNAM!", c = WORM, size = 1 })
					end },
					{ 1.0, function()
						for i = 1, 6 do
							G.after(i * 0.12, function()
								if not S.alive(rec) then
									return
								end
								local s = slats[(i - 1) % NS + 1]
								if s.Parent then
									holes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.7, 0.7), color = HOLE, life = 1.2,
										cf = s.CFrame * CFrame.new((i % 3 - 1) * 2.4, 0.19, 0) * CFrame.Angles(0, 0, math.pi / 2) })
									S.show("smoke", s.Position + UP * 0.5, { c = cW, n = 2, r = 1 })
								end
							end, "bancale buco")
						end
						S.warn(P, 4.5, 0.95, c)
					end },
					{ 1.5, function()
						S.say(P + d * 2 + UP * 3, "CRIC... CRAC...", cD, 0.6)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #holes do
							if holes[i] then
								S.remove(holes[i])
							end
						end
						S.anim(0.25, function(a)
							st.crumble = S.ease.out(a)
							st.worm = 1 - a
						end)
						S.show("label", P + UP * 7, { tx = "SBRICIOLATO!", c = cW, size = 1.3 })
						S.show("smoke", P + UP, { c = cW, c2 = cD, n = 12, r = 5 })
						S.fx("crater", { pos = P, r = 3.5 })
						S.hit(u, P, 4.5, 9 * k, { knock = 6, stun = 0.6, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.55, function()
						S.say(P + UP * 3, "SCUSATE IL DISTURBO!", WORM, 0.7)
						for i = 1, #worms do
							S.fade(worms[i].b, 0.4)
							S.fade(worms[i].h, 0.4)
						end
					end },
					{ 3.0, function()
						for i = 1, 3 do
							S.fade(beams[i], 0.4)
						end
						for i = 1, NS do
							S.fade(slats[i], 0.4)
						end
					end },
				})
			end, "bancale")
		end,
	}
end
