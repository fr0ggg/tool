-- SERBATOIO (stella J, sradicare): scagli il serbatoio dell'acqua e lui atterra in piedi sulle sue zampe
-- davanti al nemico (cerchio d'avviso): "TUNF!". Poi si riempie fino all'orlo, "GLU GLU GLU...", e
-- ondeggia sempre di piu'; per terra si accende la corsia: il serbatoio si ribalta e ne esce un'ONDA
-- gigante, "SPLAAASH!", che corre lungo la corsia e si porta via chi trova. Alla fine resta una grande
-- pozzanghera scivolosa che rallenta tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 150, 240)
	local FOAM = Color3.fromRGB(230, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = G.fxColor(item.fx, item.colors[2] or WATER)
			local tank = S.model(item, { height = 11 * sz })
			S.remove(tank, 4.5)
			local from = G.pos(u) + UP * 4
			S.place(tank, S.face(from, dir))
			local P, d, side
			local st = { tilt = 0, wob = 0 }
			local function draw(t)
				if tank.Parent and P then
					local w = math.sin(t * 9) * 0.12 * st.wob
					S.place(tank, S.face(P, d) * CFrame.new(0, 0, -2 * st.tilt) * CFrame.Angles(-st.tilt * 1.4, 0, w))
				end
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 60)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					S.warn(P, 5 * sz, 0.85, c)
					S.fly(tank, from, P, 0.8, 12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUNF!", c = c, size = 1.2 })
						S.shake(P, 1)
						S.fx("crater", { pos = P, r = 5 })
						S.hit(u, P, 5 * sz, 9 * k, { knock = 26, fx = item.fx, bag = rec })
						S.loop(function(dt, t)
							draw(t)
							return tank.Parent ~= nil and t < 3.2
						end, 3.3)
					end, 0)
				end },
				{ 1.2, function()
					if not P then
						return
					end
					S.say(tank, "GLU GLU GLU...", c, 1)
					S.show("meter", P + UP * 12 * sz, { c = c, dur = 1.2 })
					S.anim(1.2, function(a)
						st.wob = a * 2
					end)
				end },
				{ 1.7, function()
					if not P then
						return
					end
					local L = 22
					local lane = S.part({ size = Vector3.new(7, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.75,
						cf = S.face(P + d * (L / 2 + 1) + UP * 0.08, d), shadow = false })
					S.fade(lane, 0.7)
					S.say(P + d * 8 + UP * 3, "OH-OH...", FOAM, 0.6)
				end },
				-- si ribalta: l'onda
				{ 2.4, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					st.wob = 0
					S.anim(0.3, function(a)
						st.tilt = S.ease.out(a)
					end)
					S.show("label", P + d * 5 + UP * 6, { tx = "SPLAAASH!", c = c, size = 1.4 })
					local wave = S.part({ size = Vector3.new(7, 4, 2), color = c, transp = 0.25, mat = "Glass", life = 1.2 })
					local crest = S.part({ shape = "Cylinder", size = Vector3.new(7.4, 1.6, 1.6), color = FOAM, life = 1.2 })
					local seen, carried = {}, {}
					local last = P + d * 2
					S.anim(0.8, function(a)
						local p = P + d * (2 + 20 * a)
						local hgt = 4 * (1 - a * 0.6)
						if wave.Parent then
							wave.Size = Vector3.new(7, hgt, 2)
							wave.CFrame = S.face(p + UP * hgt / 2, d)
							crest.CFrame = S.face(p + UP * hgt, d) * CFrame.Angles(0, math.pi / 2, 0)
						end
						if u.alive then
							local got = S.sweep(u, last - side * 3, last + side * 3, 2.4, 9 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
							for i = 1, #got do
								carried[#carried + 1] = got[i]
							end
							for i = 1, #carried do
								G.pull(carried[i], p - last)
							end
						end
						last = p
					end, function()
						S.fade(wave, 0.3)
						S.fade(crest, 0.3)
						local endp = S.ground(P + d * 22)
						S.fx("geyser", { c = c, pos = endp, r = 5 })
						for i = 1, #carried do
							S.hitOne(u, carried[i], 3 * k, { knock = 18, up = 12, fx = item.fx, bag = rec })
						end
					end)
				end },
				-- la pozzanghera (si vede prima di far scivolare)
				{ 2.7, function()
					if not P then
						return
					end
					local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 14, 14), color = c, transp = 0.4, life = 1.8,
						cf = CFrame.new(P + d * 10 + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
					G.after(1, function()
						S.fade(pud, 0.7)
					end, "serbatoio")
				end },
				{ 3.3, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.say(P + d * 10 + UP * 2, "CHE SCIVOLONE!", FOAM, 0.8)
					S.hit(u, P + d * 10, 7, 0, { knock = 0, slow = 2, bag = rec })
					S.fade(tank, 0.8)
				end },
			})
		end,
	}
end
