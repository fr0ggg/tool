-- JOYSTICK (stella F, arma di spinta): le spinte normali restano. Al primo colpo e poi ogni 3 muovi la
-- levetta e dal cielo scende una PINZA da sala giochi appesa al suo cavo: scorre a zig-zag sopra il
-- nemico cercando la presa ("DLIN DLON"), poi si ferma e a terra si accende il cerchio (l'avviso).
-- Giu'! Le tre dita si chiudono: chi e' preso viene strizzato e tirato su in alto ("PRESO!"), poi la
-- pinza si apre e lo lascia cadere. Se manca la presa: "MANCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(200, 205, 215)
	local PINK = Color3.fromRGB(255, 110, 190)

	local function claw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local e = S.enemy(u, 40)
		local at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		S.say(u.model, "DLIN DLON!", c, 0.7)
		-- la pinza: mozzo, cavo e tre dita
		local hub = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, mat = "Metal", life = 3.4 })
		local cable = S.part({ size = Vector3.new(0.15, 1, 0.15), color = METAL, mat = "Metal", life = 3.4 })
		local fingers = {}
		for i = 1, 3 do
			fingers[i] = S.part({ size = Vector3.new(0.3, 2.6, 0.5), color = METAL, mat = "Metal", life = 3.4 })
		end
		local pos = at + UP * 16
		local spread = 0.7 -- 0.7 = dita aperte, 0.05 = chiuse
		local top = at.Y + 26
		S.loop(function(dt, tt)
			if tt > 3.3 or not hub.Parent then
				return false
			end
			hub.CFrame = CFrame.new(pos)
			local len = math.max(0.5, top - pos.Y)
			cable.Size = Vector3.new(0.15, len, 0.15)
			cable.CFrame = CFrame.new(pos + UP * (len / 2))
			for i = 1, 3 do
				local ang = i * math.pi * 2 / 3
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				fingers[i].CFrame = CFrame.lookAt(pos + out * 0.6, pos + out * 2) * CFrame.Angles(spread - 0.25, 0, 0) * CFrame.new(0, -1.3, 0)
			end
			return true
		end, 3.4)
		local lock
		-- cerca la presa a zig-zag sopra il nemico
		S.anim(0.6, function(a)
			local tgt = (e and e.alive) and S.ground(G.pos(e)) or at
			local side = Vector3.new(math.sin(a * 14) * 3 * (1 - a), 0, math.cos(a * 9) * 2 * (1 - a))
			pos = tgt + side + UP * 16
		end, function()
			lock = (e and e.alive) and S.ground(G.pos(e)) or at
			pos = lock + UP * 16
			S.warn(lock, 3.2, 0.7, c)
		end)
		G.after(0.7, function()
			if not (lock and hub.Parent) then
				return
			end
			-- giu'!
			S.anim(0.55, function(a)
				pos = lock + UP * (16 - 13 * a * a)
			end, function()
				if not (u.alive and hub.Parent) then
					return
				end
				S.anim(0.12, function(a)
					spread = 0.7 - 0.65 * a
				end)
				local _, list = S.hit(u, lock, 3.2, 10 * k, { knock = 0, up = 70, stun = 0.8, fx = item.fx, bag = w })
				if #list > 0 then
					S.show("label", lock + UP * 6, { tx = "PRESO!", c = c })
					S.show("sparkle", lock + UP * 3, { c = c, n = 8 })
				else
					S.show("label", lock + UP * 6, { tx = "MANCATO!", c = METAL })
				end
				-- su, poi si apre e lo lascia cadere
				S.anim(0.6, function(a)
					pos = lock + UP * (3 + 10 * S.ease.out(a))
				end, function()
					S.anim(0.15, function(a)
						spread = 0.05 + 0.65 * a
					end)
					if #list > 0 then
						S.say(hub, "OPS!", c, 0.6)
					end
					G.after(0.5, function()
						S.anim(0.4, function(a)
							pos = lock + UP * (13 + 20 * a)
						end, function()
							S.remove(hub)
							S.remove(cable)
							for i = 1, 3 do
								S.remove(fingers[i])
							end
						end)
					end, "joystick")
				end)
			end)
		end, "joystick")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return claw(ps, item, w)
		end,
	}
end
