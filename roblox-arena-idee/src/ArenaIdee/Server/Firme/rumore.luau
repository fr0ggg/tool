-- RUMORE (stella G, potere): il baccano normale resta. In piu' accanto a te sbuca una cassa gigante che pompa
-- sempre piu' forte: la barra dei DECIBEL si riempie e il cono trema. Al massimo la cassa sputa tre cose
-- rumorosissime sui cerchi attorno al nemico: un coperchio ("CLANG!"), un campanaccio ("DLON!") e una
-- trombetta ("PEEE!"). Ognuna atterra con un'onda di suono che stordisce e spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 60)
	local METAL = Color3.fromRGB(190, 195, 205)
	local BRONZE = Color3.fromRGB(190, 130, 60)
	local HORN = Color3.fromRGB(255, 210, 50)

	local function racket(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local dir = foe and G.flatDir(me, G.pos(foe)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = me - side * 3.2
		local box = S.part({ size = Vector3.new(3, 4.4, 2.6), cf = S.face(base + UP * 2.2, dir), color = item.colors[1] or Color3.fromRGB(30, 30, 35), life = 3.2 })
		local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2), color = Color3.fromRGB(70, 70, 75), life = 3.2 })
		local tweet = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.9, 0.9), color = c, neon = true, life = 3.2 })
		local pump = 0.2
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local cf = S.cf(box)
			local s = 1 + math.abs(math.sin(t * (8 + pump * 20))) * pump * 0.35
			cone.Size = Vector3.new(0.4, 2.2 * s, 2.2 * s)
			cone.CFrame = cf * CFrame.new(0, -0.6, -1.35 - pump * 0.2 * s) * CFrame.Angles(0, math.rad(90), 0)
			tweet.CFrame = cf * CFrame.new(0, 1.4, -1.35) * CFrame.Angles(0, math.rad(90), 0)
			return t < 3.1
		end, 3.2)
		S.fx("spawn", { c = c, pos = base, r = 3 })
		S.show("meter", box, { tx = "DECIBEL", c = c, dur = 0.8 })
		S.anim(0.8, function(a)
			pump = 0.2 + a * 0.8
		end)
		-- tre oggetti rumorosi, tre cerchi attorno al nemico (mira bloccata subito)
		local P = foe and foe.alive and S.ground(G.pos(foe)) or S.ground(me + dir * 14)
		local things = {
			{ off = Vector3.new(0, 0, 0), word = "CLANG!", col = METAL, size = Vector3.new(0.3, 2.2, 2.2), shape = "Cylinder", mat = "Metal" },
			{ off = side * 2.6 + dir * 1.2, word = "DLON!", col = BRONZE, size = Vector3.new(1.4, 1.8, 1.4), mat = "Metal" },
			{ off = -side * 2.6 + dir * 1.2, word = "PEEE!", col = HORN, size = Vector3.new(2.2, 0.7, 0.7), shape = "Cylinder", mat = "Metal" },
		}
		local mouth = base + UP * 3 + dir * 1.4
		for i = 1, #things do
			local th = things[i]
			local spot = S.ground(P + th.off)
			S.seq({
				{ 0.2 + (i - 1) * 0.25, function()
					S.warn(spot, 3, 0.75 + 0.05, c)
				end },
				{ 0.35 + (i - 1) * 0.25, function()
					if not (u.alive and box.Parent) then
						return
					end
					local obj = S.part({ size = th.size, shape = th.shape, color = th.col, mat = th.mat, life = 1.5 })
					S.show("ring", mouth, { c = c, n = 1 })
					S.fly(obj, mouth, spot + UP * 0.6, 0.65, 6, function()
						S.remove(obj, 0.3)
						if not u.alive then
							return
						end
						S.show("label", spot + UP * 3, { tx = th.word, c = th.col, size = 1 })
						S.show("ring", spot + UP * 0.5, { c = c, n = 2, r = 4 })
						S.hit(u, spot, 3, 5 * k, { knock = 14, stun = 0.35, fx = item.fx, bag = bag })
					end, 2)
				end },
			})
		end
		S.seq({ { 2.4, function()
			if box.Parent then
				S.say(box, "...SILENZIO.", Color3.new(1, 1, 1), 0.7)
				S.fade(box, 0.6)
				S.fade(cone, 0.6)
				S.fade(tweet, 0.6)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			racket(ps, item)
		end,
	}
end
