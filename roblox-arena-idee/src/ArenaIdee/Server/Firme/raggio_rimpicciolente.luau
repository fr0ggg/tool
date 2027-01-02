-- RAGGIO RIMPICCIOLENTE (stella G, raggio): il raggio normale rimpicciolisce come sempre. Al primo colpo
-- e poi ogni tre, accanto al nemico diventato piccino cala dal cielo una MANO GIGANTE: si appoggia a terra,
-- piega il dito indice contro il pollice (il cerchio e' l'avviso, "PRONTO?")... e "TIC!": una schicchera
-- che lo fa volare via lontano come una pallina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 200, 170)
	local NAIL = Color3.fromRGB(255, 225, 225)

	local function flick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 45), 12) or S.enemy(u, 40)
		if not foe then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 220, 190))
		local P = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), P)
		S.status(foe, "shrink", 2.5, 1, u)
		S.warn(P, 3.5, 0.9, c)
		-- la mano: palmo, indice (con unghia) e pollice; base dietro al nemico
		local palm = S.part({ size = Vector3.new(3.2, 1.2, 3.6), color = SKIN, life = 2.2 })
		local finger = S.part({ size = Vector3.new(1, 1, 3.4), color = SKIN, life = 2.2 })
		local nail = S.part({ size = Vector3.new(0.8, 0.3, 0.8), color = NAIL, life = 2.2 })
		local thumb = S.part({ size = Vector3.new(1.1, 1.1, 2.2), color = SKIN, life = 2.2 })
		local base = P - dir * 4.6
		-- h = altezza del palmo, curl = quanto e' piegato l'indice (0 dritto, 1 caricato)
		local function pose(h, curl)
			local cf = S.face(base + UP * h, dir)
			if palm.Parent then
				palm.CFrame = cf
				local knuckle = cf * CFrame.new(0, 0.2, -1.8)
				local fcf = knuckle * CFrame.Angles(math.rad(70) * curl, 0, 0) * CFrame.new(0, 0, -1.7)
				finger.CFrame = fcf
				nail.CFrame = fcf * CFrame.new(0, 0.55, -1.2)
				thumb.CFrame = cf * CFrame.new(-1.9, 0.1, -1) * CFrame.Angles(0, math.rad(35) * curl, 0)
			end
		end
		pose(16, 0)
		S.anim(0.5, function(a)
			pose(16 - 15.2 * S.ease.out(a), 0)
		end, function()
			S.say(palm, "PRONTO?", c, 0.6)
			S.anim(0.4, function(a)
				pose(0.8, a)
			end)
		end)
		S.seq({
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					pose(0.8, 1 - 1.4 * a)
				end)
				S.show("label", P + UP * 4, { tx = "TIC!", c = c, size = 1.2 })
				S.fx("pop", { c = c, pos = P + UP, r = 3 })
				local _, list = S.hit(u, P, 3.5, 12 * k, { knock = 75, up = 16, fx = item.fx, bag = w })
				for i = 1, #list do
					S.say(list[i].u.model, "AIUTOOO!", c, 0.9)
					S.show("glyphs", list[i].u, { tx = "*", c = NAIL, n = 4, mode = "burst", dur = 0.6 })
				end
			end },
			{ 1.4, function()
				-- la mano risale e sparisce
				S.anim(0.5, function(a)
					pose(0.8 + 14 * a * a, 0)
				end)
				S.fade(palm, 0.5)
				S.fade(finger, 0.5)
				S.fade(nail, 0.5)
				S.fade(thumb, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			flick(ps, item, w)
		end,
	}
end
