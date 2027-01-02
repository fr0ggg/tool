-- ROBOT DJ (stella N, build): la cassa col beat storto resta. In piu' accanto a te si monta un robottino
-- con le cuffie e il piatto: "UN DISCO PER VOI!". Sposta la levetta della velocita'... troppo: "TROPPO
-- VELOCE!". Il disco gira come un frullino, la testa fa su e giu' a scatti e sulla corsia accesa verso il
-- nemico partono tre muri di bassi sempre piu' rapidi, "BUM! BUM! BUMBUMBUM!". Poi il robot fonde: le
-- cuffie saltano via, "BZZT!", e lui resta li' a fumare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 40)
	local NEON = Color3.fromRGB(190, 80, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cN = item.colors[2] or NEON
			local c = G.fxColor(item.fx, cN)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local B = S.ground(G.pos(u) + side * 4 + dir * 1.5)
			local L = 4.4
			local body = S.part({ size = Vector3.new(2.2, 2.6, 1.6), color = cB, mat = "Metal", life = L })
			local head = S.part({ size = Vector3.new(1.6, 1.4, 1.4), color = Color3.fromRGB(190, 195, 205), mat = "Metal", life = L })
			local cups, eyes = {}, {}
			for i = 1, 2 do
				cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = cN, neon = true, life = L })
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = cN, neon = true, life = L })
			end
			local band = S.part({ size = Vector3.new(2.3, 0.25, 0.4), color = cB, life = L })
			local deck = S.part({ size = Vector3.new(3, 1.6, 1.8), color = cB, life = L })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.5, 1.5), color = Color3.fromRGB(20, 20, 20), life = L })
			local knob = S.part({ size = Vector3.new(0.3, 0.3, 0.5), color = cN, neon = true, life = L })
			local st = { d = dir, spin = 0, spd = 4, bob = 0, sl = 0, phones = true }
			S.loop(function(dt, t)
				if not (body.Parent and S.alive(rec)) then
					return false
				end
				st.spin = st.spin + dt * st.spd
				local f = S.face(B, st.d)
				local by = math.abs(math.sin(t * (2 + st.spd * 0.4))) * st.bob
				body.CFrame = f * CFrame.new(0, 1.3, 0.8)
				head.CFrame = f * CFrame.new(0, 3.3 + by, 0.8)
				band.CFrame = head.CFrame * CFrame.new(0, 0.85, 0)
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					if st.phones then
						cups[i].CFrame = head.CFrame * CFrame.new(s * 0.95, 0.1, 0)
					end
					eyes[i].CFrame = head.CFrame * CFrame.new(s * 0.35, 0.15, -0.72)
				end
				deck.CFrame = f * CFrame.new(0, 0.8, -1.1)
				disc.CFrame = deck.CFrame * CFrame.new(-0.4, 0.85, 0) * CFrame.Angles(0, st.spin, math.pi / 2)
				knob.CFrame = deck.CFrame * CFrame.new(1.1, 0.85, 0.5 - st.sl)
				return true
			end, L)
			S.say(head, "UN DISCO PER VOI!", cN, 0.7)
			local P, A, E, d
			local function wave(n, t0, dur, dmg)
				G.after(t0, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					st.spd = st.spd + 10
					st.bob = st.bob + 0.25
					local wall = S.part({ size = Vector3.new(5, 4, 0.4), color = c, neon = true, transp = 0.45, life = dur + 0.2 })
					local seen, last = {}, A
					S.show("label", P + UP * (5 + n), { tx = (n == 3) and "BUMBUMBUM!" or "BUM!", c = cN, size = 0.8 + n * 0.2 })
					S.anim(dur, function(a)
						local p = A:Lerp(E, a)
						if wall.Parent then
							wall.CFrame = CFrame.lookAt(p + UP * 2, p + UP * 2 + d)
						end
						S.sweep(u, last + UP, p + UP, 2.6, dmg * k, { knock = 10, up = (n == 3) and 14 or 4, fx = item.fx, bag = rec }, seen)
						last = p
					end, function()
						S.remove(wall)
					end)
				end, "robot dj onda")
			end
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					d = G.flatDir(B, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.d = d
					A = B + d * 2
					E = P + d * 6
					local len = (E - A).Magnitude
					S.part({ size = Vector3.new(4.6, 0.1, len), color = c, neon = true, transp = 0.6, life = 2.4, cf = CFrame.lookAt((A + E) / 2 + UP * 0.06, E + UP * 0.06) })
					S.warn(P, 3, 0.65, c)
					S.anim(0.5, function(a)
						st.sl = a
					end)
					S.say(head, "VELOCITA'... +1... +2...", cN, 0.6)
				end },
				{ 0.8, function()
					S.say(head, "TROPPO VELOCE!", cN, 0.7)
				end },
			})
			wave(1, 0.9, 0.45, 4)
			wave(2, 1.45, 0.35, 4)
			wave(3, 1.9, 0.25, 6)
			S.seq({
				{ 2.5, function()
					st.phones = false
					for i = 1, 2 do
						local from = cups[i].Position
						S.fly(cups[i], from, S.ground(from + side * ((i == 1) and -3 or 3)), 0.6, 4, nil, 2)
					end
					S.show("smoke", head.Position, { c = Color3.fromRGB(80, 80, 90), n = 5, r = 1.5 })
					S.say(head, "BZZT! ...FUSO.", cN, 0.8)
					st.spd = 1
					st.bob = 0
				end },
				{ 3.8, function()
					for _, p in ipairs({ body, head, band, deck, disc, knob, cups[1], cups[2], eyes[1], eyes[2] }) do
						S.fade(p, 0.4)
					end
				end },
			})
		end,
	}
end
