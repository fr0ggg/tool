-- SEDIA (stella C, arma): le sediate normali restano. Al primo colpo e poi ogni quarto, "SEDIATA!": una
-- sedia di legno ti sale sopra la testa a gambe all'aria e davanti a te si accende il cerchio. Poi la
-- spacchi sul nemico: "CRACK!", le gambe e lo schienale volano via come schegge che rotolano a terra.
-- Resta solo il sedile, che diventa un TRAMPOLINO a molla (si comprime su e giu'): se ci sali sopra
-- fai "BOING!" e voli in alto; dove ricadi si accende un cerchio e atterri di schiena: "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(160, 110, 60)
	local SPRING = Color3.fromRGB(200, 200, 210)
	local TXT = Color3.fromRGB(255, 235, 190)

	-- il sedile rimasto a terra: trampolino per chi ha la sedia (anche i nemici rimbalzano, senza danni)
	local function trampoline(ps, item, w, at, c)
		local u = ps.unit
		local k = S.mul(item)
		local seat = S.part({ size = Vector3.new(3, 0.4, 3), color = c, mat = "Wood", cf = CFrame.new(at + UP * 1.2), life = 5.5 })
		local coil = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = SPRING, mat = "Metal", cf = CFrame.new(at + UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2), life = 5.5 })
		S.say(seat, "MOLLA!", TXT, 0.8)
		local cool = {}
		local squash = 0
		S.loop(function(dt, t)
			if t > 5 or not seat.Parent then
				S.fade(seat, 0.4)
				S.fade(coil, 0.4)
				return false
			end
			squash = math.max(0, squash - dt * 3)
			local h = 1 - 0.6 * math.sin(squash * math.pi)
			coil.Size = Vector3.new(h, 1.2, 1.2)
			coil.CFrame = CFrame.new(at + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			seat.CFrame = CFrame.new(at + UP * (h + 0.2))
			if t < 0.4 then
				return true
			end
			local list = G.targets(u and u.team or 0, at, 2.6)
			for i = 1, #list do
				local o = list[i].u
				if not cool[o] or t > cool[o] then
					cool[o] = t + 1.2
					squash = 1
					G.knock(o, UP * 80)
					S.show("label", at + UP * 3, { tx = "BOING!", c = TXT })
				end
			end
			if u and u.alive and u.root and (G.pos(u) - at).Magnitude < 2.8 and (not cool[u] or t > cool[u]) then
				cool[u] = t + 2.5
				squash = 1
				local fwd = S.dir(u, ps.aim)
				G.motion(u, "impulse", UP * 85 + fwd * 18)
				S.show("label", at + UP * 3, { tx = "BOING!", c = TXT })
				-- dove ricadi: cerchio e schienata
				local land = S.ground(at + fwd * 9)
				S.seq({
					{ 0.6, function()
						S.warn(land, 5, 0.7, c)
					end },
					{ 1.3, function()
						if u.alive and w then
							S.hit(u, land, 5, 8 * k, { knock = 35, fx = item.fx, bag = w })
							S.fx("thud", { pos = land, r = 5 })
							S.show("label", land + UP * 3, { tx = "TUMP!", c = TXT })
						end
					end },
				})
			end
			return true
		end, 5.5)
	end

	local function smash(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or WOOD
		local c2 = item.colors[2] or c
		local dir = S.dir(u, ps.aim)
		-- mira: il nemico piu' vicino entro 14 (la sedia si allunga fino a 11 davanti), altrimenti 5 avanti
		local reach = 5
		local foe = S.enemy(u, 14)
		if foe then
			local d = G.pos(foe) - G.pos(u)
			d = Vector3.new(d.X, 0, d.Z)
			if d.Magnitude > 0.5 then
				dir = d.Unit
				reach = math.clamp(d.Magnitude, 4, 11)
			end
		end
		local spot = S.ground(G.pos(u) + dir * reach)
		local r = 4.5
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		S.say(u.model, "SEDIATA!", TXT, 0.8)
		S.warn(spot, r, 0.65, c)
		local chair = S.prop("chair", "chair", { c, c2 }, 3.5)
		S.remove(chair, 2)
		-- sale sopra la testa a gambe all'aria
		S.anim(0.65, function(a)
			if not (chair.Parent and u.alive and u.root) then
				return
			end
			local p = G.pos(u) + UP * (3 + 3 * S.ease.out(a))
			S.place(chair, S.face(p, dir) * CFrame.Angles(0, 0, math.pi * S.ease.out(a)) * CFrame.Angles(math.sin(a * 40) * 0.05, 0, 0))
		end, function()
			if not chair.Parent then
				return
			end
			local from = S.cf(chair).Position
			S.anim(0.12, function(a)
				if chair.Parent then
					S.place(chair, S.face(from:Lerp(spot + UP * 2, a), dir) * CFrame.Angles(math.pi / 2 * a, 0, math.pi * (1 - a)))
				end
			end, function()
				S.remove(chair)
				if not u.alive then
					return
				end
				-- CRACK: colpo e schegge
				local n, list = S.hit(u, spot, r, 14 * k, { knock = 30, stun = 0.5, fx = item.fx, bag = w })
				S.show("label", spot + UP * 4, { tx = "CRACK!", c = TXT })
				S.fx("poof", { pos = spot + UP, r = 3, c = c })
				for i = 1, 5 do
					local a = i * math.pi * 2 / 5
					local out = Vector3.new(math.cos(a), 0, math.sin(a))
					local sz = (i <= 4) and Vector3.new(0.35, 2.2, 0.35) or Vector3.new(2.6, 2, 0.3)
					local plank = S.part({ size = sz, color = (i % 2 == 0) and c2 or c, mat = "Wood", life = 2.2 })
					S.fly(plank, spot + UP * 1.5, S.ground(spot + out * (4 + i * 0.5)) + UP * 0.3, 0.55, 3, function()
						S.fade(plank, 0.8)
					end, 2)
				end
				for i = 1, math.min(n, 4) do
					S.show("props", list[i].u, { c = c, n = 5, mode = "wedge" })
				end
				trampoline(ps, item, w, spot, c)
			end)
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return smash(ps, item, w)
		end,
	}
end
