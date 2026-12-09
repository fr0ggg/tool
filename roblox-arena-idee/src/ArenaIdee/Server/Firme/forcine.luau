-- FORCINE (stella L, shoot): il ventaglio di forcine resta. Al primo colpo e poi ogni cinque l'OMBRA del
-- nemico si allunga per terra dietro di lui (il cerchio e' l'avviso): "FERMO LI'!". Quattro forcine
-- giganti volano girando e gliela appuntano al pavimento, "TAC! TAC! TAC! TAC!": se l'ombra e' inchiodata
-- lui resta incollato al suo posto. Poi le forcine saltano via, l'ombra torna indietro come un elastico,
-- "STRAPP!", e lo tira su in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(25, 20, 40)
	local L = 4.5
	local NP = 4

	local function pinShadow(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local cT = item.colors[2] or Color3.fromRGB(240, 195, 80)
		local c = G.fxColor(item.fx, cT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = S.face(P, d)
		local T = 3
		local shadow = S.part({ size = Vector3.new(3, 0.12, 0.1), color = SHADOW, transp = 0.3, life = T })
		local sh = { len = 0 }
		local pins = {}
		local spots = { { -1.3, 1.5 }, { 1.3, 1.5 }, { -1, 5.5 }, { 1, 5.5 } }
		local from = G.pos(u) + UP * 3
		for i = 1, NP do
			local ps2 = {}
			for j = 1, 2 do
				ps2[j] = S.part({ size = Vector3.new(0.3, L, 0.3), color = cP, mat = "Metal", life = T })
			end
			ps2[3] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = cT, mat = "Metal", life = T })
			pins[i] = { parts = ps2, pos = from, tumble = 0, yaw = i * 0.7 }
		end
		S.loop(function(dt, t)
			if not shadow.Parent then
				return false
			end
			local ln = math.max(0.1, sh.len)
			shadow.Size = Vector3.new(3, 0.12, ln)
			shadow.CFrame = F * CFrame.new(0, 0.1, -ln / 2)
			for i = 1, NP do
				local p = pins[i]
				local cf = CFrame.new(p.pos) * CFrame.Angles(0, p.yaw, 0) * CFrame.Angles(p.tumble, 0, 0)
				if p.parts[1].Parent then
					p.parts[1].CFrame = cf * CFrame.new(-0.3, L / 2, 0)
					p.parts[2].CFrame = cf * CFrame.new(0.3, L / 2, 0)
					p.parts[3].CFrame = cf * CFrame.new(0, L, 0) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			return t < T - 0.05
		end, T)
		S.anim(0.4, function(a)
			sh.len = 7 * S.ease.out(a)
		end)
		S.say(P + UP * 7, "FERMO LI'!", c, 0.8)
		S.warn(P, 4.5, 1.0, c)
		G.after(0.7, function()
			S.warn(P, 4.5, 0.8, c)
		end, "forcine avviso")
		for i = 1, NP do
			local Q = (F * CFrame.new(spots[i][1], 0, -spots[i][2])).Position - UP * 0.8
			G.after(0.3 + (i - 1) * 0.15, function()
				local p = pins[i]
				S.anim(0.5, function(a)
					p.pos = from:Lerp(Q, a) + UP * (7 * 4 * a * (1 - a))
					p.tumble = (1 - a) * math.pi * 4
				end, function()
					p.pos = Q
					p.tumble = 0
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "TAC!", c = cT, size = 0.8 })
					S.fx("thud", { pos = Q, r = 1.5 })
					local _, list = S.hit(u, P, 4.5, (i == 1 and 3 or 2) * k, { knock = 0, fx = item.fx, bag = w })
					if i == 1 then
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.5)
						end
					end
				end)
			end, "forcine volo")
		end
		S.seq({
			{ 1.3, function()
				S.warn(P, 4.5, 0.6, c)
				S.say(shadow, "NNNH!", SHADOW, 0.5)
			end },
			{ 1.9, function()
				for i = 1, NP do
					local p = pins[i]
					local q0 = p.pos
					S.anim(0.4, function(a)
						p.pos = q0 + UP * 6 * a + Vector3.new(math.cos(i * 1.6), 0, math.sin(i * 1.6)) * 3 * a
						p.tumble = a * math.pi * 3
					end, function()
						for j = 1, 3 do
							S.fade(p.parts[j], 0.2)
						end
					end)
				end
				S.anim(0.15, function(a)
					sh.len = 7 * (1 - a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "STRAPP!", c = cT, size = 1.3 })
				S.show("smoke", P + UP, { c = SHADOW, n = 5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 10, up = 12, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			pinShadow(ps, item, w)
		end,
	}
end
