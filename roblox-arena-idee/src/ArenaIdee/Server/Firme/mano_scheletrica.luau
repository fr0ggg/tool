-- MANO SCHELETRICA (stella G, arma): i due schiaffi d'osso gelidi restano. Al primo colpo e poi ogni quinto
-- la mano si stacca, vola davanti al nemico, si pianta per terra sul polso e conta con le dita ossute
-- "3... 2... 1..." mentre sotto di lui si accende il cerchio. Poi pollice e medio scattano: "TAC!", una
-- schicchera gigante che lo spara lontano e lo lascia lento. Le ossa tornano da te sbatacchiando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 228, 205)
	local XF = { -0.6, -0.2, 0.2, 0.6 } -- posizione delle quattro dita sul palmo

	local function flick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bone = item.colors[1] or BONE
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		local P = foe and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		local H = S.ground(P - d * 3.2)
		local palm = S.part({ size = Vector3.new(1.8, 1.8, 0.45), color = bone, life = 2.6 })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.3, 1.5, 0.3), color = bone, life = 2.6 })
		end
		local thumb = S.part({ size = Vector3.new(0.35, 1.1, 0.35), color = bone, life = 2.6 })
		-- fold[i]: 0 = dito dritto, 1 = piegato; base = dove sta il polso
		local fold = { 1, 0, 0, 0 }
		local thumbFold, lunge = 1, 0
		local baseCF = S.face(G.pos(u) + UP * 1.5, d)
		local function draw()
			if not palm.Parent then
				return false
			end
			local cf = baseCF * CFrame.new(0, 1.3, -lunge)
			palm.CFrame = cf
			for i = 1, 4 do
				fingers[i].CFrame = cf * CFrame.new(XF[i] * 1.3, 0.9, 0) * CFrame.Angles(-fold[i] * 2.2, 0, 0) * CFrame.new(0, 0.75, 0)
			end
			thumb.CFrame = cf * CFrame.new(-1, 0, 0) * CFrame.Angles(-thumbFold * 1.3, 0, 0.7) * CFrame.new(0, 0.55, 0)
			return true
		end
		S.loop(function(dt, t)
			return draw() and t < 2.5
		end, 2.6)
		-- 1) vola davanti al nemico e si pianta sul polso
		local start = baseCF
		local goalCF = S.face(H, d)
		S.anim(0.4, function(a)
			local p = start.Position:Lerp(goalCF.Position, a) + UP * math.sin(a * math.pi) * 4
			baseCF = S.face(p, d) * CFrame.Angles(0, a * math.pi * 2, 0)
		end, function()
			baseCF = goalCF
			S.fx("thud", { pos = H, r = 2 })
		end)
		S.warn(P, 3.5, 1.2, c)
		-- 2) conta con le dita: 3, 2, 1
		for i = 1, 3 do
			S.seq({ { 0.45 + (i - 1) * 0.3, function()
				if palm.Parent then
					S.show("label", H + UP * 5, { tx = tostring(4 - i), c = bone, size = 0.8 })
					S.anim(0.12, function(a)
						fold[5 - i] = a
					end)
				end
			end } })
		end
		S.seq({
			{ 1.3, function()
				if palm.Parent then
					S.say(palm, "...", bone, 0.3)
					thumbFold = 1
					fold[3] = 1
				end
			end },
			-- 3) TAC! il medio scatta in avanti
			{ 1.6, function()
				if not (u.alive and palm.Parent) then
					return
				end
				S.anim(0.1, function(a)
					fold[3] = 1 - a * 1.6
					thumbFold = 1 - a
					lunge = a * 1.5
				end)
				S.show("label", P + UP * 4, { tx = "TAC!", c = c, size = 1.3 })
				S.fx("pop", { c = bone, pos = P + UP, r = 3 })
				S.hit(u, P, 3.5, 11 * k, { knock = 70, up = 22, slow = 2, fx = item.fx, bag = w })
			end },
			-- 4) torna da te sbatacchiando
			{ 1.9, function()
				local from = baseCF.Position
				S.say(palm, "CLAC CLAC", bone, 0.5)
				S.anim(0.55, function(a)
					if u.alive and u.root then
						local p = from:Lerp(G.pos(u) + UP * 1.5, a)
						baseCF = S.face(p, d) * CFrame.Angles(math.sin(a * 30) * 0.4, 0, 0)
					end
				end, function()
					S.remove(palm)
					S.remove(thumb)
					for i = 1, 4 do
						S.remove(fingers[i])
					end
				end)
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			flick(ps, item, w)
		end,
	}
end
