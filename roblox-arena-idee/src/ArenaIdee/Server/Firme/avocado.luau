-- AVOCADO (stella E, bomba): lanci l'avocado a parabola (cerchio verde dove cade). All'impatto
-- "CRAC!" si apre in due meta' come un guscio: la polpa si spiaccica e diventa una pozza di salsa
-- verde (chi ci resta dentro arranca e scivola qua e la'), mentre il grosso nocciolo marrone schizza
-- fuori e rotola come una boccia verso il nemico piu' vicino (cerchio dove si fermera'): "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(50, 90, 35)
	local PULP = Color3.fromRGB(190, 220, 90)
	local PIT = Color3.fromRGB(120, 75, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or PULP)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local R = ((item.p and item.p.radius) or 9) * 0.65 * sz
			local avo = S.model(item, { height = 1.8 * sz })
			S.remove(avo, 3)
			local hand = G.pos(u) + UP * 2
			S.place(avo, CFrame.new(hand))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and avo.Parent) then
					return
				end
				local t = S.enemy(u, 40)
				local at = S.ground(t and G.pos(t) or (G.pos(u) + (dir or S.dir(u)) * 14))
				S.warn(at, R, 0.7, c)
				S.fly(avo, hand, at + UP, 0.7, 7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.remove(avo)
					-- si apre in due meta'
					S.show("label", at + UP * 4, { tx = "CRAC!", c = item.colors[1] or SKIN })
					local side = Vector3.new(-(dir or S.dir(u)).Z, 0, (dir or S.dir(u)).X)
					for i = -1, 1, 2 do
						local half = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.1, 2.2) * sz, color = item.colors[1] or SKIN, life = 3 })
						S.fly(half, at + UP, at + side * i * 2.5 + UP * 0.4, 0.4, 2, function()
							S.fade(half, 2)
						end)
					end
					S.hit(u, at, R * 0.6, 7 * k, { knock = 20, fx = item.fx, bag = rec })
					S.show("props", at + UP, { mode = "ball", c = c, n = 10, r = R, size = 0.5 })
					-- la pozza di salsa verde
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2, R * 2), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.15, life = 5 })
					local tick = 0
					S.loop(function(dt, tt)
						if tt > 4.2 or not (S.alive(rec) and u.alive) then
							if pool.Parent then
								S.fade(pool, 0.6)
							end
							return false
						end
						tick = tick + dt
						-- la pozza si vede da subito: il primo "scivolone" dopo 0,6 s
						if tick >= 0.7 then
							tick = 0
							local list = S.targets(u.team, at, R)
							for i = 1, #list do
								local o = list[i].u
								S.status(o, "slow", 0.9, 1, u)
								local a = math.random() * math.pi * 2
								G.pull(o, Vector3.new(math.cos(a), 0, math.sin(a)) * 2.5)
							end
							if #list > 0 then
								S.show("label", at + UP * 3, { tx = "SCIVOLA!", c = c, size = 0.7 })
							end
						end
						return true
					end, 5)
					-- il nocciolo rotola come una boccia
					local pit = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * sz, cf = CFrame.new(at + UP), color = PIT, mat = "Wood", life = 4 })
					local e = G.nearestEnemy(u.team, at, 25)
					local stop = S.ground(e and G.pos(e) or (at + G.flatDir(G.pos(u), at) * 8))
					S.warn(stop, 2.5, 0.8, PIT)
					S.say(pit, "ROTOLO!", PIT, 0.7)
					G.after(0.3, function()
						if not pit.Parent then
							return
						end
						S.fly(pit, at + UP * 0.7, stop + UP * 0.7, 0.5, 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", stop + UP * 3.5, { tx = "TOC!", c = PIT })
							S.hit(u, stop, 2.5, 6 * k, { knock = 40, stun = 0.4, fx = item.fx, bag = rec })
							S.fade(pit, 1)
						end, 3)
					end, "avocado")
				end, 2)
			end, "avocado")
		end,
	}
end
