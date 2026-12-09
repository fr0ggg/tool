-- VAGONE AFFOLLATO (stella T, aura): lo spintone a tutto vagone resta. In piu' sopra il nemico arriva il
-- corrimano della metro con cinque MANIGLIE che dondolano e il tabellone che lampeggia. "CURVA!": tutte le
-- maniglie si piegano di lato insieme e lo spazzano via di fianco (il cerchio e' l'avviso). Poi "FRENATA!":
-- le maniglie volano in avanti tutte insieme e lo catapultano fuori. Dal tabellone: "SCENDE ALLA PROSSIMA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 210)
	local ORANGE = Color3.fromRGB(245, 140, 40)
	local LED = Color3.fromRGB(255, 190, 40)
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or STEEL
				local cO = item.colors[2] or ORANGE
				local c = G.fxColor(item.fx, cO)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local rail = S.part({ shape = "Cylinder", size = Vector3.new(11, 0.4, 0.4), color = STEEL, mat = "Metal", life = L })
				local poleA = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = STEEL, mat = "Metal", life = L })
				local poleB = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.4, 0.4), color = STEEL, mat = "Metal", life = L })
				local sign = S.part({ size = Vector3.new(3.4, 0.9, 0.3), color = Color3.fromRGB(25, 25, 30), life = L })
				local straps = {}
				for i = 1, N do
					straps[i] = {
						band = S.part({ size = Vector3.new(0.3, 2.6, 0.12), color = cS, life = L }),
						ring = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.3, 1.3), color = cO, life = L }),
						x = (i - (N + 1) / 2) * 2,
					}
				end
				-- y = discesa del corrimano, phi = dondolio di lato, psi = in avanti
				local st = { y = 8, phi = 0, psi = 0, gone = false }
				S.loop(function(dt, tt)
					if st.gone or not rail.Parent then
						return false
					end
					local top = P + UP * (9 + st.y)
					rail.CFrame = CFrame.fromMatrix(top, d, UP)
					poleA.CFrame = CFrame.fromMatrix(top + d * 5.5 - UP * 4.5, UP, d)
					poleB.CFrame = CFrame.fromMatrix(top - d * 5.5 - UP * 4.5, UP, d)
					sign.CFrame = S.face(top + UP * 0.9, -side)
					for i = 1, N do
						local s = straps[i]
						local wob = math.sin(tt * 3 + i) * 0.08
						local rot = CFrame.fromAxisAngle(d, st.phi + wob) * CFrame.fromAxisAngle(side, -st.psi)
						local base = CFrame.new(top + d * s.x) * rot
						s.band.CFrame = CFrame.new((base * CFrame.new(0, -1.3, 0)).Position) * rot * CFrame.fromMatrix(Vector3.new(), side, UP)
						s.ring.CFrame = CFrame.new((base * CFrame.new(0, -3.1, 0)).Position) * rot * CFrame.fromMatrix(Vector3.new(), d, UP)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.y = 8 * (1 - S.ease.out(a))
				end)
				S.say(sign, "SI VIAGGIA STRETTI!", LED, 0.8)
				S.warn(P, 3.8, 0.9, c)
				local lk = { Q = P }
				S.seq({
					{ 0.4, function()
						S.show("label", P + UP * 12, { tx = "CURVA!", c = LED, size = 1 })
						S.anim(0.4, function(a)
							st.phi = -0.35 * a
						end)
					end },
					{ 0.85, function()
						S.anim(0.15, function(a)
							st.phi = -0.35 + 1.45 * S.ease.out(a)
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CURVAAA!", c = cO, size = 1.1 })
						S.hit(u, P - side * 1.5, 3.8, 5 * k, { knock = 20, fx = item.fx, bag = rec })
					end },
					{ 1.2, function()
						S.anim(0.4, function(a)
							st.phi = 1.1 * (1 - S.ease.inOut(a))
						end)
						lk.Q = P
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 9 then
							lk.Q = S.ground(G.pos(e))
						end
						S.warn(lk.Q, 3.8, 0.75, c)
						S.show("label", P + UP * 12, { tx = "FRENATA!", c = LED, size = 1.1 })
					end },
					{ 1.75, function()
						S.anim(0.2, function(a)
							st.psi = 1.3 * S.ease.out(a)
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(sign, "SCENDE ALLA PROSSIMA?", LED, 0.9)
						S.show("label", lk.Q + UP * 7, { tx = "FUORI!", c = cO, size = 1.3 })
						S.hit(u, lk.Q - d * 1.5, 3.8, 7 * k, { knock = 28, up = 18, fx = item.fx, bag = rec })
					end },
					{ 2.3, function()
						S.anim(0.5, function(a)
							st.psi = 1.3 * (1 - a)
							st.y = 9 * a * a
						end)
					end },
					{ 2.9, function()
						st.gone = true
						S.fade(rail, 0.35)
						S.fade(poleA, 0.35)
						S.fade(poleB, 0.35)
						S.fade(sign, 0.35)
						for i = 1, N do
							S.fade(straps[i].band, 0.35)
							S.fade(straps[i].ring, 0.35)
						end
					end },
				})
			end, "vagone affollato")
		end,
	}
end
