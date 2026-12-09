-- SEDANO (stella J, melee): i due colpi croccanti restano. Al primo colpo e poi ogni terzo spezzi un gambo
-- di sedano gigante "CROC!" e dalla rottura escono i suoi FILI, lunghi ed elastici: corrono sulla corsia
-- fino al nemico e gli si avvolgono attorno ("LEGATO!"). Poi il sedano tira come un elastico, il nemico
-- arriva di corsa verso di te e i due mezzi gambi si richiudono su di lui: "CROC! CROC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 210, 90)
	local PALE = Color3.fromRGB(210, 240, 170)

	local function strings(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, PALE)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = G.pos(u) + d * 2.5 + UP * 1.5
		-- il gambo gigante, in due meta'
		local half = {}
		for i = 1, 2 do
			half[i] = S.part({ size = Vector3.new(1.1, 0.7, 3), color = cG, mat = "SmoothPlastic", life = 3 })
		end
		local st = { open = 0, snap = 0 }
		local fib = {}
		for i = 1, 3 do
			fib[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = PALE, life = 3, transp = 1 })
		end
		local tgt = e
		local reach = 0
		S.loop(function(dt, t)
			if not half[1].Parent then
				return false
			end
			local base = G.pos(u) + d * 2.5 + UP * 1.5
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local ang = sgn * (0.15 + st.open * 0.9) * st.snap
				half[i].CFrame = CFrame.lookAt(base, base + d) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -1.5)
			end
			if reach > 0 and tgt and tgt.alive then
				local tp = G.pos(tgt) + UP * 0.5
				for i = 1, 3 do
					local off = side * math.sin(t * 9 + i * 2) * 0.4 + UP * (i - 2) * 0.35
					local a = base + d * 0.5 + off * 0.3
					local b = a:Lerp(tp + off, reach)
					local len = (b - a).Magnitude
					fib[i].Transparency = 0
					fib[i].Size = Vector3.new(0.15, 0.15, math.max(len, 0.1))
					fib[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			else
				for i = 1, 3 do
					fib[i].Transparency = 1
				end
			end
			return true
		end, 3)
		S.say(H + UP * 2, "CROC!", cG, 0.5)
		S.anim(0.15, function(a)
			st.snap = a
		end)
		local P
		S.seq({
			{ 0.15, function()
				if not (u.alive and tgt.alive) then
					return
				end
				P = S.ground(G.pos(tgt))
				S.fx("line", { from = S.ground(H) + UP * 0.2, to = P + UP * 0.2, c = c, w = 1 })
				S.warn(P, 2.8, 0.6, c)
				S.show("props", H, { c = PALE, n = 4, mode = "cyl" })
			end },
			{ 0.45, function()
				S.anim(0.3, function(a)
					reach = a
				end)
			end },
			{ 0.75, function()
				if not (u.alive and P) then
					reach = 0
					return
				end
				local n, list = S.hit(u, P, 2.8, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				if n > 0 then
					tgt = list[1].u
					S.show("label", G.pos(tgt) + UP * 4.5, { tx = "LEGATO!", c = PALE, size = 0.9 })
					S.show("ring", G.pos(tgt), { c = PALE, r = 2, dur = 0.4 })
				else
					reach = 0
				end
			end },
			{ 1.1, function()
				if not (u.alive and tgt and tgt.alive and reach > 0) then
					reach = 0
					return
				end
				-- tira come un elastico
				S.say(half[1], "BOING!", PALE, 0.5)
				local pull = G.flatDir(G.pos(tgt), G.pos(u))
				local dist = (G.pos(tgt) - G.pos(u)).Magnitude
				G.knock(tgt, pull * math.clamp(dist * 3.2, 15, 70) + UP * 14)
				S.anim(0.35, function(a)
					reach = 1 - a * 0.6
					st.open = a
				end)
				S.warn(S.ground(G.pos(u) + d * 3.5), 3, 0.55, c)
			end },
			{ 1.65, function()
				reach = 0
				if not (u.alive and tgt and tgt.alive) then
					return
				end
				-- i due mezzi gambi si richiudono: due morsi croccanti
				for j = 1, 2 do
					G.after((j - 1) * 0.25, function()
						if not (u.alive and tgt.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.open = 1 - a
						end, function()
							st.open = 0.6
						end)
						local close = (G.pos(tgt) - G.pos(u)).Magnitude < 22
						if close then
							S.show("label", G.pos(tgt) + UP * (4 + j * 0.6), { tx = "CROC!", c = cG, size = 1 + j * 0.15 })
							S.show("props", G.pos(tgt) + UP, { c = PALE, n = 3, mode = "cube" })
							S.hitOne(u, tgt, (j == 1 and 4 or 6) * k, { knock = (j == 2) and 22 or 4, fx = item.fx, bag = w })
						end
					end, "sedano croc")
				end
			end },
			{ 2.4, function()
				S.fade(half[1], 0.3)
				S.fade(half[2], 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.filiT or -10) < 2.6 then
				return
			end
			w.filiT = G.now()
			strings(ps, item, w)
		end,
	}
end
