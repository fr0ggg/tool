-- RESET (stella F, forza): l'onda normale spinge via come sempre. In piu', al primo uso e poi ogni tre,
-- dove sta il nemico resta un PUNTO DI SALVATAGGIO (una bandierina di pixel con il cerchio d'avviso) e
-- sopra di te compare un orologio con le lancette che girano all'indietro e la barra "CARICAMENTO".
-- Al 100%: "RESET!", tutto fa glitch, il nemico viene risucchiato indietro alla bandierina e il punto
-- di salvataggio esplode in pixel.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(90, 220, 255)
	local SILVER = Color3.fromRGB(210, 215, 225)

	local function rewind(ps, item, w)
		local u = ps.unit
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		w.busy = true
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or CYAN)
		local save = S.ground(G.pos(e))
		-- la bandierina di pixel
		local pole = S.part({ size = Vector3.new(0.3, 5, 0.3), pos = save + UP * 2.5, color = SILVER, mat = "Metal", life = 2.4 })
		local flag = {}
		for i = 1, 4 do
			local ox, oy = (i - 1) % 2, math.floor((i - 1) / 2)
			flag[i] = S.part({ size = Vector3.new(0.8, 0.8, 0.3), pos = save + UP * (4.4 - oy * 0.8) + Vector3.new(0.55 + ox * 0.8, 0, 0), color = i % 3 == 1 and c or SILVER, neon = true, life = 2.4 })
		end
		S.warn(save, 5, 1.6, c)
		S.say(save + UP * 6, "SALVATAGGIO...", c, 1.2)
		S.show("meter", u, { tx = "CARICAMENTO", c = c, dur = 1.5 })
		-- l'orologio che va all'indietro sopra la tua testa
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = item.colors[1] or SILVER, mat = "Metal", life = 1.8 })
		local hand = S.part({ size = Vector3.new(0.2, 1.3, 0.15), color = Color3.fromRGB(30, 30, 40), life = 1.8 })
		S.anim(1.6, function(a)
			if not (u.alive and face.Parent) then
				return
			end
			local look = u.root and u.root.CFrame.LookVector or Vector3.new(0, 0, -1)
			local base = S.face(G.pos(u) + UP * 5, look)
			face.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
			hand.CFrame = base * CFrame.Angles(0, 0, a * 12) * CFrame.new(0, 0.6, -0.2)
		end)
		S.seq({
			{ 1.6, function()
				w.busy = false
				S.remove(face)
				S.remove(hand)
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + UP * 6, { tx = "RESET!", c = c, size = 1.3 })
				S.show("glitch", u, { c = c, dur = 0.6 })
				if e.alive then
					S.show("glitch", e, { c = c, dur = 0.6 })
					local d = save - G.pos(e)
					local flat = Vector3.new(d.X, 0, d.Z)
					if flat.Magnitude > 1 then
						G.knock(e, flat.Unit * math.min(90, flat.Magnitude * 5) + UP * 12)
					end
					S.show("beamto", e, { c = c, from = save + UP * 3 })
				end
			end },
			{ 1.9, function()
				for i = 1, #flag do
					if flag[i].Parent then
						local p = flag[i].Position
						S.fly(flag[i], p, p + Vector3.new(math.random(-6, 6), 3, math.random(-6, 6)), 0.5, 3, function() S.remove(flag[i]) end, 1)
					end
				end
				S.remove(pole)
				if not u.alive then
					return
				end
				S.show("props", save + UP, { c = c, mode = "cube", n = 10 })
				S.fx("pulse", { c = c, pos = save, r = 5 })
				S.hit(u, save, 5, 10 * k, { knock = 40, up = 15, stun = 0.6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		onUse = function(ps, item, w)
			if not (w and ps and ps.unit and ps.unit.alive) then
				return
			end
			if (w.n or 0) % 3 == 1 and not w.busy then
				rewind(ps, item, w)
			end
		end,
	}
end
