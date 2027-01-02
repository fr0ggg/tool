-- MICROSCOPIO (stella F, raggio): il raggio che rimpicciolisce resta. Al primo colpo e poi un colpo si'
-- e uno no, sul nemico cala dall'alto un VETRINO di vetro gigante (cerchio d'avviso): "PRESO!", lo schiaccia
-- e lo rimpicciolisce ("CAMPIONE N.1"). Sopra compare la lente con la rotella della messa a fuoco che gira
-- ("FUOCO... FUOCO..."), la luce si stringe sempre di piu' e alla fine "ZOOM!": un lampo dall'obiettivo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local LIGHT = Color3.fromRGB(255, 255, 200)
	local BLACK = Color3.fromRGB(35, 35, 40)

	local function sample(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 50), 14) or S.enemy(u, 40)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIGHT)
		local cb = item.colors[2] or BLACK
		local P = S.ground(G.pos(foe))
		item.ready = math.max(item.ready or 0, G.now() + 2.6)
		S.say(u.model, "VEDIAMO UN PO'...", item.colors[1] or Color3.new(1, 1, 1), 0.7)
		S.warn(P, 3.5, 0.6, GLASS)
		-- il vetrino cala dall'alto (0,6 s) e si posa sul nemico
		local slide = S.part({ size = Vector3.new(7, 0.25, 4.5), color = GLASS, mat = "Glass", transp = 0.45, life = 2.8 })
		local label = S.part({ size = Vector3.new(1.6, 0.27, 4.5), color = Color3.fromRGB(250, 250, 245), life = 2.8 })
		local face = S.face(P, G.flatDir(G.pos(u), P))
		local function put(h)
			slide.CFrame = face * CFrame.new(0, h, 0)
			label.CFrame = face * CFrame.new(-2.7, h + 0.01, 0)
		end
		S.anim(0.6, function(a)
			if slide.Parent then
				put(14 - 13.4 * S.ease.inOut(a))
			end
		end)
		-- lente, rotella e cono di luce
		local lens = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.4, 2.4), cf = CFrame.new(P + UP * 9) * CFrame.Angles(0, 0, math.pi / 2), color = cb, mat = "Metal", transp = 1, life = 2.8 })
		local knob = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = item.colors[1] or Color3.fromRGB(240, 240, 240), transp = 1, life = 2.8 })
		local beam = S.part({ shape = "Cylinder", size = Vector3.new(8, 5, 5), color = c, neon = true, transp = 1, life = 2.8 })
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.shake(P, 1)
				S.fx("thud", { pos = P, r = 3 })
				S.show("label", P + UP * 4, { tx = "PRESO!", c = GLASS, size = 1 })
				local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 2, stun = 0.5, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "shrink", 3, 1, u)
					S.say(list[i].u.model, "CAMPIONE N.1", GLASS, 1)
				end
			end },
			{ 0.8, function()
				-- messa a fuoco: la rotella gira e la luce si stringe (avviso: cerchio che si restringe)
				lens.Transparency = 0
				knob.Transparency = 0
				S.say(lens, "FUOCO... FUOCO...", c, 0.9)
				S.warn(P, 2.5, 0.8, c)
				S.anim(0.8, function(a)
					if beam.Parent then
						local r = 5 - 3.4 * a
						beam.Size = Vector3.new(8, r, r)
						beam.Transparency = 0.85 - 0.35 * a
						beam.CFrame = CFrame.new(P + UP * 4.6) * CFrame.Angles(0, 0, math.pi / 2)
						knob.CFrame = CFrame.new(P + UP * 9 + Vector3.new(1.5, 0, 0)) * CFrame.Angles(a * 12, 0, 0)
					end
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				beam.Size = Vector3.new(8, 1.2, 1.2)
				beam.Transparency = 0
				S.flash(P + UP, c, 4)
				S.show("label", P + UP * 6, { tx = "ZOOM!", c = c, size = 1.2 })
				S.hit(u, P, 2.5, 7 * k, { knock = 25, up = 6, fx = item.fx, bag = w })
			end },
			{ 1.9, function()
				S.fade(beam, 0.3)
				S.fade(lens, 0.4)
				S.fade(knob, 0.4)
				S.anim(0.4, function(a)
					if slide.Parent then
						put(0.6 + 12 * a * a)
					end
				end, function()
					S.remove(slide)
					S.remove(label)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return sample(ps, item, w)
		end,
	}
end
