-- MONETA (stella C, arma da lancio): i lanci normali restano. Ogni quarto lancio fai "TESTA O CROCE?":
-- la moneta schizza in alto dal pollice girando su se stessa e vola sopra il nemico. Lassu' si ferma e
-- mostra la faccia: TESTA = dopo il cerchio d'avviso piove una cascata di monetine ("$" che piovono);
-- CROCE = l'ombra si allarga a terra e una moneta GIGANTE cade di piatto ("DONG!"), poi rotola via di taglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)

	local function flip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or GOLD
		local fxc = G.fxColor(item.fx, c)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local e = S.enemy(u, 45)
		local tp = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 40)
		tp = S.ground(tp)
		local heads = math.random() < 0.5
		item.ready = math.max(item.ready or 0, G.now() + 2.4)
		S.say(u.model, "TESTA O CROCE?", c, 0.9)
		-- 1) la moneta sale girando e si porta sopra il bersaglio
		local from = u.root.Position + UP * 1.5
		local top = tp + UP * 12
		local coin = S.part({ size = Vector3.new(0.25, 2, 2) * sz, shape = "Cylinder", color = c, mat = "Metal", life = 3 })
		S.anim(0.8, function(a)
			if coin.Parent then
				local p = from:Lerp(top, S.ease.out(a)) + UP * math.sin(a * math.pi) * 4
				coin.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, a * 26)
			end
		end, function()
			if not (coin.Parent and u.alive) then
				S.remove(coin)
				return
			end
			-- 2) si ferma e mostra la faccia
			coin.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			S.show("label", top + UP * 2, { tx = heads and "TESTA!" or "CROCE!", c = c })
			S.show("sparkle", top, { c = c, n = 8 })
			S.fade(coin, 0.6)
			if heads then
				-- TESTA: cascata di monetine
				S.warn(tp, 6, 0.7, fxc)
				S.show("glyphs", tp + UP * 6, { tx = "$", c = c, n = 14, r = 5, mode = "rain", dur = 1.2 })
				for i = 1, 4 do
					G.after(0.7 + (i - 1) * 0.25, function()
						if not u.alive then
							return
						end
						for j = 1, 2 do
							local off = Vector3.new(math.random() * 8 - 4, 0, math.random() * 8 - 4)
							local drop = S.part({ size = Vector3.new(0.15, 0.9, 0.9), shape = "Cylinder", color = c, mat = "Metal", life = 1.2 })
							local land = S.ground(tp + off)
							S.fly(drop, land + UP * 9, land + UP * 0.1, 0.25, 0, function()
								S.fade(drop, 0.5)
							end, 3)
						end
						S.fx("coins", { pos = tp })
						S.hit(u, tp, 6, 3 * k, { knock = 4, fx = item.fx, bag = w })
					end, "pioggia di monete")
				end
				S.say(tp + UP * 3, "CLING CLING!", c, 1.2)
			else
				-- CROCE: moneta gigante di piatto
				local R = 4.5 * sz
				S.warn(tp, R, 0.8, fxc)
				local big = S.part({ size = Vector3.new(0.8, R * 2, R * 2), shape = "Cylinder", color = c, mat = "Metal", life = 3.5 })
				S.anim(0.8, function(a)
					if big.Parent then
						big.CFrame = CFrame.new(tp + UP * (30 - 29.6 * a * a)) * CFrame.Angles(0, a * 3, math.pi / 2)
					end
				end, function()
					if not (big.Parent and u.alive) then
						S.remove(big)
						return
					end
					S.fx("thud", { pos = tp, r = R })
					S.shake(tp, 1.2)
					S.show("label", tp + UP * 3, { tx = "DONG!", c = c })
					S.hit(u, tp, R, 11 * k, { knock = 25, stun = 0.6, fx = item.fx, bag = w })
					-- si rialza di taglio e rotola via
					local rd = S.dir(u, ps.aim)
					local side = Vector3.new(-rd.Z, 0, rd.X)
					S.anim(1.1, function(a)
						if big.Parent then
							local p = tp + UP * (R * math.min(1, a * 3)) + side * (a * a * 14)
							big.CFrame = CFrame.lookAt(p, p + side) * CFrame.Angles(-a * 8, 0, 0)
						end
					end, function()
						S.fade(big, 0.4)
					end)
				end)
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 0) % 4 ~= 0 then
				return false
			end
			return flip(ps, item, w)
		end,
	}
end
