-- SUPERCOMPUTER (stella O, transform): diventi il robot d'acciaio, come sempre. In piu' il cervellone CALCOLA
-- il tiro perfetto: da te al nemico si disegna una traiettoria a puntini luminosi con tre rimbalzi, mentre
-- compaiono i conti, "ANGOLO 37°", "RIMBALZI: 3", "PROBABILITA' 99,9%" (il cerchio e' l'avviso). Poi parte
-- una biglia d'acciaio che segue i puntini alla perfezione, "BOING! BOING!", e lo centra: "CALCOLO ESATTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local BLUE = Color3.fromRGB(80, 190, 255)

	local function calc(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		-- tre archi: da O al 40%, poi al 75%, poi al nemico
		local cuts = { 0, 0.4, 0.75, 1 }
		local hs = { 5, 3, 2 }
		local function path(s)
			local j = 1
			if s > cuts[3] then
				j = 3
			elseif s > cuts[2] then
				j = 2
			end
			local f = (s - cuts[j]) / (cuts[j + 1] - cuts[j])
			local a = O:Lerp(P, cuts[j])
			local b = O:Lerp(P, cuts[j + 1])
			return a:Lerp(b, f) + UP * (1.1 + 4 * hs[j] * f * (1 - f))
		end
		local L = 3
		local N = 12
		local dots = {}
		for i = 1, N do
			local d0 = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), pos = path(i / (N + 1)), color = c, neon = true, transp = 1, life = L })
			dots[i] = d0
			G.after(0.1 + i * 0.05, function()
				if d0.Parent then
					d0.Transparency = 0.15
				end
			end, "supercomputer puntino")
		end
		S.show("holo", u, { tx = "CALCOLO...", c = cB })
		S.show("glyphs", P + UP * 4, { tx = "01", c = c, n = 10 })
		local notes = { { 0.3, "ANGOLO 37°" }, { 0.65, "RIMBALZI: 3" }, { 1.0, "PROBABILITA' 99,9%" } }
		for i = 1, 3 do
			G.after(notes[i][1], function()
				S.show("label", path(cuts[i + 1] * 0.9) + UP * 3, { tx = notes[i][2], c = cB, size = 0.7 })
			end, "supercomputer conti")
		end
		S.warn(P, 3.6, 1.95, c)
		S.seq({
			{ 1.2, function()
				if not (u.alive and S.enemy(u, 80)) then
					return
				end
				S.say(u.model, "LANCIO!", cS, 0.5)
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cS, mat = "Metal", pos = path(0), life = 1.6 })
				local bounced = { false, false }
				S.anim(0.75, function(a)
					if not ball.Parent then
						return
					end
					ball.CFrame = CFrame.new(path(a)) * CFrame.Angles(a * 12, 0, 0)
					for i = 1, N do
						if dots[i].Parent and i / (N + 1) <= a then
							S.remove(dots[i])
						end
					end
					for j = 1, 2 do
						if not bounced[j] and a >= cuts[j + 1] then
							bounced[j] = true
							S.show("label", path(a) + UP * 3, { tx = "BOING!", c = cS, size = 0.8 })
							S.fx("thud", { pos = S.ground(path(a)), r = 2 })
						end
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CALCOLO ESATTO!", c = c, size = 1.2 })
					S.fx("pulse", { c = c, pos = P, r = 4 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.6, 13 * k, { knock = 24, up = 8, stun = 0.6, fx = item.fx, bag = bag })
					S.fly(ball, ball.Position, S.ground(P + G.flatDir(O, P) * 7) + UP * 1.1, 0.5, 2, function()
						S.fade(ball, 0.3)
					end)
				end)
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
				calc(ps, item)
			end, "supercomputer")
		end,
	}
end
