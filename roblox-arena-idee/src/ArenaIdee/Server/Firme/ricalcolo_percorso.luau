-- RICALCOLO DEL PERCORSO (stella R, move): il navigatore ti porta su un'altra strada, come sempre. In piu'
-- spunta la FRECCETTA blu del navigatore, grande come un'auto, con la sua vocina: "TRA 50 METRI GIRA A
-- DESTRA..." e gira a sinistra. "RICALCOLO..." Prova di qua, prova di la', poi si decide: attorno al
-- nemico si disegna una INVERSIONE A U luminosa (l'avviso) e la freccetta la percorre a tutta, travolgendolo.
-- "HAI RAGGIUNTO LA DESTINAZIONE."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 140, 255)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local NP = 7

	local function nav(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 70)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[2] or BLUE
		local cN = item.colors[1] or Color3.fromRGB(25, 25, 30)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local start = S.ground(G.pos(u))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- la U: entra dritta passando sul nemico, gira dietro di lui e torna indietro di fianco
		local pts = {}
		local S0 = P - d * 8
		local C = P + d * 3 + side * 2.5
		pts[1] = S0
		pts[2] = P
		for i = 0, 4 do
			local a = math.pi * i / 4
			pts[#pts + 1] = C + (-side * math.cos(a) + d * math.sin(a)) * 2.5
		end
		pts[#pts + 1] = P + side * 5 - d * 8
		local L = 3.4
		local wa = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.2, 3), color = cA, neon = true, life = L })
		local wb = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.2, 3), color = cA, neon = true, life = L })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4.5, 4.5), color = WHITE, transp = 0.4, life = L })
		local segs = {}
		for i = 1, NP do
			segs[i] = S.part({ size = Vector3.new(2.4, 0.12, 1), color = c, neon = true, transp = 1, life = L })
		end
		local st = { pos = start + d * 3, dir = d, spin = 0 }
		S.loop(function()
			if not wa.Parent then
				return false
			end
			local f = S.face(st.pos + UP * 1.2, st.dir) * CFrame.Angles(0, st.spin, 0)
			-- due cunei affiancati = la punta della freccia, sdraiata e inclinata verso l'alto
			wa.CFrame = f * CFrame.new(-0.9, 0, 0) * CFrame.Angles(0, 0.45, 0) * CFrame.Angles(0, 0, math.pi / 2)
			wb.CFrame = f * CFrame.new(0.9, 0, 0) * CFrame.Angles(0, -0.45, 0) * CFrame.Angles(0, 0, -math.pi / 2)
			disc.CFrame = CFrame.new(st.pos + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		local function go(to, dur)
			local from = st.pos
			local dd = G.flatDir(from, to)
			if dd.Magnitude > 0.1 then
				st.dir = dd
			end
			S.anim(dur, function(a)
				st.pos = from:Lerp(to, S.ease.inOut(a))
			end)
		end
		S.show("bubble", st.pos + UP * 4, { tx = "TRA 50 METRI GIRA A DESTRA...", c = cA })
		local mid = start:Lerp(S0, 0.5)
		S.seq({
			{ 0.15, function()
				go(mid - side * 6, 0.45)
			end },
			{ 0.65, function()
				S.show("label", st.pos + UP * 4, { tx = "RICALCOLO...", c = cA, size = 0.8 })
				S.show("glyphs", st.pos + UP * 3, { tx = "?", c = WHITE, n = 5, mode = "spin" })
				S.anim(0.35, function(a)
					st.spin = a * math.pi * 2
				end, function()
					st.spin = 0
				end)
			end },
			{ 0.9, function()
				-- la U si accende per terra: e' l'avviso
				for i = 1, NP do
					local a, b = pts[i], pts[i + 1]
					if a and b then
						local sg = segs[i]
						G.after(i * 0.04, function()
							if sg.Parent then
								sg.Size = Vector3.new(2.4, 0.12, (b - a).Magnitude + 0.6)
								sg.CFrame = CFrame.lookAt((a + b) / 2 + UP * 0.12, b + UP * 0.12)
								sg.Transparency = 0.35
							end
						end, "ricalcolo U")
					end
				end
				S.warn(P, 3.5, 1, c)
				S.show("bubble", P + UP * 5, { tx = "FAI INVERSIONE A U!", c = cA })
				go(S0, 0.5)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				local seen = {}
				local n = #pts - 1
				local last = st.pos
				S.anim(0.7, function(a)
					local x = math.min(n, a * n)
					local i = math.min(n, math.floor(x) + 1)
					local f = x - (i - 1)
					local p = pts[i]:Lerp(pts[i + 1], math.clamp(f, 0, 1))
					st.dir = G.flatDir(pts[i], pts[i + 1])
					st.pos = p
					S.sweep(u, last + UP * 2, p + UP * 2, 2.6, 10 * k, { knock = 30, up = 8, stun = 0.3, fx = item.fx, bag = bag }, seen)
					last = p
				end)
				S.show("label", P + UP * 6, { tx = "INVERSIONE!", c = c, size = 1.2 })
			end },
			{ 2.4, function()
				S.show("bubble", P + UP * 5, { tx = "HAI RAGGIUNTO LA DESTINAZIONE.", c = cN })
				S.show("sparkle", st.pos + UP, { c = cA })
				for i = 1, NP do
					S.fade(segs[i], 0.5)
				end
			end },
			{ 2.9, function()
				S.fade(wa, 0.3)
				S.fade(wb, 0.3)
				S.fade(disc, 0.3)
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
				nav(ps, item)
			end, "ricalcolo_percorso")
		end,
	}
end
