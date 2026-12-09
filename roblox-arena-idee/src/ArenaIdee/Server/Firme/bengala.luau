-- BENGALA (stella I, melee): le tre bruciatine a raffica restano. Al primo colpo e poi ogni terzo la
-- scintilla del bengala salta giu' e corre per terra attorno al nemico scrivendo una STELLA A CINQUE
-- PUNTE di fuoco ("FRSSSS!"), una riga dopo l'altra. Quando la stella si chiude: "STELLINA!", tutte le
-- righe sfrigolano insieme e bruciacchiano chi c'e' dentro, poi la stella si stacca e vola in cielo girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 230, 90)
	local SILVER = Color3.fromRGB(220, 225, 235)
	local ORDER = { 1, 3, 5, 2, 4, 1 }

	local function star(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 5.5
		local base = math.atan2(d.Z, d.X) + math.pi
		local V = {}
		for i = 1, 5 do
			local a = base + (i - 1) * math.pi * 2 / 5
			V[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.12
		end
		local segs = {}
		for i = 1, 5 do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.12, 0.1), color = c, neon = true, transp = 1, life = 3 })
		end
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = SILVER, neon = true, life = 3 })
		S.say(u.model, "FRSSSS!", c, 0.8)
		S.warn(P, R, 1.4, c)
		local function setSeg(i, A, B)
			local len = math.max(0.1, (B - A).Magnitude)
			segs[i].Transparency = 0.05
			segs[i].Size = Vector3.new(0.35, 0.12, len)
			segs[i].CFrame = CFrame.lookAt((A + B) / 2, B)
		end
		local hand = G.pos(u) + UP * 1.5
		S.fly(tip, hand, V[ORDER[1]], 0.25, 2)
		S.seq({
			{ 0.25, function()
				if not (u.alive and tip.Parent) then
					return
				end
				local last = 0
				S.anim(1.1, function(a)
					local f = a * 5
					local i = math.min(5, math.floor(f) + 1)
					local A, B = V[ORDER[i]], V[ORDER[i + 1]]
					local q = math.min(1, f - (i - 1))
					local p = A:Lerp(B, q)
					if i > last then
						if last > 0 then
							setSeg(last, V[ORDER[last]], V[ORDER[last + 1]])
						end
						S.show("sparkle", A + UP * 0.5, { c = c, n = 4 })
						last = i
					end
					setSeg(i, A, p)
					tip.CFrame = CFrame.new(p + UP * 0.4)
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.remove(tip)
				S.show("label", P + UP * 6, { tx = "STELLINA!", c = c, size = 1.2 })
				for i = 1, 5 do
					S.show("sparkle", V[i] + UP, { c = GOLD, n = 6, r = 1.5 })
				end
				S.hit(u, P, R, 9 * k, { knock = 8, up = 10, burn = 1.2, stun = 0.4, fx = item.fx, bag = w })
				-- la stella si stacca da terra e vola su girando
				local orig = {}
				for i = 1, 5 do
					orig[i] = CFrame.new(P):Inverse() * segs[i].CFrame
				end
				S.anim(0.8, function(a)
					for i = 1, 5 do
						if segs[i].Parent then
							segs[i].CFrame = CFrame.new(P + UP * (a * a * 14)) * CFrame.Angles(0, a * math.pi * 2, 0) * orig[i]
							segs[i].Transparency = a * 0.9
						end
					end
				end, function()
					S.show("firework", P + UP * 15, { c = c, c2 = SILVER, n = 12 })
					for i = 1, 5 do
						S.remove(segs[i])
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			-- il bengala colpisce a raffica: una stella alla volta (almeno 2,5 s tra una e l'altra)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.stellaT or -10) < 2.5 then
				return
			end
			w.stellaT = G.now()
			star(ps, item, w)
		end,
	}
end
