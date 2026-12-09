-- SCIACQUONE (stella E, colpo dal cielo): sopra il nemico scende dal nulla una catenella con il pomello.
-- Il cerchio azzurro a terra avvisa, la catenella da' uno strattone "CLICK!" e giu' piomba una colonna
-- d'acqua che gorgoglia "GLU GLU GLU": chi c'e' dentro gira in tondo nel mulinello e poi viene sputato
-- in alto e lontano con uno "SPLOOSH!". La catenella risale e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 255)
	local CHAIN = Color3.fromRGB(190, 195, 205)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 50)
				local at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
				-- la catenella: maglie e pomello, scendono dal cielo
				local links = {}
				for i = 1, 7 do
					local last = i == 7
					links[i] = S.part({ shape = last and "Ball" or nil, size = last and Vector3.new(1.1, 1.1, 1.1) or Vector3.new(0.25, 0.9, 0.5), color = last and Color3.new(1, 1, 1) or CHAIN, mat = "Metal", life = 3.4 })
				end
				local y = 30
				local function draw()
					for i = 1, 7 do
						links[i].CFrame = CFrame.new(at + UP * (y + 7 - i * 0.85)) * CFrame.Angles(0, i * math.pi / 2, 0)
					end
				end
				draw()
				S.warn(at, R, 0.9, c)
				S.anim(0.4, function(a)
					y = 30 - 22 * S.ease.out(a)
					draw()
				end)
				local victims = {}
				S.seq({
					{ 0.6, function()
						S.say(links[7], "CLICK!", Color3.new(1, 1, 1), 0.5)
						S.anim(0.2, function(a)
							y = 8 - math.sin(a * math.pi) * 1.5
							draw()
						end)
					end },
					-- la colonna d'acqua e il mulinello
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local col = S.part({ shape = "Cylinder", size = Vector3.new(14, R * 1.6, R * 1.6), cf = CFrame.new(at + UP * 7) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.45, life = 1.3 })
						S.fade(col, 1.2)
						S.fx("vortex", { pos = at, r = R, time = 1, c = c })
						S.say(at + UP * 6, "GLU GLU GLU", c, 1)
						local _, list = S.hit(u, at, R, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							victims[#victims + 1] = list[i].u
						end
						S.loop(function(dt, tt)
							if tt > 0.9 or not S.alive(rec) then
								return false
							end
							for i = 1, #victims do
								local v = victims[i]
								if v.alive then
									local off = G.pos(v) - at
									local side = Vector3.new(-off.Z, 0, off.X)
									if side.Magnitude > 0.1 then
										G.pull(v, side.Unit * 14 * dt - Vector3.new(off.X, 0, off.Z) * 0.6 * dt)
									end
								end
							end
							return true
						end, 1)
					end },
					-- SPLOOSH: sputato in alto e lontano
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 6, { tx = "SPLOOSH!", c = c })
						S.show("props", at + UP, { c = c, n = 10, mode = "ball" })
						S.show("ring", at, { c = c, r = R + 2, n = 2 })
						S.hit(u, at, R + 1, 9 * k, { knock = 85, up = 40, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							y = 8 + 25 * a * a
							draw()
						end)
					end },
				})
			end, "sciacquone")
		end,
	}
end
