-- COCCO (stella E, lancio): la noce di cocco vola ad arco (cerchio d'avviso) e prende il nemico in testa:
-- "TOC!", resta stordito e tre uccellini gli girano sopra la testa. Poi il cocco si spacca in due ciotole
-- piene d'acqua di cocco che cadono a terra ai suoi lati: se ci arrivi tu per primo bevi e ti curi
-- ("GLU GLU!"); se ci passa sopra un nemico la rovescia ("SPLASH!") e non beve nessuno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(120, 75, 40)
	local MILK = Color3.fromRGB(245, 245, 235)
	local BIRD = Color3.fromRGB(255, 225, 60)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local shell = cols[1] or SHELL
		local e = S.enemy(u, 45)
		local land = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
		local nut = S.model(item, { height = 1.4 * math.clamp(item.size or 1, 0.8, 1.6) })
		S.remove(nut, 2)
		S.warn(land, 3, 0.8, G.fxColor(item.fx, BIRD))
		S.say(u.model, "OCCHIO ALLA TESTA!", shell, 0.7)
		S.fly(nut, G.pos(u) + UP * 2, land + UP * 4, 0.8, 8, function()
			if not S.alive(rec) then
				return
			end
			local list = S.targets(u.team, land, 3)
			S.hit(u, land, 3, 9 * k, { knock = 15, stun = 1.2, fx = item.fx, bag = rec })
			S.show("label", land + UP * 6, { tx = "TOC!", c = BIRD })
			-- uccellini che girano sopra la testa
			local t = list[1] and list[1].u
			if t then
				local birds = {}
				for i = 1, 3 do
					birds[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BIRD, neon = true, life = 1.4 })
				end
				S.anim(1.3, function(a)
					local hp = G.pos(t) + UP * 3.2
					for i = 1, 3 do
						local ang = a * math.pi * 6 + i * math.pi * 2 / 3
						if birds[i].Parent then
							birds[i].CFrame = CFrame.new(hp + Vector3.new(math.cos(ang), 0.2 * math.sin(ang * 2), math.sin(ang)) * 1.4)
						end
					end
				end)
			end
			-- si spacca in due ciotole d'acqua di cocco
			S.remove(nut)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local bowls = {}
			for i = 1, 2 do
				local to = S.ground(land + side * (i == 1 and 4 or -4) - dir * 2)
				local b = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.9, 1.6), color = shell, mat = "Wood", life = 6 })
				local m = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.3, 1.3), color = MILK, life = 6 })
				bowls[i] = { b = b, m = m, pos = to, live = false }
				S.fly(b, land + UP * 4, to + UP * 0.4, 0.5, 3, function()
					if b.Parent then
						m.CFrame = CFrame.new(to + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2)
						bowls[i].live = true
						S.show("sparkle", to + UP, { c = MILK, n = 4 })
					end
				end, 1)
			end
			S.loop(function()
				if not S.alive(rec) then
					return false
				end
				local any = false
				for i = 1, 2 do
					local bw = bowls[i]
					if bw.b.Parent then
						any = true
					end
					if bw.live and bw.b.Parent then
						if u.alive and (G.pos(u) - bw.pos).Magnitude < 4.5 then
							bw.live = false
							G.heal(u, 10 * math.min(k, 1.5))
							S.say(bw.pos + UP * 2, "GLU GLU!", MILK, 0.8)
							S.fade(bw.b, 0.3)
							S.fade(bw.m, 0.3)
						elseif S.targets(u.team, bw.pos, 1.5)[1] then
							bw.live = false
							S.say(bw.pos + UP * 2, "SPLASH!", MILK, 0.8)
							S.fx("pop", { pos = bw.pos, r = 2, c = MILK })
							S.fade(bw.b, 0.3)
							S.fade(bw.m, 0.3)
						end
					end
				end
				return any
			end, 6)
		end, 3)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
