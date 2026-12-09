-- COBRA (stella E, arma): gli sputi normali restano. Al primo colpo e poi ogni quattro il cobra si alza
-- davanti a te e spalanca il cappuccio: due anelli di disegni ocra gli girano sul collo in versi
-- opposti ("SSSS..."). Chi e' davanti nel cono dello sguardo (si accende a terra) resta fermo mezzo
-- secondo, poi gli arrivano due gocce verdi, una dopo l'altra, che gli annebbiano la vista.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 230, 70)
	local OCHRE = Color3.fromRGB(215, 160, 60)

	local function hood(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local skin = item.colors[1] or Color3.fromRGB(120, 80, 40)
		local c = G.fxColor(item.fx, GREEN)
		local dir = S.dir(u, ps.aim)
		-- collo, cappuccio (due ali piatte) e due anelli di disegni che girano
		local neck = S.part({ size = Vector3.new(0.7, 3, 0.7), color = skin, life = 2.4 })
		local wings = {
			S.part({ size = Vector3.new(1.4, 2.4, 0.2), color = skin, life = 2.4 }),
			S.part({ size = Vector3.new(1.4, 2.4, 0.2), color = skin, life = 2.4 }),
		}
		local rings = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.6, 1.6), color = item.colors[2] or OCHRE, neon = true, life = 2.4 }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.9, 0.9), color = Color3.fromRGB(30, 25, 20), life = 2.4 }),
		}
		S.say(neck, "SSSS...", c, 1)
		local open = 0
		S.loop(function(dt, t)
			if not (u.alive and u.root and neck.Parent) or t > 2.2 then
				S.remove(neck)
				S.remove(wings[1])
				S.remove(wings[2])
				S.remove(rings[1])
				S.remove(rings[2])
				return false
			end
			open = math.min(1, t / 0.4)
			local rise = math.min(1, t / 0.3)
			local base = S.face(G.pos(u) + dir * 2 + UP * (-1 + rise * 2), dir)
			neck.CFrame = base * CFrame.new(0, 0, 0) * CFrame.Angles(math.sin(t * 6) * 0.08, 0, 0)
			local top = neck.CFrame * CFrame.new(0, 1.3, 0.1)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				wings[i].CFrame = top * CFrame.new(s * 0.75 * open, 0, 0) * CFrame.Angles(0, -s * 0.4 * open, 0)
			end
			rings[1].CFrame = top * CFrame.new(0, 0, 0.15) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(t * 8, 0, 0)
			rings[2].CFrame = top * CFrame.new(0, 0, 0.2) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(-t * 10, 0, 0)
			return true
		end, 2.5)
		-- il cono dello sguardo si accende a terra (avviso 0,6 s), poi chi e' dentro resta fermo
		local from = G.pos(u)
		S.fx("cone", { c = c, dir = dir, from = from, range = 18 })
		S.warn(S.ground(from + dir * 10), 5, 0.6, c)
		local frozen = {}
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("ring", S.ground(from + dir * 10), { c = c, r = 6, n = 1 })
				local list = G.targets(u.team, from, 18)
				for i = 1, #list do
					local o = list[i].u
					if G.flatDir(from, G.pos(o)):Dot(dir) > 0.8 then
						frozen[#frozen + 1] = o
						S.status(o, "stun", 0.5, 1, u)
						S.show("glyphs", o, { tx = "@", c = c, n = 3, mode = "swirl", dur = 0.6 })
					end
				end
			end },
		})
		-- due gocce, una dopo l'altra, sui primi due ipnotizzati (o sul nemico davanti)
		for j = 1, 2 do
			S.seq({ { 0.7 + (j - 1) * 0.35, function()
				if not (u.alive and u.root) then
					return
				end
				local o = frozen[j] or frozen[1]
				if not (o and o.alive) then
					return
				end
				local land = G.pos(o)
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, mat = "Glass", life = 1 })
				S.fly(drop, S.cf(neck).Position + UP * 1.4, land + UP * 1.5, 0.3, 2, function()
					S.remove(drop)
					if u.alive and o.alive then
						S.fx("pop", { pos = land + UP * 1.5, r = 1.5, c = c })
						S.hitOne(u, o, 4 * k, { knock = 5, fx = item.fx, bag = w })
						S.status(o, "blind", 2, 1, u)
						if j == 2 then
							S.show("label", o, { tx = "VEDO TUTTO VERDE!", c = c })
						end
					end
				end)
			end } })
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			hood(ps, item, w)
		end,
	}
end
