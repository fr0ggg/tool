-- TROMBETTA (stella L, strike): l'onda di rumore che stordisce resta. In piu' parte la SFIDA DI TROMBETTE:
-- davanti al nemico spunta una trombettina grigia tutta sua che fa un timido "pi'...". La tua trombetta
-- gigante risponde "PE!", la piccola ci riprova "pi'?", la tua "RE!" e la campana si allarga sempre di piu'
-- (il cerchio e' l'avviso). Alla terza: "PEREPEPEEE!", un muro di note che spazza via il nemico insieme
-- alla trombettina sconfitta. "HO VINTO IO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 60, 170)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local GREY = Color3.fromRGB(150, 150, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or FUCHSIA
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cF)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local side0 = G.flatDir(G.pos(u), P)
				if side0.Magnitude < 0.1 then
					side0 = dir
				end
				local O = S.ground(G.pos(u)) + Vector3.new(-side0.Z, 0, side0.X) * 2.5 + UP * 3.5
				local D = ((P + UP * 2) - O).Unit
				local hcf = CFrame.lookAt(O, O + D) * CFrame.Angles(0, math.pi / 2, 0)
				local L = 2.6
				S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.5, 0.5), color = cY, life = L, cf = hcf * CFrame.new(-1.6, 0, 0) })
				S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.8, 0.8), color = cF, life = L, cf = hcf })
				local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.6, 1.6), color = cY, life = L, cf = hcf * CFrame.new(1.5, 0, 0) })
				-- la trombettina grigia dell'avversario, puntata verso di te
				local Q = P - side0 * 2.4 + UP * 2.2
				local qcf = CFrame.lookAt(Q, Q - side0) * CFrame.Angles(0, math.pi / 2, 0)
				local tiny = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 0.25, 0.25), color = GREY, life = L, cf = qcf })
				local tBell = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.55, 0.55), color = GREY, life = L, cf = qcf * CFrame.new(0.6, 0, 0) })
				local function toot(scale, txt, last)
					if not bell.Parent then
						return
					end
					S.anim(0.18, function(a)
						local s = 1.6 * scale * (1 + 0.25 * math.sin(a * math.pi))
						bell.Size = Vector3.new(0.5 + scale * 0.2, s, s)
						bell.CFrame = hcf * CFrame.new(1.5 + scale * 0.1, 0, 0)
					end)
					S.say(bell, txt, cF, last and 0.8 or 0.4)
					S.show("ring", O + D * 2, { c = cY, r = 1.5 * scale, dur = 0.3 })
					S.show("glyphs", O + D * 2, { tx = "♪♫", c = cF, n = last and 10 or 3, mode = "burst" })
				end
				local function peep(txt)
					if not tBell.Parent then
						return
					end
					S.say(tBell, txt, GREY, 0.35)
					S.show("ring", Q - side0 * 0.6, { c = GREY, r = 0.5, dur = 0.25 })
					-- trema di paura
					S.anim(0.3, function(a)
						if tiny.Parent then
							local j = CFrame.new(0, math.sin(a * 40) * 0.08, 0)
							tiny.CFrame = qcf * j
							tBell.CFrame = qcf * j * CFrame.new(0.6, 0, 0)
						end
					end)
				end
				S.warn(P, 4.5, 1.5, c)
				S.seq({
					{ 0.1, function()
						peep("pi'...")
					end },
					{ 0.45, function()
						toot(1.4, "PE!")
					end },
					{ 0.8, function()
						peep("pi'?")
					end },
					{ 1.05, function()
						toot(2, "RE!")
					end },
					{ 1.3, function()
						peep("...")
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						toot(2.8, "PEREPEPEEE!", true)
						S.fx("cone", { c = cY, dir = D, from = O + D * 2, range = (P - O).Magnitude + 3 })
						S.show("label", P + UP * 7, { tx = "PEREPEPEEE!", c = cF, size = 1.4 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 12 * k, { knock = 26, stun = 0.8, fx = item.fx, bag = rec })
						-- la trombettina vola via sconfitta
						local far = Q + side0 * 14 + UP * 6
						if tiny.Parent then
							S.fly(tiny, Q, far, 0.6, 3)
							S.fly(tBell, Q, far, 0.6, 3)
							S.spin(tiny, 3, 0.6)
							S.fade(tiny, 0.6)
							S.fade(tBell, 0.6)
						end
					end },
					{ 1.95, function()
						if bell.Parent then
							S.say(bell, "HO VINTO IO!", cY, 0.6)
							S.show("confetti", O + D * 2, { c = cF, c2 = cY, n = 10 })
						end
					end },
					{ 2.3, function()
						S.fade(bell, 0.3)
					end },
				})
			end, "trombetta")
		end,
	}
end
