-- CANDELINE DI COMPLEANNO (stella G, sparo): le fiammelle a ventaglio restano. Al primo soffio e poi
-- ogni cinque, una CANDELINA MAGICA gigante si pianta per terra sotto il nemico (cerchio d'avviso). Tu
-- la spegni, "FFFU!"... e lei si riaccende da sola con una vampata: "SI RIACCENDE!". Lo fa due volte,
-- e la terza vampata e' enorme: "ANCORA?!". Poi la candelina si scioglie in una pozza di cera.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 200)
	local FLAME = Color3.fromRGB(255, 170, 40)
	local WICK = Color3.fromRGB(40, 30, 30)

	local function trick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local cw = item.colors[1] or PINK
		local cs = item.colors[2] or Color3.fromRGB(150, 210, 255)
		local cf = G.fxColor(item.fx, FLAME)
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.front(u, 15, ps.aim)
		local H = 6 * math.clamp(item.size or 1, 0.8, 1.4)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.3, 1.3), color = cw, life = 3.8 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = cs, life = 3.8 })
		local wick = S.part({ size = Vector3.new(0.2, 0.6, 0.2), color = WICK, life = 3.8 })
		local flame = S.part({ shape = "Ball", size = Vector3.new(1, 1.6, 1), color = cf, neon = true, life = 3.8 })
		local drop, melt, fl = 14, 1, 1
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local h = H * melt
			local base = P + UP * drop
			local rot = CFrame.Angles(0, 0, math.pi / 2)
			body.Size = Vector3.new(h, 1.3 + (1 - melt) * 2, 1.3 + (1 - melt) * 2)
			body.CFrame = CFrame.new(base + UP * (h / 2)) * rot
			band.CFrame = CFrame.new(base + UP * (h * 0.6)) * rot
			wick.CFrame = CFrame.new(base + UP * (h + 0.3))
			local s = 0.05 + fl * (1 + 0.15 * math.sin(t * 25))
			flame.Size = Vector3.new(s, s * 1.6, s)
			flame.CFrame = CFrame.new(base + UP * (h + 0.6 + s * 0.6))
			return t < 3.8
		end, 3.9)
		S.anim(0.3, function(a)
			drop = 14 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = P, r = 2 })
		end)
		S.warn(P, 4, 1.0, cf)
		-- spenta / riaccesa: tre volte, l'ultima enorme
		local beats = { { 0.4, 1.0, 3, 4, 10 }, { 1.4, 1.95, 3, 4, 10 }, { 2.3, 2.85, 6, 5.5, 30 } }
		for i = 1, 3 do
			local b = beats[i]
			G.after(b[1], function()
				if not (u.alive and body.Parent) then
					return
				end
				S.say(u.model, "FFFU!", cw, 0.5)
				fl = 0
				S.show("smoke", P + UP * (H + 1), { c = Color3.fromRGB(200, 200, 200), n = 3 })
				if i > 1 then
					S.warn(P, b[4], b[2] - b[1], cf)
				end
			end, "candelina spenta")
			G.after(b[2], function()
				if not (u.alive and body.Parent) then
					return
				end
				fl = (i == 3) and 2.6 or 1.4
				local tx = (i == 3) and "ANCORA?!" or "SI RIACCENDE!"
				S.show("label", P + UP * (H + 4), { tx = tx, c = cf, size = (i == 3) and 1.4 or 1 })
				S.fx("blast", { c = cf, pos = P + UP, r = b[4] })
				S.hit(u, P, b[4], b[3] * k, { knock = 10, up = b[5], fx = item.fx, bag = w })
				if i == 3 then
					S.show("firework", P + UP * H, { c = cf, c2 = cw, n = 3 })
					S.anim(0.6, function(a)
						melt = 1 - 0.85 * a
						fl = 2.6 * (1 - a)
					end, function()
						S.fade(body, 0.4)
						S.fade(band, 0.4)
						S.remove(wick)
						S.remove(flame)
					end)
				else
					G.after(0.2, function()
						fl = 1
					end, "candelina")
				end
			end, "candelina vampata")
		end
	end

	return {
		onUse = function(ps, item, w)
			if not w or (w.n or 0) % 5 ~= 1 then
				return
			end
			trick(ps, item, w)
		end,
	}
end
