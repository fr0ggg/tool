-- SEMAFORO (stella F, arma): le mazzate normali restano. Al primo colpo e poi ogni quarto accanto al nemico
-- spunta un semaforo pedonale col ROSSO acceso e la scatoletta gialla del PULSANTE: "ATTENDERE VERDE".
-- Un guantino bianco non ha pazienza e preme, preme, preme: "BIP! BIP! BIP! BIP!" (il cerchio e' l'avviso),
-- e ogni bip da' una scossetta al nemico. Il semaforo si spazientisce, passa al giallo, "UFFA!"... e "VERDE!
-- VAI!": la luce verde esplode in una folata che lo spazza via. Il guantino, soddisfatto: "...BIP?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OFF = Color3.fromRGB(45, 45, 45)
	local YELLOW = Color3.fromRGB(255, 200, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function button(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local foe = G.nearestEnemy(u.team, S.aim(u, ps.aim, 40), 16) or S.enemy(u, 30)
		if not foe then
			return
		end
		local k = S.mul(item)
		local cPole = item.colors[1] or Color3.fromRGB(60, 60, 65)
		local RED = item.colors[2] or Color3.fromRGB(240, 40, 40)
		local GREEN = item.colors[3] or Color3.fromRGB(40, 220, 80)
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		local center = S.ground(G.pos(foe))
		local d = G.flatDir(G.pos(u), center)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local foot = center + side * 4
		local face = CFrame.lookAt(foot, foot - side)
		local pole = S.part({ size = Vector3.new(0.5, 6, 0.5), cf = CFrame.new(foot + UP * 3), color = cPole, mat = "Metal", life = L })
		local box = S.part({ size = Vector3.new(1.4, 3.3, 1), cf = face * CFrame.new(0, 7.2, 0), color = cPole, life = L })
		local lamps = {}
		local cols = { RED, YELLOW, GREEN }
		for i = 1, 3 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = box.CFrame * CFrame.new(0, 1.05 - (i - 1) * 1.05, -0.45), color = OFF, life = L })
		end
		local btnBox = S.part({ size = Vector3.new(1.1, 1.5, 0.6), cf = face * CFrame.new(0, 3.4, -0.5), color = YELLOW, life = L })
		local btn = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = btnBox.CFrame * CFrame.new(0, -0.1, -0.3), color = Color3.fromRGB(30, 30, 30), neon = true, life = L })
		local arm = S.part({ size = Vector3.new(0.18, 0.18, 1), color = WHITE, life = L })
		local glove = S.part({ shape = "Ball", size = Vector3.new(0.75, 0.75, 0.75), color = WHITE, life = L })
		local function light(i)
			for j = 1, 3 do
				lamps[j].Color = (j == i) and cols[j] or OFF
				lamps[j].Material = (j == i) and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
		light(1)
		-- il guantino sta davanti al pulsante; poke = quanto e' premuto (0..1)
		local st = { poke = 0 }
		local bp = btn.Position
		local root = bp - side * 2.2 + UP * 0.6
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local gp = root:Lerp(bp - side * 0.35, 0.35 + 0.65 * st.poke) + UP * math.sin(t * 5) * 0.05
			glove.CFrame = CFrame.new(gp)
			local mid = (root + gp) / 2
			arm.Size = Vector3.new(0.18, 0.18, math.max(0.2, (gp - root).Magnitude))
			arm.CFrame = CFrame.lookAt(mid, gp)
			return t < L
		end, L)
		S.say(btnBox, "ATTENDERE VERDE", YELLOW, 0.6)
		S.warn(center, 3.6, 1.3, RED)
		local function press(n)
			S.anim(0.14, function(a)
				st.poke = math.sin(a * math.pi)
			end)
			btn.Color = RED
			G.after(0.1, function()
				if btn.Parent then
					btn.Color = Color3.fromRGB(30, 30, 30)
				end
			end, "semaforo bip")
			if not u.alive then
				return
			end
			S.show("label", btnBox.Position + UP * (1.5 + n * 0.4), { tx = "BIP!", c = YELLOW, size = 0.7 + n * 0.1 })
			S.show("ring", center + UP * 0.5, { c = RED, r = 3.2, dur = 0.25 })
			S.hit(u, center, 3.6, 2 * k, { knock = 2, fx = item.fx, bag = w })
		end
		local Q = center
		S.seq({
			{ 0.6, function()
				press(1)
			end },
			{ 0.82, function()
				press(2)
			end },
			{ 1.04, function()
				press(3)
			end },
			{ 1.26, function()
				press(4)
			end },
			{ 1.5, function()
				light(2)
				S.say(box, "UFFA!", YELLOW, 0.5)
				Q = (foe.alive and S.ground(G.pos(foe))) or center
				if (Q - center).Magnitude > 10 then
					Q = center
				end
				S.warn(Q, 4.2, 0.65, GREEN)
			end },
			{ 2.15, function()
				light(3)
				if not u.alive then
					return
				end
				S.flash(lamps[3].Position, GREEN, 6)
				S.show("label", Q + UP * 5, { tx = "VERDE! VAI!", c = GREEN, size = 1.3 })
				S.fx("pulse", { c = GREEN, pos = Q + UP, r = 4.2 })
				S.hit(u, Q, 4.2, 9 * k, { knock = 30, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.55, function()
				S.say(glove, "...BIP?", WHITE, 0.5)
			end },
			{ 2.8, function()
				for _, p in ipairs({ pole, box, lamps[1], lamps[2], lamps[3], btnBox, btn, arm, glove }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				button(ps, item, w)
			end
		end,
	}
end
