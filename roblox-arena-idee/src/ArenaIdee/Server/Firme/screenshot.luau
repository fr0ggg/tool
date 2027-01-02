-- SCREENSHOT (stella G, aura): il "click" che congela attorno a te resta. In piu' sul nemico piu' vicino
-- compare una freccetta del mouse gigante che trascina un rettangolo di selezione tratteggiato da un angolo
-- all'altro: "SORRIDI!" (il cerchio d'avviso). Poi "CLICK!": lampo bianco e chi e' nel riquadro resta
-- congelato nella foto. La foto si stampa, si alza da terra e vola da te: "SALVATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(120, 200, 255)
	local H = 5

	local function snap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cw = item.colors[1] or WHITE
		local cs = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cs)
		local bag = { item = item }
		local P = S.ground(G.pos(e))
		local f = G.flatDir(G.pos(u), P)
		local s = Vector3.new(-f.Z, 0, f.X)
		local A = P - s * H - f * H + UP * 0.2
		-- quattro lati del rettangolo e la freccetta
		local sides = {}
		for i = 1, 4 do
			sides[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = cs, neon = true, life = 2 })
		end
		local cursor = S.part({ shape = "Wedge", size = Vector3.new(0.4, 2.2, 1.6), color = cw, life = 1.6 })
		local function bar(p, a, b)
			local len = math.max(0.2, (b - a).Magnitude)
			p.Size = Vector3.new(0.25, 0.25, len)
			if len > 0.21 then
				p.CFrame = CFrame.lookAt((a + b) / 2, b)
			else
				p.CFrame = CFrame.new(a)
			end
		end
		S.warn(P, H, 1.1, c)
		S.say(P + UP * 6, "SORRIDI!", cs, 0.9)
		S.anim(0.7, function(a)
			local x, z = H * 2 * S.ease.out(a), H * 2 * S.ease.out(a)
			local B = A + s * x + f * z
			local C1, C2 = A + s * x, A + f * z
			bar(sides[1], A, C1)
			bar(sides[2], C1, B)
			bar(sides[3], B, C2)
			bar(sides[4], C2, A)
			if cursor.Parent then
				cursor.CFrame = CFrame.lookAt(B + UP * 1.2, B + UP * 1.2 + f) * CFrame.Angles(0.5, 0, 0)
			end
		end)
		S.seq({
			{ 1.1, function()
				S.remove(cursor)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLICK!", c = cw, size = 1.2 })
				S.show("flash", P, { c = cw, r = 14 })
				S.flash(P + UP * 2, cw, 8)
				local list = S.targets(u.team, P, H * 1.5)
				for i = 1, #list do
					local v = list[i].u
					local d = G.pos(v) - P
					if math.abs(d:Dot(s)) <= H + 0.5 and math.abs(d:Dot(f)) <= H + 0.5 then
						S.hitOne(u, v, 10 * k, { knock = 5, freeze = 1.3, fx = item.fx, bag = bag })
						S.show("glyphs", v, { tx = "*", c = cs, n = 6, dur = 1.2 })
					end
				end
				for i = 1, 4 do
					if sides[i].Parent then
						sides[i].Color = cw
					end
				end
			end },
			{ 1.5, function()
				for i = 1, 4 do
					S.remove(sides[i])
				end
				if not (u.alive and u.root) then
					return
				end
				-- la foto: cornice bianca con dentro il colore della scena, vola dal giocatore
				local photo = S.part({ size = Vector3.new(4, 3, 0.2), cf = CFrame.new(P + UP * 2), color = cw, life = 1.8 })
				local pic = S.part({ size = Vector3.new(3.4, 2.4, 0.22), cf = CFrame.new(P + UP * 2), color = cs, neon = true, transp = 0.2, life = 1.8 })
				local from = P + UP * 2
				S.anim(0.9, function(a)
					if not (u.alive and u.root and photo.Parent) then
						return
					end
					local to = u.root.Position + UP * 4
					local p = from:Lerp(to, S.ease.inOut(a)) + UP * 4 * math.sin(a * math.pi)
					local cf = CFrame.lookAt(p, p + f) * CFrame.Angles(0, a * math.pi * 4, 0)
					photo.CFrame = cf
					pic.CFrame = cf
				end, function()
					S.say(u.model, "SALVATO!", cs, 0.9)
					S.fade(photo, 0.3)
					S.fade(pic, 0.3)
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
			snap(ps, item)
		end,
	}
end
