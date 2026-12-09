-- MOCIO (stella F, arma): le passate normali restano. Al primo colpo e poi ogni quinto pianti per terra il
-- cartello giallo "ATTENZIONE: BAGNATO!" e il mocio lava una lunga striscia di pavimento davanti a te
-- (la striscia luccica: e' l'avviso). Poi il pavimento diventa una saponetta: chi ci passa sopra fa uno
-- SCIVOLONE a gambe all'aria, gira su se stesso e resta lento e bagnato. La striscia resta tre secondi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(120, 200, 255)
	local SIGN = Color3.fromRGB(255, 215, 40)

	local function wet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local dir = S.dir(u, ps.aim)
		local L = 18 * math.clamp(item.size or 1, 0.8, 1.4)
		local W = 5
		local a = S.ground(G.pos(u) + dir * 2)
		local b = S.ground(G.pos(u) + dir * (2 + L))
		-- il cartello giallo a cavalletto, piantato di fianco
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local sp = a + side * 3
		local s1 = S.part({ size = Vector3.new(1.6, 2.4, 0.12), color = SIGN, life = 3.6 })
		local s2 = S.part({ size = Vector3.new(1.6, 2.4, 0.12), color = SIGN, life = 3.6 })
		local mark = S.part({ size = Vector3.new(0.3, 1, 0.14), color = Color3.fromRGB(20, 20, 20), life = 3.6 })
		S.anim(0.3, function(t)
			local h = 6 * (1 - S.ease.bounce(t))
			local cf = S.face(sp + UP * (1.15 + h), dir)
			if s1.Parent then
				s1.CFrame = cf * CFrame.new(0, 0, -0.35) * CFrame.Angles(-0.28, 0, 0)
				s2.CFrame = cf * CFrame.new(0, 0, 0.35) * CFrame.Angles(0.28, 0, 0)
				mark.CFrame = cf * CFrame.new(0, 0.2, -0.45) * CFrame.Angles(-0.28, 0, 0)
			end
		end)
		S.say(s1, "ATTENZIONE: BAGNATO!", SIGN, 1.2)
		-- la striscia d'acqua che si allarga con la passata (avviso)
		local puddle = S.part({ size = Vector3.new(W, 0.08, 0.1), color = c, mat = "Glass", transp = 0.35, life = 3.8 })
		S.anim(0.5, function(t)
			if puddle.Parent then
				local len = math.max(0.1, L * t)
				puddle.Size = Vector3.new(W, 0.08, len)
				puddle.CFrame = CFrame.lookAt(a + dir * (len / 2) + UP * 0.06, b + UP * 0.06)
			end
		end)
		for i = 1, 3 do
			S.warn(a + dir * (L * (i - 0.5) / 3), W * 0.6, 0.6, c)
		end
		S.show("sparkle", a + dir * (L / 2) + UP, { c = Color3.new(1, 1, 1), n = 10, r = L / 2 })
		-- dopo l'avviso: chi tocca la striscia scivola (una volta a testa)
		local seen = {}
		local slipT = 0
		G.after(0.6, function()
			S.loop(function(dt)
				slipT = slipT + dt
				if slipT > 3 or not u.alive then
					return false
				end
				local got = S.sweep(u, a + UP * 1.5, b + UP * 1.5, W / 2, 7 * k, { knock = 15, up = 22, slow = 2, fx = item.fx, bag = w }, seen)
				for i = 1, #got do
					local t = got[i]
					S.show("label", t, { tx = "SCIVOLONE!", c = c, size = 1 })
					S.show("props", G.pos(t), { mode = "ball", c = c, n = 8, r = 3, size = 0.4 })
					S.status(t, "confuse", 0.8, 1, u)
				end
				return true
			end, 3.2)
		end, "mocio striscia")
		G.after(3.4, function()
			S.fade(puddle, 0.4)
			S.fade(s1, 0.3)
			S.fade(s2, 0.3)
			S.fade(mark, 0.3)
		end, "mocio fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			wet(ps, item, w)
		end,
	}
end
