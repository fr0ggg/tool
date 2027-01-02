-- DIMENSIONE (stella T, transform): scivoli in un'altra dimensione e i colpi ti passano attraverso, come
-- sempre. In piu' laggiu' in fondo, di fianco al nemico, compare un cubetto viola con gli occhietti, piccolo
-- piccolo: "SONO PICCOLINO!". Per terra si disegnano due binari che si stringono verso di lui, come nei
-- disegni con la PROSPETTIVA. Il cubetto arriva ribaltandosi da uno spigolo all'altro, "TUM... TUM...", e
-- piu' si avvicina piu' diventa grande (i binari e il cerchio sono l'avviso). Arrivato: "...VISTO DA VICINO,
-- NO!": un cubone enorme che gli passa sopra rotolando. Poi si allontana dall'altra parte e torna piccolino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(140, 70, 210)
	local CYAN = Color3.fromRGB(70, 220, 240)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local FAR = 22

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cC = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, cC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local A = P + sd * FAR
		local L = 3.8
		local cube = S.part({ size = Vector3.new(1, 1, 1), color = cV, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L })
		end
		-- binari della prospettiva: larghi vicino al nemico, uniti laggiu' nel punto di fuga
		local rails = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local a, b = P + d * s * 4 + UP * 0.1, A + UP * 0.1
			rails[i] = S.part({ size = Vector3.new(0.3, 0.1, (b - a).Magnitude), color = cC, neon = true, transp = 0.3, life = L, cf = CFrame.lookAt((a + b) / 2, b) })
		end
		-- x: posizione lungo il percorso (FAR = laggiu', 0 = sul nemico, negativo = oltre)
		local st = { x = FAR, roll = 0 }
		local function size()
			return 1 + 7 * math.max(0, 1 - math.abs(st.x) / FAR)
		end
		local seen = {}
		local prev = nil
		S.loop(function(dt, t)
			if not cube.Parent then
				return false
			end
			local s = size()
			local pos = P + sd * st.x
			local hop = math.abs(math.sin(st.roll * 2)) * s * 0.2
			local C = CFrame.new(pos + UP * (s / 2 + hop)) * CFrame.fromAxisAngle(d, st.roll)
			cube.Size = Vector3.new(s, s, s)
			cube.CFrame = C
			-- gli occhi stanno sulla faccia rivolta verso di te
			local face = CFrame.new(pos + UP * (s * 0.62 + hop)) * CFrame.lookAt(Vector3.new(), -d)
			eyes[1].Size = Vector3.new(0.3, 0.3, 0.3) * s
			eyes[2].Size = eyes[1].Size
			eyes[1].CFrame = face * CFrame.new(-s * 0.2, 0, -s * 0.5)
			eyes[2].CFrame = face * CFrame.new(s * 0.2, 0, -s * 0.5)
			-- il colpo: solo quando e' grande, sul tratto percorso in questo frame
			if prev and s > 4 and u.alive then
				S.sweep(u, prev + UP * 2, pos + UP * 2, s / 2, 9 * k, { knock = 24, up = 12, fx = item.fx, bag = bag }, seen)
			end
			prev = pos
			return u.alive
		end, L)
		S.say(A + UP * 2, "SONO PICCOLINO!", cC, 0.9)
		S.show("label", P + d * 4 + UP * 3, { tx = "PROSPETTIVA!", c = cC, size = 0.9 })
		S.seq({
			{ 0.35, function()
				S.anim(1.6, function(a)
					st.x = FAR * (1 - a)
					st.roll = a * 9
				end)
			end },
			{ 0.8, function()
				S.show("label", P + sd * 12 + UP * 4, { tx = "TUM...", c = cV, size = 0.8 })
			end },
			{ 0.9, function()
				S.warn(P, 4.5, 1.05, c)
				S.show("label", P + sd * 6 + UP * 6, { tx = "TUM... TUM...", c = cV, size = 1 })
			end },
			{ 1.95, function()
				S.say(cube, "...VISTO DA VICINO, NO!", cV, 0.9)
				S.shake(P, 0.6)
				S.fx("thud", { pos = P, r = 5 })
				S.anim(1.1, function(a)
					st.x = -FAR * a
					st.roll = 9 + a * 6
				end)
			end },
			{ 2.9, function()
				S.say(P - sd * FAR + UP * 2, "TORNO PICCOLINO!", cC, 0.7)
			end },
			{ 3.2, function()
				for _, p in ipairs({ cube, eyes[1], eyes[2], rails[1], rails[2] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "dimensione")
		end,
	}
end
