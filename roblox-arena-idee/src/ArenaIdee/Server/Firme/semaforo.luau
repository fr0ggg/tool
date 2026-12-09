-- SEMAFORO (stella F, arma): le mazzate normali restano. Al primo colpo e poi ogni quarto, sotto il nemico
-- si dipingono le strisce pedonali e accanto spunta un semaforo pedonale. Luce VERDE: l'OMINO VERDE salta
-- fuori dalla lanterna e attraversa le strisce a passo di marcia, "PASSO! PASSO!", spingendo via il nemico.
-- Poi giallo, "ATTENZIONE!", e luce ROSSA: salta giu' l'OMINO ROSSO, a braccia larghe davanti a lui: "ALT!",
-- e chi e' li' resta fermo di colpo. Alla fine i due omini tornano ognuno nella sua lanterna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local OFF = Color3.fromRGB(45, 45, 45)
	local YELLOW = Color3.fromRGB(255, 200, 30)

	local function man(color)
		return {
			S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = color, neon = true, life = 3 }),
			S.part({ size = Vector3.new(1, 1.5, 0.5), color = color, neon = true, life = 3 }),
			S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = color, neon = true, life = 3 }),
			S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = color, neon = true, life = 3 }),
			S.part({ size = Vector3.new(2.4, 0.3, 0.3), color = color, neon = true, life = 3 }),
		}
	end

	local function place(m, cf, step, arms)
		m[1].CFrame = cf * CFrame.new(0, 3.3, 0)
		m[2].CFrame = cf * CFrame.new(0, 2.1, 0)
		m[3].CFrame = cf * CFrame.new(-0.3, 1.35, 0) * CFrame.Angles(math.sin(step) * 0.6, 0, 0) * CFrame.new(0, -0.6, 0)
		m[4].CFrame = cf * CFrame.new(0.3, 1.35, 0) * CFrame.Angles(-math.sin(step) * 0.6, 0, 0) * CFrame.new(0, -0.6, 0)
		m[5].CFrame = cf * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, 0, arms)
	end

	local function crossing(ps, item, w)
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
		for i = -2, 2 do
			local p = center + d * i * 1.6 + UP * 0.07
			S.part({ size = Vector3.new(6, 0.1, 0.9), cf = CFrame.lookAt(p, p + d), color = WHITE, life = 3 })
		end
		local foot = center + side * 4.5
		local pole = S.part({ size = Vector3.new(0.5, 6, 0.5), cf = CFrame.new(foot + UP * 3), color = cPole, mat = "Metal", life = 3 })
		local box = S.part({ size = Vector3.new(1.4, 2.4, 1), cf = CFrame.lookAt(foot + UP * 6.8, foot + UP * 6.8 - side), color = cPole, life = 3 })
		local lampR = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = box.CFrame * CFrame.new(0, 0.55, -0.45), color = OFF, life = 3 })
		local lampG = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), cf = box.CFrame * CFrame.new(0, -0.55, -0.45), color = GREEN, neon = true, life = 3 })
		local gm, rm = man(GREEN), man(RED)
		local st = { g = CFrame.new(lampG.Position) * CFrame.new(0, -2, 0), r = CFrame.new(lampR.Position) * CFrame.new(0, -2, 0), gs = 0, rArms = 0, gOn = false, rOn = false }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			for i = 1, 5 do
				gm[i].Transparency = st.gOn and 0 or 1
				rm[i].Transparency = st.rOn and 0 or 1
			end
			place(gm, st.g, st.gs, 0)
			place(rm, st.r, 0, st.rArms)
			return t < 3
		end, 3)
		S.say(box, "VERDE! SI PASSA!", GREEN, 0.5)
		local A = S.ground(center - d * 4.5)
		local B = S.ground(center + d * 4.5)
		local Q = center
		S.seq({
			{ 0.2, function()
				st.gOn = true
				S.anim(0.35, function(a)
					local p = lampG.Position:Lerp(A, a) + UP * (3 * math.sin(a * math.pi) - 2 * (1 - a))
					st.g = CFrame.lookAt(p, p + d)
				end)
				S.warn(center, 3.5, 0.85, GREEN)
			end },
			{ 0.55, function()
				S.show("label", center + UP * 5, { tx = "PASSO! PASSO!", c = GREEN, size = 0.9 })
				S.anim(0.9, function(a)
					local p = A:Lerp(B, a) + UP * math.abs(math.sin(a * 18)) * 0.3
					st.g = CFrame.lookAt(p, p + d)
					st.gs = a * 18
				end)
			end },
			{ 1.05, function()
				if u.alive then
					S.hit(u, center - d * 1.5, 3.5, 5 * k, { knock = 18, fx = item.fx, bag = w })
				end
			end },
			{ 1.2, function()
				lampG.Color = OFF
				lampG.Material = Enum.Material.SmoothPlastic
				lampR.Color = YELLOW
				lampR.Material = Enum.Material.Neon
				S.say(box, "ATTENZIONE!", YELLOW, 0.5)
				Q = (foe.alive and S.ground(G.pos(foe))) or B
				S.warn(Q, 3.2, 0.85, RED)
			end },
			{ 1.5, function()
				lampR.Color = RED
				st.rOn = true
				local from = lampR.Position
				local to = S.ground(Q - d * 2)
				S.anim(0.4, function(a)
					local p = from:Lerp(to, a) + UP * (3 * math.sin(a * math.pi) - 2 * (1 - a))
					st.r = CFrame.lookAt(p, p + d)
					st.rArms = 0
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.flash(lampR.Position, RED, 6)
				S.show("label", Q + UP * 5, { tx = "ALT!", c = RED, size = 1.3 })
				S.hit(u, Q, 3.2, 6 * k, { knock = 6, stun = 1.1, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				local g0, r0 = st.g.Position, st.r.Position
				S.anim(0.4, function(a)
					st.g = CFrame.new(g0:Lerp(lampG.Position, a) + UP * 3 * math.sin(a * math.pi))
					st.r = CFrame.new(r0:Lerp(lampR.Position, a) + UP * 3 * math.sin(a * math.pi))
				end, function()
					st.gOn = false
					st.rOn = false
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 4 == 1 then
				crossing(ps, item, w)
			end
		end,
	}
end
