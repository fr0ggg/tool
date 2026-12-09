-- CANNOCCHIALE (stella G, colpo): davanti a te un cannocchiale d'ottone si allunga a scatti, tre tubi che
-- escono uno dall'altro, e punta il nemico piu' vicino: "NEMICO AVVISTATO!". Da dietro di te partono tre
-- palle di cannone, come un artigliere che prende la mira: la prima cade corta ("CORTO!"), la seconda
-- lunga ("LUNGO!"); alla terza sotto il nemico compare una X rossa e... "CENTRO!", con pioggia di monete.
-- Ogni palla ha il suo cerchio d'avviso a terra prima di cadere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(220, 170, 60)
	local WOOD = Color3.fromRGB(100, 65, 35)
	local IRON = Color3.fromRGB(35, 35, 40)
	local RED = Color3.fromRGB(230, 40, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cb = item.colors[1] or BRASS
			local cw = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 50))
			dir = dir or S.dir(u)
			local e = S.enemy(u, 50)
			local f = e and G.flatDir(G.pos(u), G.pos(e)) or dir
			local base = G.pos(u) + f * 3 + UP * 1.5
			local look = (f + UP * 0.15).Unit
			local tubes = {}
			for i = 1, 3 do
				local d = 1.1 - i * 0.2
				tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, d, d), color = (i == 1) and cw or cb, mat = "Metal", life = 4.2 })
			end
			local function draw(ext)
				for i = 1, 3 do
					if tubes[i].Parent then
						local p = base + look * ((i - 1) * 1.2 * ext)
						tubes[i].CFrame = CFrame.lookAt(p, p + look) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end
			end
			draw(0)
			S.anim(0.4, function(a)
				draw(S.ease.back(a))
			end)
			S.say(base + UP * 2, "NEMICO AVVISTATO!", cb, 1)
			local words = { "CORTO!", "LUNGO!", "CENTRO!" }
			local offs = { -5, 5, 0 }
			for n = 1, 3 do
				local t0 = 0.3 + (n - 1) * 0.65
				S.seq({ { t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local tgt = (e and e.alive) and G.pos(e) or (base + f * 16)
					local P = S.ground(tgt + f * offs[n])
					local r = (n == 3) and 5 or 4
					S.warn(P, r, 0.7, c)
					if n == 3 then
						S.part({ size = Vector3.new(0.5, 0.15, 5), cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, math.pi / 4, 0), color = RED, neon = true, life = 1 })
						S.part({ size = Vector3.new(0.5, 0.15, 5), cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, -math.pi / 4, 0), color = RED, neon = true, life = 1 })
					end
					local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = IRON, mat = "Metal", life = 1.2 })
					local from = G.pos(u) - f * 20 + UP * 25
					S.fly(ball, from, P + UP * 0.8, 0.7, 18, function()
						S.remove(ball)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = words[n], c = (n == 3) and RED or cb, size = (n == 3) and 1.3 or 0.8 })
						S.fx("boom", { c = c, pos = P + UP, r = r })
						S.shake(P, (n == 3) and 1.5 or 0.6)
						S.hit(u, P, r, ((n == 3) and 12 or 4) * k, { knock = (n == 3) and 45 or 20, up = (n == 3) and 20 or nil, fx = item.fx, bag = rec })
						if n == 3 then
							S.fx("coins", { pos = P + UP * 2 })
							S.fx("crater", { pos = P, r = 3 })
						end
					end)
				end } })
			end
			S.seq({ { 3.4, function()
				S.anim(0.3, function(a)
					draw(1 - a)
				end, function()
					for i = 1, 3 do
						if tubes[i].Parent then
							S.fade(tubes[i], 0.3)
						end
					end
				end)
			end } })
		end,
	}
end
