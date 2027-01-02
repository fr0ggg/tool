-- CAVERNICOLO (stella D, arma): le clavate normali restano. Ogni quinta clavata: "UGA UGA!", sfreghi
-- due sassi davanti a te (scintille), e per la prima volta si accende un FUOCO su un bastoncino.
-- "AAAH! SCOTTA!": ti spaventi e lo lanci sul nemico (cerchio arancione). Poi, felicissimo della
-- scoperta, gli corri incontro con la clava alzata ("UGA!", altro cerchio) e lo schiacci a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(120, 115, 110)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local STICK = Color3.fromRGB(110, 75, 40)

	local function discover(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local aimAt = (ps.aim and ps.aim.pos) or S.front(u, 15)
		local t = G.nearestEnemy(u.team, aimAt, 16) or S.enemy(u, 30)
		if not t then
			return
		end
		S.say(u.model, "UGA UGA!", Color3.fromRGB(255, 220, 160), 0.9)
		-- due sassi che sbattono davanti al petto
		local s1 = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = STONE, mat = "Slate", life = 1 })
		local s2 = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = STONE, mat = "Slate", life = 1 })
		S.anim(0.8, function(a)
			if not u.alive then
				return
			end
			local f = S.dir(u, ps.aim)
			local side = Vector3.new(-f.Z, 0, f.X)
			local mid = G.pos(u) + UP * 1.5 + f * 2
			local gap = 0.5 + math.abs(math.sin(a * math.pi * 5)) * 0.9
			s1.CFrame = CFrame.new(mid - side * gap)
			s2.CFrame = CFrame.new(mid + side * gap)
		end)
		S.show("sparkle", G.pos(u) + UP * 1.5 + S.dir(u, ps.aim) * 2, { c = Color3.fromRGB(255, 240, 150), n = 10 })
		local tp
		local torch, flame
		S.seq({
			-- il fuoco si accende... e spaventa
			{ 0.8, function()
				if not u.alive then
					return
				end
				local p = G.pos(u) + UP * 2.5 + S.dir(u, ps.aim) * 1.5
				torch = S.part({ size = Vector3.new(0.25, 1.4, 0.25), cf = CFrame.new(p), color = STICK, life = 2 })
				flame = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), cf = CFrame.new(p + UP * 0.9), color = c, neon = true, transp = 0.2, life = 2 })
				S.show("label", p + UP * 3, { tx = "FUOCO?!", c = c })
				S.say(u.model, "AAAH! SCOTTA!", c, 0.8)
				if t.alive then
					tp = S.ground(G.pos(t))
					S.warn(tp, 4, 0.8, c)
				end
			end },
			-- lo lancia
			{ 1.1, function()
				if not (tp and torch and torch.Parent) then
					return
				end
				S.fly(torch, torch.Position, tp + UP * 0.5, 0.5, 6, nil, 2)
				S.fly(flame, flame.Position, tp + UP * 1.2, 0.5, 6)
			end },
			{ 1.6, function()
				if not (tp and u.alive) then
					return
				end
				S.remove(torch)
				S.remove(flame)
				S.fx("boom", { pos = tp + UP, r = 4, c = c })
				S.hit(u, tp, 4, 6 * k, { knock = 10, burn = 2, fx = item.fx, bag = w })
			end },
			-- felice, corre con la clava alzata
			{ 1.9, function()
				if not (u.alive and t.alive) then
					return
				end
				tp = S.ground(G.pos(t))
				S.say(u.model, "UGA!", Color3.fromRGB(255, 220, 160), 0.8)
				S.warn(tp, 5, 0.6, c)
				local d = tp - G.pos(u)
				local flat = Vector3.new(d.X, 0, d.Z)
				if flat.Magnitude > 4 then
					G.motion(u, "dash", flat.Unit * math.min(70, (flat.Magnitude - 3) / 0.4), 0.4)
				end
				S.show("smoke", u, { c = Color3.fromRGB(190, 160, 120), n = 5 })
			end },
			{ 2.5, function()
				if not (tp and u.alive) then
					return
				end
				S.fx("swing", { model = u.model, c = c, arc = 140, reach = 5, n = 1 })
				S.fx("quake", { pos = tp, r = 6 })
				S.show("label", tp + UP * 4, { tx = "BUM!", c = Color3.fromRGB(255, 220, 160) })
				S.hit(u, tp, 5, 9 * k, { knock = 45, stun = 0.6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 5 == 0 then
				discover(ps, item, w)
			end
		end,
	}
end
