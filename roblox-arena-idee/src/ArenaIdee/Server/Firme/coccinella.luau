-- COCCINELLA (stella E, potere): oltre alla cura normale, una coccinella con sette puntini ti si posa
-- sulla spalla. Prima fa un giro di ricognizione sul nemico piu' vicino (cerchietto rosso) e gli tira due
-- puntini come palline fortunate ("PIC! PIC!"). Poi torna sulla spalla con cinque puntini: ogni colpo che
-- prendi le fa perdere un puntino e ti restituisce parte del danno ("FIU', FORTUNA!"). Quando i puntini
-- finiscono (o dopo 7 s) apre le ali, vola via e ti lascia una piccola cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 30)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function ladybug(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cr = item.colors[1] or RED
		local cd = item.colors[2] or BLACK
		local ce = G.fxColor(item.fx, cr)
		-- corpo, testa, due elitre che si aprono e i puntini
		local body = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.6, 1.3), color = cd, life = 9 })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.45, 0.5), color = cd, life = 9 })
		local wings = {
			S.part({ size = Vector3.new(0.55, 0.3, 1.2), color = cr, life = 9 }),
			S.part({ size = Vector3.new(0.55, 0.3, 1.2), color = cr, life = 9 }),
		}
		local dots = {}
		for i = 1, 7 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = cd, life = 9 })
		end
		local st = { pos = G.pos(u) + UP * 3, open = 0, n = 7, mode = "shoulder", done = false }
		local function draw()
			local cf = CFrame.lookAt(st.pos, st.pos + S.dir(u))
			if body.Parent then
				body.CFrame = cf
			end
			if head.Parent then
				head.CFrame = cf * CFrame.new(0, 0, -0.7)
			end
			for s = 1, 2 do
				local sg = (s == 1) and -1 or 1
				if wings[s].Parent then
					wings[s].CFrame = cf * CFrame.new(sg * 0.28, 0.2, 0) * CFrame.Angles(0, 0, sg * st.open * 1.2)
				end
			end
			for i = 1, st.n do
				if dots[i].Parent then
					local sg = (i % 2 == 0) and -1 or 1
					local row = math.floor((i - 1) / 2)
					dots[i].CFrame = cf * CFrame.new(sg * 0.28, 0.38, -0.35 + row * 0.25) * CFrame.Angles(0, 0, sg * st.open * 1.2)
				end
			end
		end
		local function shoulder()
			return G.pos(u) + UP * 2.6 + Vector3.new(-S.dir(u).Z, 0, S.dir(u).X) * 1
		end
		local function lose()
			if st.n > 0 and dots[st.n] then
				local d = dots[st.n]
				st.n = st.n - 1
				S.fly(d, d.Position, d.Position + UP * 3, 0.4, 1, function()
					S.remove(d)
				end)
			end
		end
		S.say(u.model, "PORTAFORTUNA!", ce, 0.9)
		local hp0 = G.getHp(u)
		local scout
		S.loop(function(dt, t)
			if not u.alive or st.done then
				return false
			end
			if st.mode == "shoulder" then
				st.pos = st.pos:Lerp(shoulder(), math.min(1, dt * 12))
				-- protezione: ogni colpo preso = un puntino in meno e parte del danno restituita
				local hp = G.getHp(u)
				if hp < hp0 - 0.5 and t > 0.3 and st.n > 0 then
					G.heal(u, (hp0 - hp) * 0.5)
					lose()
					S.say(u.model, "FIU', FORTUNA!", ce, 0.6)
					hp = G.getHp(u)
				end
				hp0 = hp
			elseif st.mode == "scout" and scout then
				local tp = scout.alive and G.pos(scout) or st.pos
				local ang = t * 7
				st.pos = st.pos:Lerp(tp + UP * 4 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3, math.min(1, dt * 8))
			end
			st.open = (st.mode == "shoulder") and 0 or (0.5 + 0.3 * math.sin(t * 40))
			draw()
			if st.n <= 0 or t > 7 then
				-- vola via e lascia la cura
				st.done = true
				st.open = 1
				draw()
				S.say(u.model, "TI LASCIO LA FORTUNA!", cr, 0.8)
				G.heal(u, 6 * math.min(k, 1.5))
				local parts = { body, head, wings[1], wings[2] }
				for i = 1, 7 do
					parts[#parts + 1] = dots[i]
				end
				local away = st.pos + UP * 14 + S.dir(u) * 6
				for i = 1, #parts do
					local p = parts[i]
					if p.Parent then
						S.fly(p, p.Position, away + (p.Position - st.pos), 0.9, 2, function()
							S.remove(p)
						end)
					end
				end
				return false
			end
			return true
		end, 9)
		-- giro di ricognizione e due puntini tirati al nemico
		G.after(0.5, function()
			if not (u.alive and not st.done) then
				return
			end
			local e = S.enemy(u, 35)
			if not e then
				return
			end
			scout = e
			st.mode = "scout"
			S.say(st.pos, "BZZ!", cr, 0.5)
			local P = S.ground(G.pos(e))
			S.warn(P, 3, 0.8, ce)
			for j = 1, 2 do
				G.after(0.8 + (j - 1) * 0.25, function()
					if not (u.alive and st.n > 0) then
						return
					end
					local d = dots[st.n]
					st.n = st.n - 1
					S.say(P + UP * (3 + j), "PIC!", ce, 0.4)
					S.fly(d, d.Position, P + UP * 1.5, 0.15, 0, function()
						S.remove(d)
						if u.alive then
							S.fx("pop", { pos = P + UP * 1.5, r = 1.5, c = cr })
							S.hit(u, P, 3, 5 * k, { knock = 10, fx = item.fx, bag = bag })
						end
					end)
				end, "firma")
			end
			G.after(1.5, function()
				if not st.done then
					st.mode = "shoulder"
					hp0 = G.getHp(u)
				end
			end, "firma")
		end, "firma")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ladybug(ps, item)
		end,
	}
end
