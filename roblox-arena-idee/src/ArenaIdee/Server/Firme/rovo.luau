-- ROVO (stella J, aura): il roveto che graffia e rallenta resta. In piu' tra le sue spine ti girano attorno
-- sei more che maturano a vista d'occhio: verdi... rosse... NERE E MATURE! A quel punto il rovo le spara
-- tre alla volta sul nemico, ognuna sul suo cerchietto: "SPLAT!", scoppiano in una pozza di succo viola
-- appiccicoso che lo rallenta. Poi le ultime tre, sul punto dove si e' spostato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 190, 70)
	local RED = Color3.fromRGB(210, 40, 50)
	local RIPE = Color3.fromRGB(45, 20, 60)
	local JUICE = Color3.fromRGB(120, 30, 120)
	local N = 6

	local function berries(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, JUICE)
		local cThorn = item.colors[1] or Color3.fromRGB(40, 90, 40)
		local b = {}
		for i = 1, N do
			b[i] = { p = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GREEN, mat = "Pebble", life = 3.4 }), free = true }
		end
		local thorns = {}
		for i = 1, N do
			thorns[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1.2, 0.6), color = cThorn, life = 3.4 })
		end
		S.loop(function(dt, t)
			if not (u.alive and thorns[1].Parent) then
				return false
			end
			local P = G.pos(u)
			for i = 1, N do
				local a = t * 1.5 + i * math.pi * 2 / N
				local ring = Vector3.new(math.cos(a), 0, math.sin(a))
				if b[i].free and b[i].p.Parent then
					b[i].p.CFrame = CFrame.new(P + ring * 3 + UP * (1 + math.sin(t * 4 + i) * 0.3))
				end
				local ta = a + math.pi / N
				thorns[i].CFrame = CFrame.lookAt(P + Vector3.new(math.cos(ta), 0, math.sin(ta)) * 3.3 - UP * 1.6, P - UP * 1.6) * CFrame.Angles(0, math.pi, 0)
			end
			return true
		end, 3.4)
		-- maturano: verdi, rosse, nere
		local stages = { { 0, GREEN, "verdi..." }, { 0.45, RED, "rosse..." }, { 0.9, RIPE, "MATURE!" } }
		for s = 1, 3 do
			S.seq({ { stages[s][1], function()
				for i = 1, N do
					if b[i].p.Parent then
						b[i].p.Color = stages[s][2]
						b[i].p.Size = Vector3.new(0.9, 0.9, 0.9) * (1 + (s - 1) * 0.25)
					end
				end
				if u.alive then
					S.show("label", u.model, { tx = stages[s][3], c = stages[s][2], size = 0.6 + s * 0.15 })
				end
			end } })
		end
		local function volley(first, t0)
			S.seq({ { t0, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					return
				end
				local T = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), T)
				local side = Vector3.new(-d.Z, 0, d.X)
				for j = 0, 2 do
					local q = b[first + j]
					local spot = S.ground(T + side * (j - 1) * 2.4)
					if q.p.Parent then
						q.free = false
						S.warn(spot, 2.4, 0.6, c)
						S.fly(q.p, q.p.Position, spot + UP * 0.4, 0.6, 6, function()
							S.remove(q.p)
							if not u.alive then
								return
							end
							S.show("label", spot + UP * 3.5, { tx = "SPLAT!", c = JUICE, size = 0.8 })
							local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3.6, 3.6), color = JUICE, life = 1.8, shadow = false,
								cf = CFrame.new(spot + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
							S.fade(puddle, 1.7)
							S.hit(u, spot, 2.4, 3 * k, { knock = 6, slow = 1.6, fx = item.fx, bag = bag })
						end, 2)
					end
				end
			end } })
		end
		volley(1, 1.15)
		volley(4, 1.9)
		S.seq({ { 3, function()
			for i = 1, N do
				S.fade(thorns[i], 0.3)
				if b[i].free then
					S.fade(b[i].p, 0.3)
				end
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			berries(ps, item)
		end,
	}
end
