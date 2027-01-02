-- GIRASOLE (stella D, arma): le raffiche di semi normali restano. Al 5o colpo e poi ogni 20 accanto a
-- te spunta un girasole vero: lo stelo cresce, la testa gira verso il nemico piu' vicino e sotto di lui
-- compare un cerchio giallo (0,6 s). Poi "TAC TAC TAC!": la testa trema e spara una raffica di semi sul
-- cerchio. Finiti i semi il girasole si piega, russa "ZZZ..." e appassisce fino al prossimo sole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 160, 60)
	local SEED = Color3.fromRGB(70, 50, 35)
	local TURN = CFrame.Angles(0, math.pi / 2, 0)

	local function sprout(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 210, 40))
		local look = S.dir(u, ps.aim)
		local at = S.ground(G.pos(u) + Vector3.new(-look.Z, 0, look.X) * 4)
		local top = at + UP * 4.2
		local stem = S.part({ size = Vector3.new(0.5, 0.2, 0.5), color = GREEN, life = 5 })
		local face = S.part({ size = Vector3.new(0.4, 3.2, 3.2), shape = "Cylinder", color = c, life = 5 })
		local eye = S.part({ size = Vector3.new(0.5, 2, 2), shape = "Cylinder", color = item.colors[2] or SEED, life = 5 })
		local aimDir, droop, shake = look, 0, 0
		local function pose()
			local cf = CFrame.lookAt(top, top + aimDir) * CFrame.Angles(-droop, 0, 0) * TURN
			cf = cf + Vector3.new(0, shake, 0)
			face.CFrame = cf
			eye.CFrame = cf * CFrame.new(0.15, 0, 0)
		end
		S.anim(0.4, function(a)
			if stem.Parent then
				stem.Size = Vector3.new(0.5, 4 * a + 0.2, 0.5)
				stem.CFrame = CFrame.new(at + UP * (2 * a))
				top = at + UP * (4 * a + 0.2)
				pose()
			end
		end)
		S.say(at + UP * 5, "SOLE!", c, 0.7)
		local t = S.enemy(u, 55)
		local tp = S.ground(t and G.pos(t) or S.front(u, 16, ps.aim))
		local r = 3.5
		S.seq({
			{ 0.45, function()
				local from = aimDir
				local to = G.flatDir(top, tp)
				S.anim(0.25, function(a)
					if face.Parent then
						aimDir = from:Lerp(to, a)
						pose()
					end
				end)
				S.warn(tp, r, 0.6, c)
			end },
			{ 1.05, function()
				if not (u.alive and face.Parent) then
					return
				end
				S.show("label", top + UP * 3, { tx = "TAC TAC TAC!", c = c })
				for i = 0, 7 do
					G.after(i * 0.14, function()
						if not (u.alive and face.Parent) then
							return
						end
						shake = (i % 2 == 0) and 0.15 or -0.15
						pose()
						local seed = S.part({ size = Vector3.new(0.35, 0.35, 0.5), shape = "Ball", color = SEED, life = 0.6 })
						local land = tp + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * r
						S.fly(seed, face.Position, land + UP * 0.3, 0.22, 0.5, function()
							S.remove(seed)
						end)
						G.after(0.22, function()
							if u.alive then
								S.hit(u, tp, r, 2 * k, { knock = 8, fx = item.fx, bag = w })
							end
						end, "seme")
					end, "raffica")
				end
			end },
			{ 2.4, function()
				if not face.Parent then
					return
				end
				shake = 0
				S.anim(0.6, function(a)
					if face.Parent then
						droop = a * 1.1
						pose()
					end
				end)
				S.show("glyphs", top + UP * 2, { tx = "Z", c = Color3.new(1, 1, 1), mode = "rise", n = 6 })
				S.say(top + UP * 2, "ZZZ...", Color3.new(1, 1, 1), 1.4)
			end },
			{ 4.2, function()
				for _, p in ipairs({ stem, face, eye }) do
					if p.Parent then
						S.fade(p, 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 20 == 5 then
				sprout(ps, item, w)
			end
		end,
	}
end
