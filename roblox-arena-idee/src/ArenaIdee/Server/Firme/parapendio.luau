-- PARAPENDIO (stella K, move): ti lanci e plani sopra la testa di tutti come sempre. In piu' sotto il nemico
-- si dipinge un BERSAGLIO da gara di atterraggio, bianco e rosso (l'avviso). Un pilotino col suo parapendio
-- scende a spirale dal cielo, giro dopo giro, e atterra coi piedi proprio al centro: "CENTRO! 10 PUNTI!".
-- Ma arriva una raffica ("FIUUU!"): la vela si gonfia di nuovo e lo trascina via di pancia sul prato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local BLUE = Color3.fromRGB(40, 110, 230)
	local RED = Color3.fromRGB(220, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local SUIT = Color3.fromRGB(60, 60, 70)

	local function glide(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or ORANGE
		local c2 = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local life = 3.4
		-- il bersaglio
		local rings = {}
		local rr = { 3.4, 2.4, 1.2 }
		local rc = { RED, WHITE, RED }
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1 + i * 0.02, rr[i] * 2, rr[i] * 2), color = rc[i], life = 2.4,
				cf = CFrame.new(P + UP * (0.06 + i * 0.02)) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		-- la vela (cinque spicchi ad arco), il pilota e i cordini
		local wing = {}
		for i = 1, 5 do
			wing[i] = S.part({ size = Vector3.new(1.7, 0.3, 2.2), color = (i % 2 == 1) and c1 or c2, life = life })
		end
		local pilot = S.part({ size = Vector3.new(0.8, 1.5, 0.7), color = SUIT, life = life })
		local helm = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c1, life = life })
		local lines = { S.part({ size = Vector3.new(0.06, 0.06, 1), color = WHITE, life = life }), S.part({ size = Vector3.new(0.06, 0.06, 1), color = WHITE, life = life }) }
		local st = { pos = P + UP * 22 - d * 8, look = d, belly = 0 }
		S.loop(function(dt, t)
			if not pilot.Parent then
				return false
			end
			local pcf = S.face(st.pos, st.look) * CFrame.Angles(-1.4 * st.belly, 0, 0)
			pilot.CFrame = pcf
			helm.CFrame = pcf * CFrame.new(0, 1.1, 0)
			local wc = S.face(st.pos + UP * 5.5 - st.look * (1.5 * st.belly), st.look)
			for i = 1, 5 do
				local a = (i - 3) * 0.38
				wing[i].CFrame = wc * CFrame.new(math.sin(a) * 4, math.cos(a) * 1.4 - 1.4, 0) * CFrame.Angles(0, 0, -a)
			end
			for s = 1, 2 do
				local tip = (wc * CFrame.new((s == 1) and -3.7 or 3.7, -0.9, 0)).Position
				local hand = (pcf * CFrame.new(0, 0.6, 0)).Position
				lines[s].Size = Vector3.new(0.06, 0.06, (tip - hand).Magnitude)
				lines[s].CFrame = CFrame.lookAt((tip + hand) / 2, tip)
			end
			return t < life
		end, life)
		S.say(P + UP * 5, "PRONTI ALL'ATTERRAGGIO!", c1, 0.8)
		S.warn(P, 3.4, 1.25, c)
		-- spirale in discesa (un giro e mezzo), poi gli ultimi metri dritti sul centro
		local a0 = math.atan2(-d.Z, -d.X)
		S.anim(1.0, function(a)
			local ang = a0 + a * math.pi * 3
			local r = 8 * (1 - a) + 1.5
			local y = 22 - 18 * a
			local q = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * y
			local tan = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			st.pos = q
			st.look = tan
		end, function()
			local from = st.pos
			S.anim(0.25, function(a)
				st.pos = from:Lerp(P + UP * 1.4, a)
			end)
		end)
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CENTRO! 10 PUNTI!", c = c1, size = 1.2 })
				S.show("ring", P + UP * 0.3, { c = RED, r = 3.4, dur = 0.35 })
				S.shake(P, 0.5)
				S.hit(u, P, 3.4, 8 * k, { knock = 24, up = 10, stun = 0.4, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				S.say(helm, "FIUUU! UNA RAFFICA!", c2, 0.6)
				S.warn(P + d * 5.5, 5.5, 0.55, c)
				S.fx("cone", { c = WHITE, dir = d, from = P - d * 4 + UP * 3, range = 10 })
			end },
			-- la vela si rigonfia e lo trascina via di pancia
			{ 2.0, function()
				st.look = d
				st.belly = 1
				local from = P + UP * 0.6
				local seen, last = {}, from
				S.anim(0.6, function(a)
					local cur = from + d * 11 * a
					st.pos = cur
					if u.alive then
						S.sweep(u, last, cur, 2.4, 3 * k, { knock = 20, fx = item.fx, bag = bag }, seen)
					end
					last = cur
				end, function()
					local f2 = st.pos
					st.belly = 0
					S.anim(0.7, function(a)
						st.pos = f2 + d * 6 * a + UP * 16 * a * a
					end, function()
						S.fade(pilot, 0.2)
						S.fade(helm, 0.2)
						for i = 1, 5 do
							S.fade(wing[i], 0.2)
						end
						S.remove(lines[1])
						S.remove(lines[2])
					end)
				end)
				S.show("smoke", P + d * 3, { c = Color3.fromRGB(150, 200, 110), n = 5, r = 2 })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			glide(ps, item)
		end,
	}
end
