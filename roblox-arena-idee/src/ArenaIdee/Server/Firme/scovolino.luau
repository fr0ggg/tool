-- SCOVOLINO (stella R, move): ti avviti in avanti come nel collo di una bottiglia e passi attraverso, come
-- sempre. In piu' sul nemico cala dall'alto una BOTTIGLIONA DI VETRO trasparente (il cerchio avvisa): "TUNK!",
-- chiuso dentro. Dal collo scende avvitandosi uno scovolino gigante che lo strofina girando: "FRU! FRU! FRU!",
-- tra le bollicine. Poi lo scovolino si sfila di colpo e se lo porta fuori dal collo: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 240, 210)
	local WIRE = Color3.fromRGB(170, 170, 180)

	local function bottle(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(60, 110, 220)
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 250)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(7, 6.4, 6.4), color = GLASS, mat = "Glass", transp = 0.65, life = L })
		local shoulder = S.part({ shape = "Ball", size = Vector3.new(6.4, 3, 6.4), color = GLASS, mat = "Glass", transp = 0.65, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2, 2), color = GLASS, mat = "Glass", transp = 0.55, life = L })
		local rod = S.part({ size = Vector3.new(0.3, 9, 0.3), color = WIRE, mat = "Metal", life = L })
		local rings = {}
		for i = 1, 5 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.6, 3.6), color = (i % 2 == 0) and cW or cB, mat = "Fabric", life = L })
		end
		-- st.by: altezza della bottiglia sopra il nemico; st.bry: punta dello scovolino; st.spin: giro
		local st = { by = 16, bry = 20, spin = 0, spd = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.spin = st.spin + st.spd * dt
			local B = P + UP * st.by
			body.CFrame = CFrame.new(B + UP * 3.5) * V
			shoulder.CFrame = CFrame.new(B + UP * 7)
			neck.CFrame = CFrame.new(B + UP * 9.3) * V
			local R = P + UP * st.bry
			rod.CFrame = CFrame.new(R + UP * 6) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 5 do
				local w = (i == 1 or i == 5) and 0.75 or 1
				rings[i].Size = Vector3.new(0.5, 3.6 * w, 3.6 * w)
				rings[i].CFrame = CFrame.new(R + UP * (i * 0.75)) * CFrame.Angles(0, st.spin + i * 0.6, 0) * V * CFrame.Angles(math.sin(st.spin + i) * 0.15, 0, 0)
			end
			return true
		end, L)
		S.warn(P, 3.4, 0.6, c)
		S.say(P + UP * 18, "IN BOTTIGLIA!", cB, 0.6)
		S.seq({
			{ 0.3, function()
				S.anim(0.3, function(a)
					st.by = 16 * (1 - a * a)
				end, function()
					S.show("label", P + UP * 6, { tx = "TUNK!", c = GLASS, size = 1 })
					S.shake(P, 0.2)
					if u.alive then
						S.hit(u, P, 3.4, 4 * k, { knock = 0, stun = 1.7, fx = item.fx, bag = bag })
					end
				end)
			end },
			{ 0.8, function()
				S.warn(P, 3.2, 0.6, c)
				st.spd = 14
				S.anim(0.6, function(a)
					st.bry = 20 - 19 * S.ease.out(a)
				end)
			end },
		})
		-- tre strofinate a giri
		for i = 1, 3 do
			S.seq({
				{ 1.4 + (i - 1) * 0.3, function()
					st.spd = 14 + i * 6
					S.show("label", P + UP * (5 + i), { tx = "FRU!", c = cB, size = 0.7 + i * 0.1 })
					S.show("props", P + UP * 3, { c = cW, n = 3, mode = "ball" })
					if u.alive then
						local n, list = S.hit(u, P, 3.2, 2 * k, { knock = 0, fx = item.fx, bag = bag })
						for j = 1, n do
							S.status(list[j].u, "confuse", 1.2)
						end
					end
				end },
			})
		end
		S.seq({
			{ 2.4, function()
				st.spd = 30
				S.anim(0.25, function(a)
					st.bry = 1 + 16 * S.ease.out(a)
				end, function()
					S.show("label", P + UP * 13, { tx = "PLOP!", c = cB, size = 1.3 })
					S.show("sparkle", P + UP * 10, { c = cW, n = 6 })
					if u.alive then
						S.hit(u, P, 3.6, 7 * k, { knock = 18, up = 34, fx = item.fx, bag = bag })
					end
				end)
			end },
			{ 3.0, function()
				st.spd = 6
				for _, p in ipairs({ body, shoulder, neck, rod, rings[1], rings[2], rings[3], rings[4], rings[5] }) do
					S.fade(p, 0.4)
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
			G.after(0.35, function()
				bottle(ps, item)
			end, "scovolino")
		end,
	}
end
