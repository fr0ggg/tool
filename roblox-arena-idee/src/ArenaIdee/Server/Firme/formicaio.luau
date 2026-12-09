-- FORMICAIO (stella F, costruzione): la collinetta piena di formiche si costruisce come sempre. In piu'
-- dalla tana esce una fila di formiche che marcia fino al nemico, ognuna con una briciola sulla schiena.
-- Arrivate, gli si mettono tutte attorno (cerchio d'avviso) e poi "OH ISSA!": lo sollevano, lo trascinano
-- verso il formicaio mordicchiandolo per strada e alla fine lo lasciano cadere a terra: "MORSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ANT = Color3.fromRGB(30, 20, 15)
	local CRUMB = Color3.fromRGB(235, 200, 130)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 100, 60))
			local hill = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 6))
			local ants = {}
			for i = 1, N do
				ants[i] = {
					body = S.part({ size = Vector3.new(0.5, 0.35, 0.8), color = ANT, pos = hill, life = 4.5 }),
					crumb = S.part({ size = Vector3.new(0.4, 0.4, 0.4), color = CRUMB, mat = "Sand", pos = hill, life = 4.5 }),
				}
			end
			S.say(hill + UP * 4, "IN FILA!", c, 0.8)
			local e
			local phase = "walk"
			local t0 = G.now()
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) then
					return false
				end
				if t < 0.2 then
					return true
				end
				e = (e and e.alive) and e or G.nearestEnemy(u.team, hill, 50)
				if not e then
					return true
				end
				local ep = G.pos(e)
				local eg = S.ground(ep)
				for i = 1, N do
					local a = ants[i]
					if a.body.Parent then
						local p, face
						if phase == "walk" then
							local f = math.clamp((t - 0.2 - (i - 1) * 0.05) / 0.9, 0, 1)
							p = S.ground(hill:Lerp(eg, f)) + UP * (0.2 + math.abs(math.sin(t * 20 + i)) * 0.2)
							face = G.flatDir(hill, eg)
						else
							local ang = i / N * math.pi * 2 + t * (phase == "lift" and 3 or 1)
							local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.6
							p = (phase == "lift" and (ep - UP * 2.4) or eg + UP * 0.2) + off
							face = Vector3.new(-off.Z, 0, off.X)
						end
						if face.Magnitude < 0.01 then
							face = Vector3.new(0, 0, -1)
						end
						a.body.CFrame = S.face(p, face)
						a.crumb.CFrame = CFrame.new(p + UP * 0.4)
					end
				end
				return phase ~= "done"
			end, 4.5)
			local function alive()
				return S.alive(rec) and u.alive and e and e.alive
			end
			local at
			S.seq({
				{ 1.5, function()
					if not alive() then
						return
					end
					phase = "ring"
					at = S.ground(G.pos(e))
					S.warn(at, 3.5, 0.7, c)
					S.say(at + UP * 5, "BRULICHIO...", c, 0.7)
				end },
				{ 2.2, function()
					if not (alive() and at) then
						return
					end
					if (S.ground(G.pos(e)) - at).Magnitude > 4.5 then
						phase = "done"
						return
					end
					phase = "lift"
					S.show("label", at + UP * 5, { tx = "OH ISSA!", c = c })
					S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					local d = G.flatDir(G.pos(e), hill)
					G.knock(e, d * 35 + UP * 32)
				end },
				{ 2.55, function()
					if alive() and phase == "lift" then
						S.hitOne(u, e, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						S.show("glyphs", e, { tx = "*", c = CRUMB, n = 4, mode = "burst" })
						S.warn(S.ground(G.pos(e)), 3.5, 0.5, c)
					end
				end },
				{ 3.05, function()
					if alive() and phase == "lift" then
						S.show("label", G.pos(e) + UP * 3, { tx = "MORSO!", c = c, size = 1.2 })
						S.hitOne(u, e, 7 * k, { knock = 20, slow = 1.5, fx = item.fx, bag = rec })
						S.fx("thud", { pos = S.ground(G.pos(e)), r = 3 })
					end
					phase = "done"
				end },
				{ 3.3, function()
					for i = 1, N do
						S.fade(ants[i].body, 0.5)
						S.fade(ants[i].crumb, 0.5)
					end
				end },
			})
		end,
	}
end
