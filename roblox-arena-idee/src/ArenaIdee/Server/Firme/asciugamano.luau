-- ASCIUGAMANO (stella J, melee): le frustate con l'asciugamano bagnato restano. Al primo colpo e poi ogni
-- quarto lanci il TELO DA MARE: si stende per terra davanti al nemico, con il mare disegnato sopra a
-- righe azzurre. "C'E' IL MARE!": le righe cominciano a ondeggiare (il cerchio e' l'avviso), poi l'onda
-- disegnata si stacca dalla stoffa, si alza vera con la schiuma in cima e gli si rovescia addosso:
-- "SPLAAASH!". Lui resta fradicio e lento, e il telo torna piatto e asciutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local AZURE = Color3.fromRGB(110, 190, 240)
	local SEA = Color3.fromRGB(60, 150, 230)

	local function sea(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or WHITE
		local cB = item.colors[2] or AZURE
		local c = G.fxColor(item.fx, SEA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local T = P - d * 5
		local L = 2.8
		local towel = S.part({ size = Vector3.new(7, 0.15, 3.6), color = cA, mat = "Fabric", life = L })
		local stripes = {}
		for i = 1, 3 do
			stripes[i] = S.part({ size = Vector3.new(6.8, 0.18, 0.4), color = cB, mat = "Fabric", life = L })
		end
		local wave = S.part({ size = Vector3.new(7, 0.2, 1.6), color = c, transp = 0.2, life = L })
		local foam = S.part({ shape = "Cylinder", size = Vector3.new(7.2, 1, 1), color = WHITE, transp = 1, life = L })
		-- pos: dove sta il telo; wob: quanto ondeggiano le righe; h/z: altezza e avanzata dell'onda
		local st = { pos = u.root.Position + UP * 2, wob = 0, h = 0, z = 0 }
		local base = S.face(T, d)
		S.loop(function(dt, t)
			if not towel.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * (base - base.Position)
			towel.CFrame = cf
			for i = 1, 3 do
				local off = math.sin(t * 10 + i * 1.3) * 0.35 * st.wob
				stripes[i].CFrame = cf * CFrame.new(0, 0.05 + math.max(0, off) * 0.5, (i - 2) * 1.1 + off)
			end
			local wc = base * CFrame.new(0, st.h / 2 + 0.1, -st.z)
			wave.Size = Vector3.new(7, math.max(0.2, st.h), 1.6)
			wave.CFrame = wc
			foam.CFrame = wc * CFrame.new(0, st.h / 2, -0.5) * CFrame.Angles(0, math.pi / 2, 0)
			foam.Transparency = st.h > 1 and 0.1 or 1
			return true
		end, L)
		S.say(u.model, "C'E' IL MARE!", cB, 0.6)
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(T + UP * 0.1, a) + UP * (5 * a * (1 - a))
		end)
		S.warn(P, 3.5, 1.15, c)
		local seen = {}
		S.seq({
			{ 0.4, function()
				S.anim(0.5, function(a)
					st.wob = a
				end)
				S.show("glyphs", T + UP * 2, { tx = "~", c = cB, n = 5 })
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.h = 4.5 * S.ease.out(a)
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				local last = T + UP * 2
				S.anim(0.35, function(a)
					st.z = 7 * a
					st.h = 4.5 - 2 * a
					local now = T + d * st.z + UP * 2
					S.sweep(u, last, now, 3.2, 8 * k, { knock = 22, slow = 1.6, fx = item.fx, bag = w }, seen)
					last = now
				end, function()
					S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { mode = "ball", c = c, c2 = WHITE, n = 12, size = 0.4 })
					S.anim(0.3, function(a)
						st.h = 2.5 * (1 - a)
					end)
				end)
			end },
			{ 1.9, function()
				st.wob = 0
				S.say(towel, "...ASCIUTTO!", cA, 0.5)
			end },
			{ 2.3, function()
				S.fade(towel, 0.4)
				S.fade(wave, 0.3)
				S.fade(foam, 0.3)
				for i = 1, 3 do
					S.fade(stripes[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.mareBusy or 0) then
				return
			end
			w.mareBusy = G.now() + 2.6
			sea(ps, item, w)
		end,
	}
end
