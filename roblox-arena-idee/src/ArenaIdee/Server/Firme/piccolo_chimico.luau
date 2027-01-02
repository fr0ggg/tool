-- PICCOLO CHIMICO (stella M, aura): la nuvoletta colorata e puzzolente resta. In piu' vicino al nemico
-- spunta un BEUTONE di vetro con tre provette che ci versano dentro rosso, blu e giallo, una alla volta.
-- Il beutone diventa arcobaleno, trema, fa "BLUB BLUB..." e dal collo esce un serpentone di SCHIUMA
-- frizzante che fa un arco e ricade sul nemico: "SCHIUMAAA!". Poi le bolle scoppiano tutte: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(210, 240, 255)
	local FOAM = Color3.fromRGB(250, 250, 255)
	local TUBES = { Color3.fromRGB(255, 70, 90), Color3.fromRGB(70, 140, 255), Color3.fromRGB(255, 220, 50) }
	local WORDS = { "UN PO' DI ROSSO...", "BLU...", "GIALLO!" }

	local function lab(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(90, 220, 90)
		local c2 = item.colors[2] or Color3.fromRGB(170, 90, 230)
		local c = G.fxColor(item.fx, c1)
		local L = 4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = S.ground(P - d * 7 + Vector3.new(-d.Z, 0, d.X) * 2)
		local flask = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = GLASS, mat = "Glass", transp = 0.3, life = L, pos = F + UP * 1.5 })
		local liquid = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = GLASS, neon = true, transp = 0.4, life = L, pos = F + UP * 1.4 })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = GLASS, mat = "Glass", transp = 0.3, life = L, cf = CFrame.new(F + UP * 3.4) * CFrame.Angles(0, 0, math.pi / 2) })
		S.fx("spawn", { c = c2, pos = F, r = 2 })
		local st = { shake = 0, mix = GLASS }
		S.loop(function(dt, t)
			if not flask.Parent then
				return false
			end
			local wob = Vector3.new(math.sin(t * 45), 0, math.cos(t * 39)) * 0.15 * st.shake
			flask.CFrame = CFrame.new(F + UP * 1.5 + wob)
			liquid.CFrame = CFrame.new(F + UP * 1.4 + wob)
			liquid.Color = st.mix
			neck.CFrame = CFrame.new(F + UP * 3.4 + wob) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		-- tre provette che versano una alla volta
		for i = 1, 3 do
			local a = (i - 2) * 1.1
			local hold = F + UP * 5.5 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.5, 0.5), color = TUBES[i], neon = true, life = 1.6 + i * 0.3, cf = CFrame.new(hold) * CFrame.Angles(0, 0, math.pi / 2) })
			G.after((i - 1) * 0.3, function()
				if not tube.Parent then
					return
				end
				S.say(tube, WORDS[i], TUBES[i], 0.5)
				S.anim(0.25, function(x)
					if tube.Parent then
						tube.CFrame = CFrame.lookAt(hold, F + UP * 3.6) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, x * 0.6)
					end
				end)
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = TUBES[i], neon = true, life = 0.4, pos = hold })
				S.fly(drop, hold, F + UP * 3.4, 0.3, 0.5)
				local from = st.mix
				S.anim(0.3, function(x)
					st.mix = from:Lerp(TUBES[i], x * 0.7)
				end)
			end, "chimico provetta")
		end
		S.seq({
			{ 0.95, function()
				st.shake = 1
				st.mix = c
				S.say(flask, "BLUB BLUB...", c2, 0.7)
				S.show("glyphs", F + UP * 4, { tx = "oOo", c = FOAM, n = 5, mode = "up" })
				S.warn(P, 4.5, 1, c)
			end },
			{ 1.45, function()
				-- il serpentone di schiuma: palle che seguono un arco fino al nemico
				local A, B = F + UP * 4, P + UP * 1.2
				for j = 1, 7 do
					G.after(j * 0.06, function()
						if not flask.Parent then
							return
						end
						local f = j / 7
						local p = A:Lerp(B, f) + UP * (4 * 6 * f * (1 - f))
						local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * (1 + f * 0.6), color = (j % 2 == 0) and FOAM or c, mat = "SmoothPlastic", transp = 0.1, life = 2.3, pos = A })
						S.fly(ball, A, p, 0.25, 0)
						G.after(1.4, function()
							S.fade(ball, 0.4)
						end, "chimico bolla")
					end, "chimico schiuma")
				end
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SCHIUMAAA!", c = c, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = FOAM, n = 10 })
				S.hit(u, P, 4.5, 9 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = bag })
				st.shake = 0
				S.warn(P, 4.5, 0.6, FOAM)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOP!", c = c2, size = 1.1 })
				S.show("props", P + UP * 2, { c = FOAM, n = 10, mode = "ball" })
				S.hit(u, P, 4.5, 4 * k, { knock = 6, up = 6, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 3.4, function()
				S.fx("poof", { c = c2, pos = F + UP, r = 2.5 })
				S.fade(flask, 0.4)
				S.fade(liquid, 0.4)
				S.fade(neck, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				lab(ps, item)
			end, "piccolo chimico")
		end,
	}
end
