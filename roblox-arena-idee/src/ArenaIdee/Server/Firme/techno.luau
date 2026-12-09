-- TECHNO (stella K, build): la cassa che pompa bassi e spinge a ogni "tunz" resta. In piu' sopra di lei si
-- accende una TESTA LASER che gira a tempo: a ogni battuta disegna per terra una riga sottile attraverso il
-- nemico (l'avviso) e mezzo secondo dopo il raggio la spazza tutta, "TUNZ!", ogni volta con un angolo
-- diverso, come una stella che si compone. Alla quarta battuta tutti i raggi si chiudono insieme su di lui:
-- "TUNZ-TUNZ-TUNZ!", tre pulsazioni e l'ultima lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 170, 255)
	local LASER = { Color3.fromRGB(40, 170, 255), Color3.fromRGB(255, 60, 220), Color3.fromRGB(70, 255, 120), Color3.fromRGB(255, 240, 80) }

	local function beamTo(p, a, b, w)
		local len = (b - a).Magnitude
		p.Size = Vector3.new(w, w, math.max(0.1, len))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cB)
			local life = 3.6
			local E = S.ground(G.pos(u)) + dir * 2 + UP * 9
			local head = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cB, neon = true, life = life, cf = CFrame.new(E) })
			local ringP = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = Color3.fromRGB(30, 30, 35), mat = "Metal", life = life })
			S.loop(function(dt, t)
				if not ringP.Parent then
					return false
				end
				ringP.CFrame = CFrame.new(E) * CFrame.Angles(0, t * 6, 0) * CFrame.Angles(0.5, 0, math.pi / 2)
				return t < life - 0.1
			end, life)
			S.say(head, "BPM 130", cB, 0.8)
			local P, d
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				S.warn(P, 4, 2.4, c)
			end, "techno mira")
			local function scan(n)
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				local ang = (n - 1) * math.pi / 3
				local v = (CFrame.fromAxisAngle(UP, ang) * d)
				local a, b = P - v * 6, P + v * 6
				local col = LASER[n]
				local guide = S.part({ size = Vector3.new(0.3, 0.1, 12), cf = S.face(P + UP * 0.12, v), color = col, neon = true, transp = 0.45, life = 1.3 })
				G.after(0.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local beam = S.part({ size = Vector3.new(0.3, 0.3, 1), color = col, neon = true, life = 0.5 })
					S.anim(0.2, function(t)
						if beam.Parent then
							beamTo(beam, E, a:Lerp(b, t), 0.35)
						end
					end, function()
						S.fade(beam, 0.15)
					end)
					if guide.Parent then
						guide.Size = Vector3.new(1.4, 0.15, 12)
						guide.Transparency = 0.1
						S.fade(guide, 0.5)
					end
					S.show("label", P + UP * (5 + n * 0.5), { tx = "TUNZ!", c = col, size = 0.9 })
					S.line(u, a + UP, b + UP, 1.5, 3 * k, { knock = 6, fx = item.fx, bag = rec })
				end, "techno raggio")
			end
			S.seq({
				{ 0.3, function() scan(1) end },
				{ 0.75, function() scan(2) end },
				{ 1.2, function() scan(3) end },
				{ 1.7, function()
					if P then
						S.warn(P, 4, 0.8, Color3.fromRGB(255, 60, 220))
						S.say(head, "TUTTI INSIEME!", c, 0.6)
					end
				end },
			})
			local beams = {}
			G.after(1.9, function()
				if not (S.alive(rec) and P) then
					return
				end
				for i = 1, 4 do
					local ang = i * math.pi / 2
					local q = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5
					beams[i] = { p = S.part({ size = Vector3.new(0.3, 0.3, 1), color = LASER[i], neon = true, life = 1.4 }), q = q }
				end
				S.anim(0.4, function(t)
					for i = 1, 4 do
						if beams[i].p.Parent then
							beamTo(beams[i].p, E, beams[i].q:Lerp(P, S.ease.inOut(t)), 0.4)
						end
					end
				end)
			end, "techno fascio")
			for n = 1, 3 do
				G.after(2.3 + (n - 1) * 0.22, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local last = (n == 3)
					S.show("ring", P + UP * 0.3, { c = LASER[n], r = 4, dur = 0.3 })
					S.show("label", P + UP * (6 + n * 0.6), { tx = last and "TUNZ-TUNZ-TUNZ!" or "TUNZ", c = LASER[n], size = last and 1.3 or 0.8 })
					if last then
						S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
						S.hit(u, P, 4, 7 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						for i = 1, #beams do
							S.fade(beams[i].p, 0.3)
						end
					else
						S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = rec })
					end
				end, "techno pulsazione")
			end
			G.after(3, function()
				S.fade(head, 0.4)
				S.fade(ringP, 0.4)
			end, "techno fine")
		end,
	}
end
