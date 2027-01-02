-- PREMIO (stella G, lancio): la medaglia-boomerang parte come sempre. In piu' sopra il nemico compare la
-- RUOTA DEI PREMI che gira ticchettando ("TIC TIC TIC..."). Quando si ferma, sotto di lui si accende il
-- cerchio e arriva il premio estratto: una MEDAGLIA gigante che gli cade in testa, una COPPA che lo
-- tappa e lo stordisce, oppure i PREMI DI CONSOLAZIONE, tre monete d'oro una dopo l'altra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local PINK = Color3.fromRGB(255, 110, 170)
	local NAMES = { "MEDAGLIA!", "COPPA!", "CONSOLAZIONE!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
			local red = item.colors[2] or Color3.fromRGB(220, 40, 40)
			local cols = { gold, SILVER, PINK }
			local pick = math.random(1, 3)
			local e, C, d
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.1, 0.1), color = red, life = 3 })
			local spokes = {}
			for i = 1, 3 do
				spokes[i] = S.part({ size = Vector3.new(0.2, 2.6, 1.3), color = cols[i], neon = true, life = 3 })
			end
			local pointer = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1, 1), color = SILVER, life = 3 })
			local ang, scale = 0, 0
			S.loop(function()
				if not (disc.Parent and C) then
					return disc.Parent ~= nil
				end
				local F = CFrame.lookAt(C, C + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(ang, 0, 0)
				disc.Size = Vector3.new(0.4, 6.4 * scale + 0.1, 6.4 * scale + 0.1)
				disc.CFrame = F
				for i = 1, 3 do
					spokes[i].Size = Vector3.new(0.2, 2.6 * scale + 0.05, 1.3 * scale + 0.05)
					spokes[i].CFrame = F * CFrame.Angles((i - 1) * math.pi * 2 / 3, 0, 0) * CFrame.new(0.3, 1.5 * scale, 0)
				end
				pointer.CFrame = CFrame.lookAt(C + UP * (3.7 * scale), C + UP * (3.7 * scale) + d) * CFrame.Angles(math.pi, 0, 0)
				return true
			end, 3.1)
			S.seq({
				{ 0.25, function()
					e = G.nearestEnemy(u.team, G.pos(u), 55)
					local P = e and S.ground(G.pos(e)) or S.front(u, 15, rec.ps.aim)
					d = G.flatDir(P, G.pos(u))
					C = P + UP * 9
					S.say(C + UP * 4, "TIC TIC TIC...", gold, 1.2)
					S.anim(0.3, function(a)
						scale = S.ease.back(a)
					end)
					-- gira e rallenta fino a fermarsi sul premio estratto (raggio in alto)
					local final = math.pi * 2 * 4 - (pick - 1) * math.pi * 2 / 3
					S.anim(1.3, function(a)
						ang = final * S.ease.out(a)
					end)
				end },
				{ 1.55, function()
					if not (u.alive and C) then
						return
					end
					local P = (e and e.alive) and S.ground(G.pos(e)) or S.ground(C)
					C = P + UP * 9
					S.show("label", C + UP * 5, { tx = NAMES[pick], c = cols[pick], size = 1.2 })
					S.warn(P, 4.5, 0.8, cols[pick])
					local function drop(obj, at, dmg, opts, word)
						S.fly(obj, C, P + UP * 0.5, 0.3, 1, function()
							if not (u.alive and S.alive(rec)) then
								S.remove(obj)
								return
							end
							S.show("label", P + UP * 5, { tx = word, c = cols[pick] })
							S.fx("pop", { c = cols[pick], pos = P + UP, r = 3 })
							S.hit(u, P, 4.5, dmg, opts)
							S.fade(obj, 0.6)
						end, 2)
					end
					if pick == 1 then
						G.after(0.5, function()
							local m = S.prop("sports", "medal", { gold, red }, 3)
							drop(m, P, 9 * k, { knock = 30, fx = item.fx, bag = rec }, "DONG!")
						end, "premio")
					elseif pick == 2 then
						G.after(0.5, function()
							local m = S.prop("sports", "trophy", { gold, SILVER }, 5)
							drop(m, P, 6 * k, { knock = 5, stun = 1, fx = item.fx, bag = rec }, "TAPPATO!")
						end, "premio")
					else
						for i = 1, 3 do
							G.after(0.4 + i * 0.15, function()
								local coin = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = gold, mat = "Metal", life = 2 })
								drop(coin, P, 3.5 * k, { knock = 8, fx = item.fx, bag = rec }, "+1")
							end, "premio")
						end
					end
					S.show("confetti", C, { c = gold, c2 = cols[pick], n = 14 })
					S.anim(0.6, function(a)
						scale = 1 - a
					end)
				end },
			})
		end,
	}
end
