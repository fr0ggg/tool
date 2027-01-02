-- FREEZER (stella F, colpo): un congelatore a pozzetto bianco scivola fino al nemico e spalanca il
-- coperchio: esce una nebbia gelata e a terra si accende il cerchio azzurro (l'avviso). Poi SLAM!: chi era
-- nel cerchio resta chiuso in un cubo di ghiaccio con l'etichetta "SURGELATO". Dopo un attimo il freezer
-- sputa fuori il cubo con un rutto gelato ("BURP!"): il nemico vola via e il cubo si spacca in cubetti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local ICE = Color3.fromRGB(150, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local white = item.colors[2] or WHITE
			local ice = G.fxColor(item.fx, item.colors[1] or ICE)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			local body = S.part({ size = Vector3.new(4.5, 3, 3), color = white, life = 4.5 })
			local lid = S.part({ size = Vector3.new(4.6, 0.4, 3.1), color = white, life = 4.5 })
			local glow = S.part({ size = Vector3.new(4, 0.2, 2.5), color = ice, neon = true, transp = 0.3, life = 4.5 })
			local from = S.ground(G.pos(u) + S.dir(u, rec.ps.aim) * 3)
			local at, face, ang = from, S.dir(u, rec.ps.aim), 0
			local function put()
				local cf = CFrame.lookAt(at + UP * 1.5, at + UP * 1.5 + face)
				body.CFrame = cf
				glow.CFrame = cf * CFrame.new(0, 1.45, 0)
				-- cardine del coperchio sul lato di dietro: si apre verso il nemico
				lid.CFrame = cf * CFrame.new(0, 1.7, 1.5) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -1.5)
			end
			put()
			S.fx("spawn", { c = ice, pos = from, r = 3 })
			local target
			S.seq({
				-- scivola davanti al nemico (scelto dopo una breve entrata)
				{ 0.25, function()
					local e = S.enemy(u, 50)
					target = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
					face = G.flatDir(from, target)
					local goal = target - face * 3.5
					local start = at
					S.anim(0.4, function(a)
						at = start:Lerp(goal, S.ease.out(a))
						put()
					end)
				end },
				-- si apre: nebbia e avviso
				{ 0.7, function()
					S.anim(0.25, function(a)
						ang = math.rad(110) * a
						put()
					end)
					S.show("smoke", at + UP * 3, { c = ice, n = 6 })
					S.say(body, "FFFSSS...", ice, 0.7)
					S.warn(target, R, 0.75, ice)
				end },
				{ 1.45, function()
					S.anim(0.1, function(a)
						ang = math.rad(110) * (1 - a)
						put()
					end)
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.show("label", at + UP * 5, { tx = "SLAM!", c = white, size = 1.1 })
					S.shake(at, 0.5)
					local _, list = S.hit(u, target, R, 9 * k, { knock = 0, freeze = 1.3, fx = item.fx, bag = rec })
					for i = 1, #list do
						local o = list[i].u
						local cube = S.part({ size = Vector3.new(4, 6, 4), color = ice, mat = "Ice", transp = 0.45, life = 1.6 })
						S.say(cube, "SURGELATO", white, 1.2)
						S.anim(1.2, function()
							if cube.Parent and o.alive then
								cube.CFrame = CFrame.new(G.pos(o))
							end
						end, function()
							if not (cube.Parent and S.alive(rec) and u.alive) then
								S.remove(cube)
								return
							end
							-- il rutto gelato: il cubo vola via e si spacca
							S.say(body, "BURP!", ice, 0.6)
							S.hitOne(u, o, 6 * k, { knock = 55, up = 20, fx = item.fx, bag = rec })
							local p = cube.Position
							S.fx("poof", { c = ice, pos = p, r = 3 })
							for j = 1, 5 do
								local bit = S.part({ size = Vector3.new(0.8, 0.8, 0.8), color = ice, mat = "Ice", transp = 0.3, life = 1 })
								local a2 = j * math.pi * 2 / 5
								S.fly(bit, p, S.ground(p + Vector3.new(math.cos(a2), 0, math.sin(a2)) * 4), 0.5, 3, function()
									S.fade(bit, 0.3)
								end, 2)
							end
							S.remove(cube)
						end)
					end
				end },
				{ 3.6, function()
					for _, p in ipairs({ body, lid, glow }) do
						if p.Parent then
							S.fade(p, 0.5)
						end
					end
				end },
			})
		end,
	}
end
