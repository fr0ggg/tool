-- APRISCATOLE (stella I, mischia): i tre tagli veloci restano. Al primo colpo e poi ogni quarto, un
-- APRISCATOLE GIGANTE si pianta per terra accanto al nemico e gira la chiavetta: la rotella dentata corre
-- tutta attorno a lui ("CRIC... CRIC... CRIC...") lasciando un taglio d'argento nel prato. Quando il cerchio
-- si chiude, il pezzo di terreno si solleva come il coperchio di una scatoletta: "SCLANC! APERTO!" e chi ci
-- sta sopra viene sbalzato in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local GRASS = Color3.fromRGB(90, 160, 70)
	local N = 10

	local function openGround(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 50, 50))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local tan = d:Cross(UP)
		local base = math.atan2(-d.Z, -d.X)
		local function rim(a)
			return P + Vector3.new(math.cos(base + a), 0, math.sin(base + a)) * R
		end
		S.warn(P, R, 1.9, c)
		S.say(u.model, "CRIC... CRIC...", c1, 0.9)
		-- la rotella dentata con la chiavetta a farfalla
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.4, 2.4), color = c1, mat = "Metal", life = 3 })
		local key = S.part({ size = Vector3.new(0.4, 2.6, 0.9), color = c, life = 3 })
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.3, 0.12, 0.3), color = c1, neon = true, transp = 1, life = 3 })
		end
		local function place(a, spin)
			local p = rim(a) + UP * 1.2
			local out = (p - P - UP * 1.2).Unit
			wheel.CFrame = CFrame.lookAt(p, p + out) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(spin, 0, 0)
			key.CFrame = CFrame.lookAt(p + out * 0.8 + UP * 1.3, p + out * 2 + UP * 1.3) * CFrame.Angles(0, 0, spin * 2)
		end
		place(0, 0)
		local last = 0
		S.anim(1.3, function(a)
			if not wheel.Parent then
				return
			end
			local ang = a * math.pi * 2
			place(ang, ang * 6)
			local idx = math.min(N, math.floor(a * N) + 1)
			for i = last + 1, idx do
				local A, B = rim((i - 1) / N * math.pi * 2), rim(i / N * math.pi * 2)
				segs[i].Transparency = 0.1
				segs[i].Size = Vector3.new(0.3, 0.12, (B - A).Magnitude + 0.2)
				segs[i].CFrame = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08)
				if i % 3 == 0 then
					S.show("sparkle", A + UP * 0.5, { c = c1, n = 4 })
					S.show("label", A + UP * 3, { tx = "CRIC!", c = c1, size = 0.7 })
				end
			end
			last = idx
		end)
		-- il coperchio di prato: si solleva sul cardine in fondo
		local H = P + d * R
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.6, R * 2, R * 2), color = GRASS, mat = "Grass", transp = 1, life = 3.2 })
		local function lidAt(ang)
			lid.CFrame = CFrame.new(H) * CFrame.fromAxisAngle(tan, -ang) * CFrame.new(P - H + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
		end
		lidAt(0)
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
				end
			end },
			{ 1.9, function()
				if not (u.alive and lid.Parent) then
					return
				end
				lid.Transparency = 0
				S.show("label", P + UP * 7, { tx = "SCLANC! APERTO!", c = c1, size = 1.2 })
				S.shake(P, 0.4)
				S.hit(u, P, R, 10 * k, { knock = 12, up = 45, stun = 0.4, fx = item.fx, bag = w })
				S.anim(0.35, function(a)
					if lid.Parent then
						lidAt(math.rad(115) * S.ease.back(a))
					end
				end, function()
					S.show("props", P + UP, { c = GRASS, c2 = c1, n = 8, mode = "cube" })
					for i = 1, N do
						S.fade(segs[i], 0.5)
					end
					S.fly(wheel, wheel.Position, G.pos(u) + UP * 2, 0.4, 3, function()
						S.remove(wheel)
					end)
					S.remove(key)
					S.fade(lid, 0.8)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.apriT or -10) < 3 then
				return
			end
			w.apriT = G.now()
			openGround(ps, item, w)
		end,
	}
end
