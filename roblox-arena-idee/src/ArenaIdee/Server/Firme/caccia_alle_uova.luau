-- CACCIA ALLE UOVA (stella G, trap): i quattro ovetti si nascondono come sempre. In piu' sotto il nemico
-- compare una grossa X colorata, come sulle mappe del tesoro: "QUI C'E' UN UOVO!". La terra trema e da
-- sotto spunta di colpo un UOVO D'ORO gigante che lo solleva in aria ("TROVATO!"). L'uovo dondola, si
-- crepa e scoppia in una pioggia di ovetti colorati che rimbalzano tutto intorno: "UOVA OVUNQUE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(255, 140, 200), item.colors[2] or Color3.fromRGB(120, 200, 255), item.colors[3] or Color3.fromRGB(170, 255, 90) }
			local gold = G.fxColor(item.fx, GOLD)
			local sz = math.clamp(item.size or 1, 0.6, 1.4)
			S.seq({ { 0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = e and S.ground(G.pos(e)) or S.front(u, 12, rec.ps.aim)
				local R = 3.6
				-- la X della mappa del tesoro (avviso)
				for i = -1, 1, 2 do
					S.part({ size = Vector3.new(1, 0.1, 6), cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, i * math.pi / 4, 0), color = cols[1], neon = true, transp = 0.2, life = 1 })
				end
				S.warn(P, R, 0.8, gold)
				S.say(P + UP * 3, "QUI C'E' UN UOVO!", cols[2], 0.9)
				S.show("props", P + UP * 0.5, { mode = "cube", c = Color3.fromRGB(120, 85, 50), n = 5, size = 0.4 })
				-- l'uovo d'oro con due fasce colorate
				local W, H = 4 * sz, 5.4 * sz
				local egg = S.part({ shape = "Ball", size = Vector3.new(W, H, W), color = gold, mat = "Foil", life = 2.6 })
				local bands = {
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, W * 1.02, W * 1.02), color = cols[2], life = 2.6 }),
					S.part({ shape = "Cylinder", size = Vector3.new(0.3, W * 0.85, W * 0.85), color = cols[3], life = 2.6 }),
				}
				local st = { y = -H, wob = 0 }
				local function put()
					if not egg.Parent then
						return
					end
					local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(0, 0, st.wob)
					egg.CFrame = cf
					bands[1].CFrame = cf * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					bands[2].CFrame = cf * CFrame.new(0, H * 0.22, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				put()
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.22, function(a)
							st.y = -H + (H * 1.05) * S.ease.back(a)
							put()
						end)
						S.shake(P, 0.7)
						S.show("label", P + UP * (H + 2), { tx = "TROVATO!", c = gold, size = 1.2 })
						S.hit(u, P, R, 6 * k, { knock = 6, up = 38, fx = item.fx, bag = rec })
					end },
					-- dondola: avviso dello scoppio
					{ 1.1, function()
						S.warn(P, R + 1.5, 0.7, gold)
						S.anim(0.7, function(a)
							st.wob = math.sin(a * 28) * 0.18 * a
							put()
						end)
						S.say(egg, "CRIC... CRAC...", Color3.new(1, 1, 1), 0.7)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive and egg.Parent) then
							return
						end
						local mid = egg.Position
						S.remove(egg)
						S.remove(bands[1])
						S.remove(bands[2])
						S.fx("poof", { pos = mid, r = 4, c = gold })
						S.show("label", mid + UP * 4, { tx = "UOVA OVUNQUE!", c = cols[1], size = 1.1 })
						S.show("confetti", mid, { c = cols[1], c2 = cols[2], n = 24 })
						S.hit(u, P, R + 1.5, 5 * k, { knock = 28, fx = item.fx, bag = rec })
						-- ovetti che rimbalzano via
						for i = 1, 8 do
							local a = i * math.pi / 4
							local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (5 + math.random() * 3)) + UP * 0.5
							local mini = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.05, 0.8), color = cols[(i % 3) + 1], life = 1.6 })
							S.fly(mini, mid, to, 0.5, 4, function()
								S.fly(mini, to, to + (to - mid) * 0.25, 0.3, 1.2, function()
									S.fade(mini, 0.5)
								end)
							end)
						end
					end },
				})
			end } })
		end,
	}
end
