-- SOMMOZZATORE (stella F, arma): gli arpioni normali restano. Al primo colpo e poi ogni quattro il sub si
-- sfila la bombola dalla schiena e la lancia: la bombola gialla parte sibilando ("PSSSHH!") e zigzaga
-- verso il nemico lasciando una scia di bollicine, mentre a terra si accende un cerchio blu (l'avviso).
-- Arrivata sbatte e si apre in una BOLLA gigante che intrappola il nemico e lo porta in alto; poi la bolla
-- fa "BLOP!" e lui ricade giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 205, 30)
	local WATER = Color3.fromRGB(80, 170, 255)
	local BLACK = Color3.fromRGB(30, 30, 30)

	local function tank(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local e = G.nearestEnemy(u.team, S.aim(u, ps.aim, 60), 20) or S.enemy(u, 50)
		local lock = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local from = G.pos(u) + UP * 1.5 - S.dir(u, ps.aim) * 0.8
		local side = Vector3.new(-(lock - from).Z, 0, (lock - from).X)
		side = side.Magnitude > 0.01 and side.Unit or Vector3.new(1, 0, 0)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.8, 0.8), color = item.colors[1] or YELLOW, mat = "Metal", life = 1.2 })
		local valve = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = item.colors[2] or BLACK, life = 1.2 })
		S.say(body, "PSSSHH!", c, 0.8)
		S.warn(lock, 4.5, 0.8, c)
		local n = 0
		S.anim(0.8, function(a, dt)
			if not body.Parent then
				return
			end
			local p = from:Lerp(lock + UP * 2, a) + side * math.sin(a * math.pi * 4) * 2 * (1 - a) + UP * 2 * math.sin(a * math.pi)
			local look = (lock + UP * 2 - p)
			local cf = CFrame.lookAt(p, p + (look.Magnitude > 0.01 and look or Vector3.new(0, 0, -1))) * CFrame.Angles(0, math.pi / 2, a * 20)
			body.CFrame = cf
			valve.CFrame = cf * CFrame.new(-1.1, 0, 0)
			n = n + 1
			if n % 5 == 0 then
				S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), pos = p, color = c, mat = "Glass", transp = 0.5, life = 0.5 })
			end
		end, function()
			S.remove(body)
			S.remove(valve)
			if not (u.alive and u.root) then
				return
			end
			-- la bolla gigante
			S.show("label", lock + UP * 5, { tx = "BOLLA!", c = c })
			local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), pos = lock + UP * 2, color = c, mat = "Glass", transp = 0.55, life = 2.2 })
			local _, list = S.hit(u, lock, 4.5, 8 * k, { knock = 0, up = 45, slow = 2, fx = item.fx, bag = w })
			S.anim(1.2, function(a)
				if bub.Parent then
					local r = 1 + math.min(1, a * 4) * 6
					bub.Size = Vector3.new(r, r, r)
					bub.CFrame = CFrame.new(lock + UP * (2 + a * 7))
				end
			end, function()
				if not bub.Parent then
					return
				end
				local p = bub.Position
				S.remove(bub)
				S.fx("pop", { pos = p, r = 4, c = c })
				S.show("label", p + UP * 2, { tx = "BLOP!", c = WATER })
				S.show("props", p, { c = c, n = 8, mode = "ball", size = 0.4 })
				if not u.alive then
					return
				end
				for i = 1, #list do
					local o = list[i].u
					if o.alive then
						S.hitOne(u, o, 4 * k, { knock = 5, fx = item.fx, bag = w })
					end
				end
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			tank(ps, item, w)
		end,
	}
end
