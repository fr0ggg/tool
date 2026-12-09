-- ARCO LUNGO (stella H, shoot): le frecce che trapassano restano. Al primo tiro e poi ogni quarto pianti un
-- picchetto ai tuoi piedi e scocchi una FRECCIA CON LA CORDA: passa oltre il nemico e si pianta per terra
-- dietro di lui, lasciando una corda tesa all'altezza della pancia che brilla ("TESA!"). Poi la pizzichi come
-- la corda di un arco gigante: "TWANNNG!", l'onda corre lungo la corda e lancia in aria chi ci sta vicino.
-- Un secondo pizzico piu' basso, "TWONG!", poi la corda si spezza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(240, 230, 200)
	local WOOD = Color3.fromRGB(110, 75, 45)
	local N = 10

	local function rope(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local goal = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 30)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 230, 120))
		local base = S.ground(G.pos(u))
		local d = G.flatDir(base, goal)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local LEN = math.clamp((goal - base).Magnitude + 8, 18, 40)
		local A = base + d * 1.5 + UP * 2.5
		local B = base + d * LEN + UP * 2.5
		-- picchetto, corsia d'avviso, freccia
		S.part({ size = Vector3.new(0.6, 3, 0.6), cf = CFrame.new(A - UP * 1), color = WOOD, mat = "Wood", life = 3.2 })
		S.part({ size = Vector3.new(2.6, 0.1, LEN), cf = S.face(base + d * (LEN / 2) + UP * 0.07, d), color = c, neon = true, transp = 0.55, life = 2.7 })
		local arrow = S.part({ size = Vector3.new(0.3, 0.3, 4.5), color = WOOD, mat = "Wood", life = 3.2 })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.7, 1), color = c, neon = true, life = 3.2 })
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.18, 0.18, 0.2), color = ROPE, mat = "Fabric", life = 3.2 })
		end
		local st = { head = A, amp = 0, phase = 0 }
		local function draw(t)
			arrow.CFrame = CFrame.lookAt(st.head - d * 2, st.head)
			tip.CFrame = CFrame.lookAt(st.head + d * 0.4, st.head + d * 2) * CFrame.Angles(0, math.pi, 0)
			local prev = A
			for i = 1, N do
				local s = i / N
				local p = A:Lerp(st.head, s) + UP * (st.amp * math.sin(math.pi * s) * math.sin(st.phase * t))
				local len = (p - prev).Magnitude
				segs[i].Size = Vector3.new(0.18, 0.18, math.max(0.1, len))
				segs[i].CFrame = CFrame.lookAt((p + prev) / 2, p)
				prev = p
			end
		end
		draw(0)
		S.say(u.model, "TENDI...", c, 0.6)
		local seen = {}
		S.loop(function(dt, t)
			if not arrow.Parent then
				return false
			end
			if t >= 0.6 and t < 0.9 then
				-- la freccia vola trascinandosi la corda
				local nxt = A:Lerp(B, (t - 0.6) / 0.3)
				S.sweep(u, st.head, nxt, 1.5, 4 * k, { knock = 4, fx = item.fx, bag = w }, seen)
				st.head = nxt
			elseif t >= 0.9 and not st.planted then
				st.planted = true
				st.head = B
				S.show("label", B + UP * 3, { tx = "TOC!", c = WOOD, size = 0.8 })
				S.say(segs[5], "TESA!", ROPE, 0.6)
				for i = 1, N do
					segs[i].Material = Enum.Material.Neon
					segs[i].Color = c
				end
			end
			-- vibra dopo ogni pizzico e si smorza
			st.amp = math.max(0, st.amp - dt * 2.5)
			draw(t)
			return t < 3
		end, 3.1)
		for n = 1, 2 do
			S.seq({ { 1.6 + (n - 1) * 0.7, function()
				if not u.alive then
					return
				end
				st.amp = (n == 1) and 2.2 or 1.4
				st.phase = 40
				S.show("label", A:Lerp(B, 0.5) + UP * 4, { tx = (n == 1) and "TWANNNG!" or "TWONG!", c = c, size = (n == 1) and 1.2 or 0.9 })
				S.fx("line", { c = c, from = A, to = B, w = 0.4 })
				S.line(u, A, B, 2.2, ((n == 1) and 8 or 5) * k, { knock = 10, up = (n == 1) and 22 or 10, slow = (n == 2) and 1.2 or nil, fx = item.fx, bag = w })
			end } })
		end
		S.seq({ { 2.75, function()
			S.show("label", B + UP * 3, { tx = "STRAP!", c = ROPE, size = 0.8 })
			for i = 1, N do
				S.fade(segs[i], 0.3)
			end
			S.fade(arrow, 0.4)
			S.fade(tip, 0.4)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			rope(ps, item, w)
		end,
	}
end
