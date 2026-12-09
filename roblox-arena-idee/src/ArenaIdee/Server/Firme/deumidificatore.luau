-- DEUMIDIFICATORE (stella T, aura): asciuga l'aria e anche la vita dei nemici vicini, come sempre. In piu'
-- accanto al nemico si posa un DEUMIDIFICATORE bianco con la vaschetta trasparente: "ARIA UMIDA RILEVATA!".
-- Le goccioline si staccano da lui e volano nella griglia, "SLURP... SLURP...", la vaschetta si riempie a
-- vista e lui si asciuga un pochino a ogni sorso. "VASCHETTA PIENA!": il cassetto scatta fuori, si ribalta
-- verso di lui e gli rovescia addosso tutta l'acqua raccolta in un'onda (il cerchio avvisa): "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 242, 245)
	local WATER = Color3.fromRGB(90, 180, 245)
	local DARK = Color3.fromRGB(70, 80, 95)

	local function dry(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cA = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = d:Cross(UP).Unit
		local C = P - side * 5.5
		local L = 4
		local body = S.part({ size = Vector3.new(3.2, 5, 2.4), color = cW, life = L })
		local grille = S.part({ size = Vector3.new(2.6, 0.8, 0.1), color = DARK, mat = "DiamondPlate", life = L })
		local led = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(80, 230, 90), neon = true, life = L })
		local tank = S.part({ size = Vector3.new(2.6, 1.7, 1), color = cA:Lerp(Color3.new(1, 1, 1), 0.6), mat = "Glass", transp = 0.5, life = L })
		local water = S.part({ size = Vector3.new(2.4, 0.1, 0.8), color = cA, life = L })
		local drops = {}
		for i = 1, 4 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cA, transp = 1, life = L })
		end
		local wave = S.part({ size = Vector3.new(4, 1.2, 1.5), color = cA, mat = "Glass", transp = 1, life = L })
		-- drop = cassetto fuori, tip = cassetto ribaltato, lvl = livello dell'acqua, y = cade dall'alto
		local st = { drop = 0, tip = 0, lvl = 0, y = 8, suck = false }
		S.loop(function(dt, t)
			if st.done or not body.Parent then
				return false
			end
			local base = S.face(C + UP * st.y, side)
			body.CFrame = base * CFrame.new(0, 2.5, 0)
			grille.CFrame = base * CFrame.new(0, 4.3, -1.25)
			led.CFrame = base * CFrame.new(1.1, 4.9, -1)
			local tc = base * CFrame.new(0, 0.95, -0.9 - st.drop * 1.6) * CFrame.Angles(-st.tip, 0, 0)
			tank.CFrame = tc
			local h = math.max(0.1, 1.5 * st.lvl * (1 - st.tip))
			water.Size = Vector3.new(2.4, h, 0.8)
			water.CFrame = tc * CFrame.new(0, -0.75 + h / 2, 0)
			for i = 1, 4 do
				local a = (t * 1.6 + i / 4) % 1
				local from = (e.alive and G.pos(e) or P) + Vector3.new(math.cos(i * 1.7), 0.5, math.sin(i * 1.7)) * 1.2
				local to = grille.Position
				drops[i].Transparency = st.suck and 0.15 or 1
				drops[i].CFrame = CFrame.new(from:Lerp(to, a) + UP * 2.5 * math.sin(a * math.pi))
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.y = 8 * (1 - a * a)
		end)
		S.say(grille, "ARIA UMIDA RILEVATA!", cA, 0.8)
		S.warn(P, 4, 0.6, c)
		S.show("meter", C + UP * 7, { tx = "ACQUA", c = cA, dur = 1.6 })
		st.suck = true
		for i = 1, 3 do
			G.after(0.6 + i * 0.45, function()
				if not (u.alive and e.alive) then
					return
				end
				st.lvl = i / 3
				if (G.pos(e) - C).Magnitude < 16 then
					S.say(grille, "SLURP...", cA, 0.35)
					S.hitOne(u, e, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end, "deumidificatore sorso")
		end
		local T
		S.seq({
			{ 2.05, function()
				st.suck = false
				led.Color = Color3.fromRGB(240, 60, 50)
				S.say(body, "VASCHETTA PIENA!", Color3.fromRGB(240, 60, 50), 0.8)
				T = S.ground(e.alive and G.pos(e) or P)
				S.warn(T, 4, 0.75, c)
				S.anim(0.3, function(a)
					st.drop = S.ease.back(a)
				end)
			end },
			{ 2.55, function()
				S.anim(0.25, function(a)
					st.tip = 1.6 * a
				end)
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				local A = tank.Position
				local dirW = G.flatDir(A, T)
				if dirW.Magnitude < 0.1 then
					dirW = side
				end
				wave.Transparency = 0.25
				S.anim(0.3, function(a)
					local p = A:Lerp(S.ground(T + dirW * 2) + UP * 0.6, a)
					wave.CFrame = S.face(p, dirW)
					wave.Size = Vector3.new(4 + 2 * a, 1.2 + a, 1.5)
				end, function()
					S.fade(wave, 0.3)
				end)
				S.show("label", T + UP * 6, { tx = "SPLASH!", c = cA, size = 1.2 })
				S.show("props", T + UP, { c = cA, c2 = Color3.new(1, 1, 1), n = 12, mode = "ball" })
				S.hit(u, T - dirW * 1.5, 4, 9 * k, { knock = 26, up = 8, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 3.3, function()
				S.say(body, "CHE ARIA SECCA, ORA!", cW, 0.6)
			end },
			{ 3.6, function()
				st.done = true
				for _, p in ipairs({ body, grille, led, tank, water }) do
					S.fade(p, 0.3)
				end
				for i = 1, 4 do
					S.remove(drops[i])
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
			G.after(0.2, function()
				dry(ps, item)
			end, "deumidificatore")
		end,
	}
end
