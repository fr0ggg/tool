-- FUNIVIA (stella F, potere): il volo sul cavo normale resta. In piu' due piloni rossi spuntano da terra,
-- uno prima e uno dopo il nemico, e tra loro si tende un cavo d'acciaio. "DIN DON!": la corsia a terra si
-- accende (l'avviso) e una cabina rossa scende lungo il cavo a tutta velocita', travolgendo chi c'e' sotto.
-- In fondo sbatte contro il pilone, dondola, apre le porte: "CAPOLINEA!" e ne volano fuori due valigie
-- che cadono sul nemico (col loro cerchio).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 40, 40)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local GLASS = Color3.fromRGB(170, 220, 255)
	local H = 10

	local function line(p, a, b, w)
		p.Size = Vector3.new(w, w, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function ride(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local red = item.colors[1] or RED
		local fxc = G.fxColor(item.fx, red)
		local e = S.enemy(u, 60)
		local ep = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local dir = G.flatDir(G.pos(u), ep)
		local A, B = ep - dir * 14, ep + dir * 12
		-- piloni e cavo
		local pyl = {}
		for i, p in ipairs({ A, B }) do
			pyl[i] = S.part({ size = Vector3.new(1, 1, 1), color = red, mat = "Metal", life = 3.4 })
			local base = p
			S.anim(0.3, function(a)
				if pyl[i].Parent then
					pyl[i].Size = Vector3.new(1, (H + 1) * a + 0.1, 1)
					pyl[i].CFrame = CFrame.new(base + UP * ((H + 1) * a / 2))
				end
			end)
		end
		S.say(A + UP * (H + 3), "DIN DON!", Color3.new(1, 1, 1), 0.8)
		local cable = S.part({ color = STEEL, mat = "Metal", life = 3.4 })
		line(cable, A + UP * H, B + UP * H, 0.2)
		-- la cabina: corpo, fascia di vetro, braccio che la appende
		local body = S.part({ size = Vector3.new(3.4, 3.4, 4.4), color = red, life = 3.4 })
		local win = S.part({ size = Vector3.new(3.5, 1.2, 4.5), color = item.colors[3] or GLASS, mat = "Glass", transp = 0.3, life = 3.4 })
		local arm = S.part({ size = Vector3.new(0.3, 4.2, 0.3), color = STEEL, mat = "Metal", life = 3.4 })
		local function put(at, swing)
			local top = at + UP * H
			local cf = CFrame.lookAt(top, top + dir) * CFrame.Angles(swing, 0, 0)
			arm.CFrame = cf * CFrame.new(0, -2.1, 0)
			body.CFrame = cf * CFrame.new(0, -6, 0)
			win.CFrame = cf * CFrame.new(0, -5.5, 0)
		end
		put(A + dir * 1.5, 0)
		-- corsia d'avviso a terra (mira bloccata qui)
		local lane = S.part({ color = fxc, neon = true, transp = 0.6, life = 1.1 })
		line(lane, A + UP * 0.1, B + UP * 0.1, 0.1)
		lane.Size = Vector3.new(4, 0.1, lane.Size.Z)
		S.warn(ep, 3.5, 0.8, fxc)
		local seen = {}
		local prev = A + dir * 1.5 + UP * 4
		S.seq({
			{ 0.8, function()
				S.anim(0.55, function(a)
					local at = (A + dir * 1.5):Lerp(B - dir * 1.5, a * a)
					put(at, -0.3 * a)
					local cur = at + UP * 4
					if u.alive then
						S.sweep(u, prev, cur, 2.6, 10 * k, { knock = 45, up = 12, fx = item.fx, bag = bag }, seen)
					end
					prev = cur
				end)
			end },
			{ 1.35, function()
				S.shake(B, 0.6)
				S.say(body, "CAPOLINEA!", Color3.new(1, 1, 1), 0.9)
				S.anim(0.8, function(a)
					put(B - dir * 1.5, math.sin(a * math.pi * 4) * 0.5 * (1 - a))
				end)
				if not (u.alive and e and e.alive) then
					return
				end
				-- due valigie: nuovo cerchio sul nemico
				local spot = S.ground(G.pos(e))
				S.warn(spot, 3, 0.65, fxc)
				for i = 1, 2 do
					local bagp = S.part({ size = Vector3.new(1.6, 1.2, 0.6), color = (i == 1) and Color3.fromRGB(120, 80, 50) or Color3.fromRGB(60, 110, 170), mat = "Fabric", life = 2 })
					S.fly(bagp, body.Position, spot + Vector3.new(i * 1.2 - 1.8, 0.6, 0), 0.6, 5, function()
						S.fx("thud", { pos = spot, r = 2 })
						if i == 2 and u.alive then
							S.show("label", spot + UP * 4, { tx = "BAGAGLIO CONSEGNATO!", c = red, size = 0.8 })
							S.hit(u, spot, 3, 4 * k, { knock = 15, fx = item.fx, bag = bag })
						end
						S.fade(bagp, 0.5)
					end, 1.5)
				end
			end },
			{ 2.8, function()
				for _, p in ipairs({ cable, body, win, arm, pyl[1], pyl[2] }) do
					if p and p.Parent then
						S.fade(p, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- dopo il volo sul cavo: la funivia vera
			G.after(0.5, function()
				ride(ps, item)
			end, "funivia")
		end,
	}
end
