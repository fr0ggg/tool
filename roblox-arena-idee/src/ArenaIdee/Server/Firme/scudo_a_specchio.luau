-- SCUDO A SPECCHIO (stella H, shield): la bolla che rimanda indietro i colpi resta. In piu' dallo scudo
-- si staccano quattro specchi alti che volano attorno al nemico piu' vicino e lo chiudono in un quadrato:
-- e' la CASA DEGLI SPECCHI! Lui vede cento copie di se' ("QUALE SONO IO?!") e gira confuso, mentre a
-- terra si accende il cerchio. Poi gli specchi si stringono di colpo, "CRASH!", e si rompono in mille
-- scintille d'argento che lo spingono in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(215, 235, 255)
	local GOLD = Color3.fromRGB(255, 205, 70)

	local function house(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 5.5
		local dirs = { d, side, -d, -side }
		local panels = {}
		S.say(u.model, "SPECCHI, ANDATE!", c, 0.7)
		for i = 1, 4 do
			local m = S.part({ size = Vector3.new(4.5, 6, 0.3), color = GLASS, mat = "Glass", transp = 0.15, life = 2.4 })
			m.Reflectance = 0.6
			local frame = S.part({ size = Vector3.new(4.7, 0.35, 0.4), color = c, mat = "Metal", life = 2.4 })
			panels[i] = { m = m, f = frame, dir = dirs[i] }
		end
		local function place(i, pos)
			local pn = panels[i]
			if pn.m.Parent then
				pn.m.CFrame = CFrame.lookAt(pos, Vector3.new(P.X, pos.Y, P.Z))
			end
			if pn.f.Parent then
				pn.f.CFrame = CFrame.lookAt(pos + UP * 3.1, Vector3.new(P.X, pos.Y + 3.1, P.Z))
			end
		end
		-- gli specchi volano dallo scudo ai quattro lati del nemico
		S.anim(0.5, function(a)
			if not (u.alive and u.root) then
				return
			end
			for i = 1, 4 do
				local goal = P + panels[i].dir * R + UP * 3
				local from = u.root.Position + UP * 2
				place(i, from:Lerp(goal, S.ease.out(a)) + UP * (4 * a * (1 - a)))
			end
		end, function()
			if not u.alive then
				return
			end
			S.warn(P, R, 0.9, c)
			S.show("glyphs", P + UP * 4, { tx = "?_!_?", c = GLASS, c2 = c, n = 12, r = 4, dur = 0.9 })
			if e.alive then
				S.show("bubble", e, { tx = "QUALE SONO IO?!", c = Color3.new(1, 1, 1) })
				S.status(e, "confuse", 0.9, 1, u)
			end
			-- gli specchi tremano, poi si stringono
			S.anim(0.9, function(a)
				for i = 1, 4 do
					local wob = math.sin(a * 40 + i) * 0.15
					place(i, P + panels[i].dir * (R + wob) + UP * 3)
				end
			end, function()
				S.anim(0.15, function(a)
					for i = 1, 4 do
						place(i, P + panels[i].dir * (R - (R - 1.5) * a) + UP * 3)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "CRASH!", c = GLASS, size = 1.3 })
					S.show("sparkle", P + UP * 3, { c = GLASS, n = 16 })
					S.show("confetti", P + UP * 4, { c = GLASS, c2 = c, n = 14 })
					S.hit(u, P, R, 9 * k, { knock = 10, up = 22, fx = item.fx, bag = bag })
					for i = 1, 4 do
						S.fade(panels[i].m, 0.3)
						S.fade(panels[i].f, 0.3)
					end
				end)
			end)
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			house(ps, item)
		end,
	}
end
