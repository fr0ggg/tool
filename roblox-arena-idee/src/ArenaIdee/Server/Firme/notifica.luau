-- NOTIFICA (stella G, colpo dall'alto): "DIN!" sopra il nemico scende dall'alto un enorme BANNER di
-- notifica, proprio come quelli del telefono, con l'icona che lampeggia (a terra il cerchio d'avviso).
-- Poi qualcuno lo scorre via di lato: "SCORRI VIA!" e il banner spazza il nemico come uno schiaffo.
-- Subito ne arriva un secondo dall'altra parte, piu' forte: "ANCORA TU?!". Alla fine: "SEGNATO COME LETTO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 28, 35)
	local ICON = Color3.fromRGB(60, 170, 255)

	local function banner(rec, u, n, from)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or ICON)
		local e = G.nearestEnemy(u.team, from or G.pos(u), 45)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local face = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-face.Z, 0, face.X) * ((n == 1) and 1 or -1)
		local W = 7 * math.clamp(item.size or 1, 0.8, 1.5)
		local panel = S.part({ size = Vector3.new(W, 2.2, 0.4), color = item.colors[1] or DARK, life = 2 })
		local icon = S.part({ size = Vector3.new(1.4, 1.4, 0.5), color = c, neon = true, life = 2 })
		local strip = S.part({ size = Vector3.new(W * 0.55, 0.3, 0.5), color = Color3.new(1, 1, 1), neon = true, life = 2 })
		local function put(pos)
			local cf = CFrame.lookAt(pos, pos - face)
			if panel.Parent then
				panel.CFrame = cf
				icon.CFrame = cf * CFrame.new(W / 2 - 1.1, 0, -0.1)
				strip.CFrame = cf * CFrame.new(-0.6, 0.3, -0.1)
			end
		end
		S.warn(P, 4, 0.8, c)
		S.say(P + UP * 9, (n == 1) and "DIN!" or "DIN DIN!", c, 0.7)
		local hang = P + UP * 3.2
		S.anim(0.5, function(a)
			put(hang + UP * 12 * (1 - S.ease.back(a)))
			if icon.Parent then
				icon.Transparency = (math.floor(a * 8) % 2 == 0) and 0 or 0.6
			end
		end)
		local seen = {}
		S.seq({ { 0.8, function()
			if not (u.alive and S.alive(rec)) then
				return
			end
			S.show("label", P + UP * 6, { tx = (n == 1) and "SCORRI VIA!" or "ANCORA TU?!", c = c })
			local a0 = hang - side * (W / 2 + 2)
			local prev = a0
			S.anim(0.25, function(a)
				local cur = a0 + side * (W + 12) * a
				put(cur)
				S.sweep(u, prev, cur, 2.5, ((n == 1) and 7 or 9) * k, { knock = 45, up = 6, stun = (n == 2) and 0.6 or nil, fx = item.fx, bag = rec }, seen)
				prev = cur
			end, function()
				S.fade(panel, 0.2)
				S.fade(icon, 0.2)
				S.fade(strip, 0.2)
				if n == 2 then
					S.show("holo", P + UP * 2, { tx = "SEGNATO COME LETTO", c = c, dur = 1 })
				end
			end)
		end } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not u then
				return
			end
			G.after(0.2, function()
				if S.alive(rec) and u.alive then
					banner(rec, u, 1)
				end
			end, "notifica 1")
			G.after(1.5, function()
				if S.alive(rec) and u.alive then
					banner(rec, u, 2)
				end
			end, "notifica 2")
		end,
	}
end
