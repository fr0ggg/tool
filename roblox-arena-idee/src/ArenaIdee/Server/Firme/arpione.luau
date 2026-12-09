-- ARPIONE (stella E, arma): i colpi normali restano. Al primo colpo e poi ogni tre, il colpo legato: per terra
-- si accende la scia di mira ("IN CANNA..."), poi l'arpione parte con la corda dietro. Se infilza un nemico
-- lo tiri a te come un pesce ("ABBOCCATO!") e lo ribalti oltre le spalle: ricade dietro di te ("SPLASH!").
-- Se non prende nessuno si pianta in fondo e la corda tira TE fin li' ("ZIIIP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local ROPE = Color3.fromRGB(210, 180, 110)
	local SEA = Color3.fromRGB(70, 170, 230)
	local RANGE, SPEED = 42, 95

	local function rope(p, a, b)
		local d = (b - a).Magnitude
		if d > 0.05 and p.Parent then
			p.Size = Vector3.new(0.12, 0.12, d)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end

	local function harpoon(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or ROPE)
		local dir = S.dir(u, ps.aim)
		local from = G.muzzle(u)
		-- avviso: la scia di mira a terra, ferma per 0,55 s
		local g0 = S.ground(G.pos(u))
		local strip = S.part({ size = Vector3.new(1.2, 0.1, RANGE), color = SEA, neon = true, transp = 0.5, life = 0.6,
			cf = S.face(g0 + dir * (RANGE / 2) + UP * 0.08, dir) })
		S.say(u.model, "IN CANNA...", SEA, 0.6)
		local spear = S.part({ size = Vector3.new(0.3, 0.3, 2.4), color = item.colors[1] or STEEL, mat = "Metal", life = 4 })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.6, 0.8), color = STEEL, mat = "Metal", life = 4 })
		local line = S.part({ size = Vector3.new(0.12, 0.12, 0.2), color = c, mat = "Fabric", life = 4 })
		local pos, seen, caught, gone = from, {}, nil, 0
		local function put(p, d)
			spear.CFrame = CFrame.lookAt(p, p + d)
			tip.CFrame = CFrame.lookAt(p, p + d) * CFrame.new(0, 0, -1.5) * CFrame.Angles(math.rad(-90), 0, 0)
			if u.alive then
				rope(line, G.muzzle(u), p)
			end
		end
		put(from, dir)
		local function finish()
			S.remove(spear, 0.1)
			S.remove(tip, 0.1)
			S.remove(line, 0.1)
		end
		G.after(0.55, function()
			if not (u.alive and spear.Parent) then
				finish()
				return
			end
			S.remove(strip)
			S.show("label", G.pos(u) + UP * 4, { tx = "TUNK!", c = STEEL, size = 0.8 })
			S.loop(function(dt)
				if not (u.alive and spear.Parent) then
					finish()
					return false
				end
				if caught then
					return false
				end
				local nxt = pos + dir * SPEED * dt
				gone = gone + SPEED * dt
				local list = S.sweep(u, pos, nxt, 1.6, 8 * k, { knock = 0, fx = item.fx, bag = w }, seen)
				pos = nxt
				put(pos, dir)
				if list[1] then
					caught = list[1]
					S.show("label", caught, { tx = "ABBOCCATO!", c = SEA })
					-- lo tiri a te, poi lo ribalti oltre le spalle
					G.knock(caught, -dir * 60 + UP * 22)
					local behind = S.ground(G.pos(u) - dir * 7)
					S.seq({
						{ 0.35, function()
							if caught.alive and u.alive then
								G.knock(caught, -dir * 55 + UP * 55)
								S.warn(behind, 3.5, 0.6, SEA)
								S.say(u.model, "OPLA'!", SEA, 0.6)
							end
						end },
						{ 0.95, function()
							finish()
							if caught.alive and u.alive then
								S.hitOne(u, caught, 6 * k, { knock = 20, stun = 0.5, fx = item.fx, bag = w })
								S.fx("geyser", { pos = behind, r = 3, c = SEA })
								S.show("label", behind + UP * 3, { tx = "SPLASH!", c = SEA })
							end
						end },
					})
					S.anim(0.95, function()
						if caught.alive and spear.Parent then
							put(G.pos(caught), dir)
						end
					end)
					return false
				end
				if gone >= RANGE then
					-- piantato in fondo: la corda tira te
					S.fx("thud", { pos = pos, r = 1.5 })
					S.say(pos, "ZIIIP!", c, 0.8)
					G.knock(u, dir * 85 + UP * 20)
					G.after(0.6, finish, "firma")
					return false
				end
				return true
			end, 2)
		end, "firma")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if (w.n or 1) % 3 ~= 1 then
				return false
			end
			return harpoon(ps, item, w)
		end,
	}
end
