-- SATELLITE (stella F, colpo dal cielo): il satellite compare in alto sopra il nemico e apre i pannelli
-- solari. A terra quattro angoli luminosi lo inquadrano come un mirino e si stringono su di lui ("BIP...
-- BIP..."). Quando si fermano e diventano rossi e' l'avviso: "INQUADRATO DALLO SPAZIO!". Giu' cade un raggio
-- rovente e a terra resta un cerchio bruciato che scotta ancora per un attimo. Poi il satellite
-- richiude i pannelli e se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(90, 230, 255)
	local RED = Color3.fromRGB(255, 60, 50)
	local PANEL = Color3.fromRGB(40, 70, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 150, 50))
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 5 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local function target()
					if e and e.alive then
						return S.ground(G.pos(e))
					end
					return S.ground(spot or S.front(u, 16))
				end
				local at = target()
				local sky = at + UP * 28
				local sat = S.model(item, { height = 3.5 })
				S.remove(sat, 4)
				local panels = {}
				for s = -1, 1, 2 do
					panels[#panels + 1] = { s = s, p = S.part({ size = Vector3.new(0.1, 1.6, 1.6), color = PANEL, mat = "Glass", life = 4 }) }
				end
				local open, spinA = 0, 0
				local leaving = false
				S.anim(0.5, function(a)
					open = S.ease.back(a)
				end)
				S.loop(function(dt, tt)
					if leaving or tt > 3.6 or not sat.Parent then
						return false
					end
					spinA = spinA + dt * 0.8
					local cf = CFrame.new(sky) * CFrame.Angles(0, spinA, 0)
					S.place(sat, cf)
					for i = 1, #panels do
						local pp = panels[i]
						if pp.p.Parent then
							pp.p.Size = Vector3.new(0.1, 1.6, 0.2 + 4.5 * math.max(0, open))
							pp.p.CFrame = cf * CFrame.new(pp.s * (1.8 + 2.2 * open), 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
					return true
				end, 3.8)
				-- il mirino a quattro angoli (due bastoncini ciascuno) che si stringe
				local corners = {}
				for i = 1, 4 do
					corners[i] = {
						S.part({ size = Vector3.new(2, 0.12, 0.35), color = CYAN, neon = true, life = 2.4 }),
						S.part({ size = Vector3.new(0.35, 0.12, 2), color = CYAN, neon = true, life = 2.4 }),
					}
				end
				local function draw(center, half)
					for i = 1, 4 do
						local sx = (i == 1 or i == 4) and 1 or -1
						local sz2 = (i <= 2) and 1 or -1
						local p = center + Vector3.new(sx * half, 0.12, sz2 * half)
						local a, b = corners[i][1], corners[i][2]
						if a.Parent then
							a.CFrame = CFrame.new(p - Vector3.new(sx, 0, 0))
							b.CFrame = CFrame.new(p - Vector3.new(0, 0, sz2))
						end
					end
				end
				local lock
				S.anim(0.9, function(a)
					if not lock then
						at = target()
						draw(at, 12 - (12 - R) * S.ease.out(a))
					end
				end)
				S.say(at + UP * 4, "BIP... BIP...", CYAN, 0.8)
				S.seq({
					{ 0.9, function()
						if not S.alive(rec) then
							return
						end
						lock = target()
						at = lock
						draw(lock, R)
						for i = 1, 4 do
							corners[i][1].Color = RED
							corners[i][2].Color = RED
						end
						S.say(lock + UP * 4, "INQUADRATO DALLO SPAZIO!", RED, 0.7)
						S.warn(lock, R, 0.75, RED)
					end },
					{ 1.65, function()
						for i = 1, 4 do
							S.remove(corners[i][1])
							S.remove(corners[i][2])
						end
						if not (lock and S.alive(rec) and u.alive) then
							return
						end
						local beam = S.part({ shape = "Cylinder", size = Vector3.new(28, R * 1.4, R * 1.4), cf = CFrame.new(lock + UP * 14) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 0.8 })
						S.fade(beam, 0.7)
						S.fx("bolt", { big = true, c = c, from = sky, to = lock })
						S.show("label", lock + UP * 6, { tx = "ZAAAP!", c = c })
						S.shake(lock, 2)
						S.hit(u, lock, R, 16 * k, { knock = 40, up = 20, fx = item.fx, bag = rec })
						-- il cerchio bruciato: scotta ancora un momento (si vede da prima)
						local scorch = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), cf = CFrame.new(lock + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(40, 25, 20), life = 2.4 })
						S.show("smoke", lock, { c = Color3.fromRGB(80, 80, 80), n = 5 })
						G.after(0.7, function()
							if S.alive(rec) and u.alive then
								S.hit(u, lock, R, 3 * k, { knock = 10, burn = 1.5, fx = item.fx, bag = rec })
							end
							S.fade(scorch, 1)
						end, "satellite")
					end },
					{ 2.6, function()
						S.anim(0.4, function(a)
							open = 1 - a
						end, function()
							leaving = true
							for i = 1, #panels do
								S.remove(panels[i].p)
							end
							if sat.Parent then
								S.fly(sat, S.cf(sat).Position, sky + UP * 40, 0.6, 0, function()
									S.remove(sat)
								end)
							end
						end)
					end },
				})
			end, "satellite")
		end,
	}
end
