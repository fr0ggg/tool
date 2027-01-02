-- PENTOLA (stella E, arma): i BONG normali restano. Al primo colpo e poi ogni sesto, attorno al nemico
-- spunta una BATTERIA DI CUCINA: tre pentoloni a semicerchio e due mestoli giganti per bacchette. Parte
-- l'assolo (il cerchio e' l'avviso, e la pentola che sta per suonare si illumina): "TUM!", "TUM!",
-- "BA-DUM!", ogni colpo rimbomba fino a lui. Gran finale: un coperchio sale sul suo piedistallo come un
-- piatto della batteria, i due mestoli lo centrano insieme e "TSSSH!": l'onda lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local DARK = Color3.fromRGB(45, 45, 55)
	local GOLD = Color3.fromRGB(240, 200, 80)

	local function solo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 14) or S.enemy(u, 30)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, GOLD)
		item.ready = math.max(item.ready or 0, G.now() + 3)
		local P = S.ground(G.pos(foe))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local pots = {}
		for i = 1, 3 do
			local a = (i - 2) * 1.1
			local at = P + (d * math.cos(a) + side * math.sin(a)) * 4.6
			local shell = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 3.4, 3.4), color = cS, mat = "Metal", life = L,
				cf = CFrame.new(at - UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2) })
			local skin = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = DARK, life = L,
				cf = CFrame.new(at + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
			pots[i] = { at = at, shell = shell, skin = skin }
			S.anim(0.3, function(f)
				if shell.Parent then
					shell.CFrame = CFrame.new(at + UP * (-1.2 + 2.4 * S.ease.back(f))) * CFrame.Angles(0, 0, math.pi / 2)
					skin.CFrame = CFrame.new(at + UP * (0.05 + 2.4 * S.ease.back(f))) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
		end
		-- i due mestoli: manico + conca
		local ladles = {}
		for i = 1, 2 do
			ladles[i] = {
				stick = S.part({ size = Vector3.new(0.3, 0.3, 4), color = item.colors[2] or DARK, life = L }),
				bowl = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cS, mat = "Metal", life = L }),
				sg = (i == 1) and 1 or -1,
			}
		end
		local function putLadle(l, p)
			if l.bowl.Parent then
				local top = p + UP * 2.6 - d * 2 + side * l.sg * 1.2
				l.bowl.CFrame = CFrame.new(p)
				l.stick.CFrame = CFrame.lookAt((p + top) / 2, top)
			end
		end
		putLadle(ladles[1], pots[1].at + UP * 5)
		putLadle(ladles[2], pots[3].at + UP * 5)
		local function strike(l, at, fn)
			S.anim(0.15, function(f)
				putLadle(l, at + UP * (5 - 2.4 * f * f))
			end, function()
				fn()
				S.anim(0.2, function(f)
					putLadle(l, at + UP * (2.6 + 2.4 * f))
				end)
			end)
		end
		S.say(P + UP * 7, "UN, DUE...", cS, 0.7)
		S.warn(P, 3.6, 1.9, c)
		local beats = { { 1, 1, "TUM!", 0.85 }, { 2, 2, "TUM!", 1.25 }, { 2, 3, "BA-DUM!", 1.65 } }
		for b = 1, 3 do
			local beat = beats[b]
			local pot = pots[beat[2]]
			S.seq({
				{ beat[4] - 0.5, function()
					if pot.skin.Parent then
						pot.skin.Color = c
					end
				end },
				{ beat[4] - 0.15, function()
					if not (u.alive and pot.skin.Parent) then
						return
					end
					strike(ladles[beat[1]], pot.at, function()
						pot.skin.Color = DARK
						S.show("label", pot.at + UP * 5, { tx = beat[3], c = c, size = 0.8 + b * 0.15 })
						S.show("ring", pot.at + UP * 2.5, { c = c, r = 6 })
						S.hit(u, P, 3.6, 3 * k, { knock = 4, fx = item.fx, bag = w })
					end)
				end },
			})
		end
		-- il coperchio-piatto sul piedistallo
		local C = P + d * 2.2
		local stand = S.part({ size = Vector3.new(0.3, 1, 0.3), color = DARK, mat = "Metal", life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 4.2, 4.2), color = GOLD, mat = "Metal", life = L })
		local st = { h = 0, wob = 0 }
		S.loop(function(dt, t)
			if not lid.Parent then
				return false
			end
			local h = 0.2 + 5.3 * st.h
			stand.Size = Vector3.new(0.3, math.max(0.2, h), 0.3)
			stand.CFrame = CFrame.new(C + UP * (h / 2))
			lid.CFrame = CFrame.new(C + UP * (h + 0.2)) * CFrame.Angles(0, t * 2, math.pi / 2 + 0.25 + math.sin(t * 30) * 0.12 * st.wob)
			return true
		end, L)
		S.seq({
			{ 1.9, function()
				S.anim(0.4, function(f)
					st.h = S.ease.out(f)
				end)
				S.warn(P, 6, 0.75, c)
				putLadle(ladles[1], C + side * 1.8 + UP * 9)
				putLadle(ladles[2], C - side * 1.8 + UP * 9)
			end },
			{ 2.45, function()
				S.anim(0.2, function(f)
					putLadle(ladles[1], C + side * (1.8 - 0.6 * f) + UP * (9 - 3.2 * f))
					putLadle(ladles[2], C - side * (1.8 - 0.6 * f) + UP * (9 - 3.2 * f))
				end)
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				st.wob = 1
				S.show("label", P + UP * 8, { tx = "TSSSH!", c = GOLD, size = 1.5 })
				S.show("ring", P + UP, { c = GOLD, r = 7, n = 3 })
				S.shake(P, 0.8)
				S.hit(u, P, 6, 7 * k, { knock = 14, stun = 1, fx = item.fx, bag = w })
			end },
			{ 3.0, function()
				S.fade(lid, 0.35)
				S.fade(stand, 0.35)
				for i = 1, 3 do
					S.fade(pots[i].shell, 0.35)
					S.fade(pots[i].skin, 0.35)
				end
				for i = 1, 2 do
					S.fade(ladles[i].stick, 0.35)
					S.fade(ladles[i].bowl, 0.35)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return solo(ps, item, w)
		end,
	}
end
