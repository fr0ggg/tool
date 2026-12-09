-- LINGUACCIA (stella D, sparo): le pernacchie normali restano. Al primo colpo e poi ogni 4 fai la
-- LINGUACCIA GIGANTE: "BLEEEH!", la lingua rosa si srotola a onde fino al nemico (in fondo si accende
-- il cerchio: l'avviso). "SPLAT!": gli lecca la faccia, che resta bagnata e gocciolante, e lui offeso
-- ("CHE SCHIFO!") gira confuso. La lingua torna indietro con uno "SLURP" e schizza saliva sugli altri.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TONGUE = Color3.fromRGB(240, 110, 140)
	local SPIT = Color3.fromRGB(170, 220, 255)
	local N = 6

	local function tongue(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local t = G.nearestEnemy(u.team, S.aim(u, ps.aim, 20), 10) or S.enemy(u, 28)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 28 then
			return false
		end
		print("LING tongue", (G.pos(t) - G.pos(u)).Magnitude)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or TONGUE)
		local endp = G.pos(t) + UP * 1.5 -- mira bloccata: chi si sposta in tempo la evita
		S.warn(S.ground(endp), 2.5, 0.6, c)
		S.say(u.model, "BLEEEH!", c, 0.9)
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.9, 0.35, 1), color = c, mat = "SmoothPlastic", life = 1.6 })
		end
		local tip = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.6, 1.3), color = c, life = 1.6 })
		local function draw(reach, wave)
			if not u.root then
				return
			end
			local a = u.root.Position + UP * 1.9
			local b = endp
			local side = Vector3.new(-(b - a).Unit.Z, 0, (b - a).Unit.X)
			local prev = a
			for i = 1, N do
				local f = (i / N) * reach
				local p = a:Lerp(b, f) + side * math.sin(f * 9 + wave) * (1 - reach) * 1.2
				local len = math.max(0.1, (p - prev).Magnitude)
				segs[i].Size = Vector3.new(0.9 - i * 0.05, 0.35, len)
				segs[i].CFrame = CFrame.lookAt((p + prev) / 2, p)
				prev = p
			end
			tip.CFrame = CFrame.new(prev)
		end
		-- si srotola ondeggiando (0,6 s), resta un attimo, poi torna indietro
		S.anim(0.6, function(a)
			draw(S.ease.out(a), a * 10)
		end, function()
			print("LING end", t.alive, (G.pos(t)-endp).Magnitude)
			if t.alive and Vector3.new(G.pos(t).X - endp.X, 0, G.pos(t).Z - endp.Z).Magnitude < 3.5 then
				S.hitOne(u, t, 8 * k, { knock = 12, fx = item.fx, bag = w })
				S.status(t, "confuse", 1.8, 1, u)
				S.show("label", endp + UP * 2, { tx = "SPLAT!", c = c, size = 1.3 })
				S.say(t.model or G.pos(t), "CHE SCHIFO!", SPIT, 1.2)
				-- faccia bagnata: una patina lucida che gocciola per un po'
				local wet = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = SPIT, mat = "Glass", transp = 0.55, life = 2 })
				S.anim(1.8, function(a2)
					if t.alive and wet.Parent then
						wet.CFrame = CFrame.new(G.pos(t) + UP * 2.4)
						wet.Transparency = 0.55 + a2 * 0.4
					end
				end)
				S.show("props", t, { mode = "ball", c = SPIT, n = 6, r = 2, size = 0.3 })
			else
				S.show("label", endp + UP * 2, { tx = "MANCATO!", c = c })
			end
			-- saliva che schizza sugli altri vicini (avviso sotto ognuno)
			local others = S.targets(u.team, endp, 10)
			for i = 1, #others do
				local o = others[i].u
				if o ~= t and i <= 4 then
					local p = S.ground(G.pos(o))
					S.warn(p, 2, 0.5, SPIT)
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SPIT, mat = "Glass", life = 1.2 })
					S.fly(drop, endp, p + UP, 0.5, 3, function()
						S.hit(u, p, 2, 3 * k, { knock = 8, slow = 1, bag = w })
						S.remove(drop)
					end)
				end
			end
			S.say(u.model, "SLURP", c, 0.6)
			S.anim(0.3, function(a)
				draw(1 - a, 0)
			end, function()
				for i = 1, N do
					S.remove(segs[i])
				end
				S.remove(tip)
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			print("LING use", w and w.n)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return tongue(ps, item, w)
		end,
	}
end
