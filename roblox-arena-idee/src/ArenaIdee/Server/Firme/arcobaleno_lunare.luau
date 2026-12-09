-- ARCOBALENO LUNARE (stella P, beam): il raggio bianco di luce di luna resta. Al primo colpo e poi ogni tre
-- parte il CROQUET DI MEZZANOTTE: l'arcobaleno lunare, ancora tutto bianco, cala dal cielo e si pianta per
-- terra a cavallo del nemico come la porticina del croquet, "TOC!". Davanti rotola una lunetta-pallina e
-- dietro di lei si alza un martello con la stella in cima: "MIRA..." (il cerchio e' l'avviso). "TOC!": la
-- luna parte, passa sotto l'arco e travolge il nemico, "PASSATA!", e l'arco finalmente si colora tutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 255)
	local LILAC = Color3.fromRGB(190, 160, 255)
	local MOON = Color3.fromRGB(225, 228, 240)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local RAINBOW = {
		Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 160, 60), Color3.fromRGB(255, 230, 70), Color3.fromRGB(90, 220, 110),
		Color3.fromRGB(80, 170, 255), Color3.fromRGB(110, 90, 230), Color3.fromRGB(200, 110, 240),
	}
	local N = 7

	local function croquet(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.moonbowBusy = G.now() + 3
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or LILAC)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local L = 2.8
			local AR = 4.5
			local M0 = P - d * 12
			local arc = {}
			for i = 1, N do
				arc[i] = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cW, neon = true, life = L })
			end
			local moon = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = MOON, mat = "Slate", life = L })
			local stick = S.part({ size = Vector3.new(0.3, 0.3, 4.5), color = WOOD, life = L })
			local head = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.4, 1.4), color = c, life = L })
			local star = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(255, 235, 120), neon = true, life = L })
			-- y = altezza dell'arco, swing = martello (angolo, >0 indietro), mp = dove sta la luna
			local st = { y = 10, swing = 0, mp = M0 + UP * 1.5 }
			local H = M0 - d * 2 + UP * 5.5
			local seen = {}
			S.loop(function(dt, t)
				if not moon.Parent then
					return false
				end
				for i = 1, N do
					local th = math.pi * (i - 1) / (N - 1)
					arc[i].CFrame = CFrame.new(P + side * math.cos(th) * AR + UP * (math.sin(th) * AR + 0.4 + st.y))
				end
				local dirv = -UP * math.cos(st.swing) - d * math.sin(st.swing)
				local hp = H + dirv * 4.5
				stick.CFrame = CFrame.lookAt(H + dirv * 2.25, H + dirv * 3)
				head.CFrame = CFrame.lookAt(hp, hp + d) * CFrame.Angles(0, math.pi / 2, 0)
				star.CFrame = CFrame.new(H)
				moon.CFrame = CFrame.new(st.mp) * CFrame.Angles(0, 0, -t * 6)
				return u.alive
			end, L)
			S.show("label", P + UP * 11, { tx = "CROQUET DI MEZZANOTTE!", c = cW, size = 0.9 })
			S.anim(0.3, function(a)
				st.y = 10 * (1 - a * a)
			end, function()
				S.show("label", P + UP * 6, { tx = "TOC!", c = cW, size = 0.8 })
				S.shake(P, 0.2)
			end)
			S.seq({
				{ 0.4, function()
					S.say(H + UP * 2, "MIRA...", c, 0.8)
					S.warn(P, 3.6, 1.05, c)
					S.anim(0.5, function(a)
						st.swing = 1.3 * S.ease.out(a)
					end)
				end },
				{ 1.0, function()
					S.anim(0.12, function(a)
						st.swing = 1.3 - 1.6 * a
					end)
				end },
				{ 1.12, function()
					if not u.alive then
						return
					end
					S.show("label", M0 + UP * 5, { tx = "TOC!", c = c, size = 1 })
					local prev = st.mp
					S.anim(0.55, function(a)
						st.mp = M0:Lerp(P + d * 7, S.ease.out(a)) + UP * 1.5
						if a > 0.15 then
							S.sweep(u, prev, st.mp, 2.6, 10 * k, { knock = 22, up = 10, fx = item.fx, bag = w }, seen)
						end
						prev = st.mp
					end)
				end },
				{ 1.6, function()
					S.show("label", P + UP * 8, { tx = "PASSATA!", c = cW, size = 1.2 })
					for i = 1, N do
						arc[i].Color = RAINBOW[i]
					end
					S.show("sparkle", P + UP * 4, { c = cW, n = 8 })
				end },
				{ 2.4, function()
					for i = 1, N do
						S.fade(arc[i], 0.3)
					end
					S.fade(moon, 0.3)
					S.fade(stick, 0.3)
					S.fade(head, 0.3)
					S.fade(star, 0.3)
				end },
			})
		end, "arcobaleno_lunare")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.moonbowBusy or 0) then
				return
			end
			croquet(ps, item, w)
		end,
	}
end
