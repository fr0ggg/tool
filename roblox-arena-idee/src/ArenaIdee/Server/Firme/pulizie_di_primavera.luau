-- PULIZIE DI PRIMAVERA (stella N, buff): si spalanca tutto e via ogni malanno per te e gli alleati, come
-- sempre. In piu' sopra il nemico compare uno stendino con il TAPPETO di casa appeso ad arieggiare, e arriva
-- il BATTIPANNI di vimini: "PAF! PAF! PAF!", a ogni botta (cerchio d'avviso) una nuvola di polvere gli piove
-- addosso. All'ultima il tappeto vola via pulito tra i fiori: "PROFUMO DI BUCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(175, 165, 150)
	local WICKER = Color3.fromRGB(200, 160, 90)
	local ROPE = Color3.fromRGB(240, 240, 235)
	local FLOWER = Color3.fromRGB(255, 160, 200)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(160, 220, 120)
			local cR2 = item.colors[2] or Color3.fromRGB(250, 220, 80)
			local c = G.fxColor(item.fx, DUST)
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local L = 3.4
			local poles, rug, stripes = {}, nil, {}
			for i = 1, 2 do
				poles[i] = S.part({ size = Vector3.new(0.3, 8, 0.3), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = L, cf = CFrame.new(P + side * (i == 1 and -4 or 4) + UP * 4) })
			end
			S.part({ size = Vector3.new(8, 0.12, 0.12), color = ROPE, life = L, cf = S.face(P + UP * 7.9, d) })
			rug = S.part({ size = Vector3.new(6, 3.4, 0.2), color = cR, mat = "Fabric", life = L })
			for i = 1, 3 do
				stripes[i] = S.part({ size = Vector3.new(6.05, 0.35, 0.25), color = cR2, mat = "Fabric", life = L })
			end
			local handle = S.part({ size = Vector3.new(0.3, 2.6, 0.3), color = WICKER, mat = "Wood", life = L })
			local paddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = WICKER, mat = "Fabric", transp = 0.25, life = L })
			local st = { swing = 0, sway = 0, fly = 0 }
			S.loop(function(dt, t)
				if not rug.Parent then
					return false
				end
				st.sway = st.sway * math.max(0, 1 - dt * 4)
				local top = P + UP * 7.9 + UP * (st.fly * 10) + d * (st.fly * 6)
				local rcf = S.face(top, d) * CFrame.Angles(math.sin(t * 2) * 0.05 + st.sway, 0, st.fly * 2) * CFrame.new(0, -1.7, 0)
				rug.CFrame = rcf
				for i = 1, 3 do
					stripes[i].CFrame = rcf * CFrame.new(0, -1.7 + i * 0.85, 0)
				end
				local hcf = S.face(P - d * 2.6 + UP * 5.2, d) * CFrame.Angles(math.rad(-30 + 90 * st.swing), 0, 0)
				handle.CFrame = hcf
				paddle.CFrame = hcf * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, math.pi / 2, 0)
				return u.alive
			end, L)
			S.say(rug, "ARIA NUOVA!", cR, 0.6)
			-- tre battute: ognuna con il suo cerchio
			for n = 1, 3 do
				local T
				G.after(0.1 + (n - 1) * 0.55, function()
					if not u.alive then
						return
					end
					T = S.ground(e and e.alive and G.pos(e) or P)
					if (T - P).Magnitude > 5 then
						T = P
					end
					S.warn(T, 3.2, 0.55, c)
				end, "primavera avviso")
				G.after(0.65 + (n - 1) * 0.55, function()
					if not (u.alive and T) then
						return
					end
					S.anim(0.1, function(a)
						st.swing = a
					end, function()
						st.sway = 0.35
						S.anim(0.2, function(a)
							st.swing = 1 - a
						end)
					end)
					S.show("label", P + UP * 9, { tx = "PAF!", c = WICKER, size = 0.6 + n * 0.25 })
					S.show("smoke", T + UP * 3, { c = DUST, n = 5 + n, r = 2.5 })
					S.fx("poof", { c = c, pos = T + UP * 3, r = 3.2 })
					local _, list = S.hit(u, T, 3.2, ((n == 3) and 7 or 3) * k, { knock = (n == 3) and 22 or 4, up = (n == 3) and 16 or nil, fx = item.fx, bag = bag })
					for j = 1, #list do
						S.status(list[j].u, (n == 3) and "confuse" or "slow", 1)
					end
				end, "primavera paf")
			end
			-- il tappeto vola via pulito
			G.after(2.0, function()
				if not rug.Parent then
					return
				end
				S.anim(0.8, function(a)
					st.fly = a
				end)
				S.say(rug, "PROFUMO DI BUCATO!", cR2, 0.8)
				S.show("confetti", P + UP * 6, { c = FLOWER, c2 = cR, n = 16 })
				S.show("props", P + UP * 6, { mode = "ball", c = FLOWER, c2 = cR2, n = 8, size = 0.4 })
			end, "primavera fine")
			G.after(2.8, function()
				for _, p in ipairs({ rug, handle, paddle, poles[1], poles[2], stripes[1], stripes[2], stripes[3] }) do
					if p.Parent then
						S.fade(p, 0.4)
					end
				end
			end, "primavera via")
		end,
	}
end
