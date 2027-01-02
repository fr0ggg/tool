-- COLOSSEO (stella E, sradicare): accanto a te la terra trema e si solleva un ARCO di pietra antica
-- (due pilastri e un architrave a blocchi). L'arco vola ad arco e atterra in piedi attorno al nemico
-- (cerchio 1 s prima), "TUMM!". Poi i blocchi si staccano uno alla volta: sotto ognuno si allarga
-- la sua ombra scura (0,55 s) e il blocco cade li'. I blocchi restano a terra come macerie: chi ci
-- cammina in mezzo va piano, finche' la polvere non si posa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(215, 200, 170)
	-- i blocchi dell'arco (posizione locale, misura)
	local BLOCKS = {
		{ Vector3.new(-2.6, 1, 0), Vector3.new(1.6, 2, 1.6) }, { Vector3.new(2.6, 1, 0), Vector3.new(1.6, 2, 1.6) },
		{ Vector3.new(-2.6, 3, 0), Vector3.new(1.5, 2, 1.5) }, { Vector3.new(2.6, 3, 0), Vector3.new(1.5, 2, 1.5) },
		{ Vector3.new(-2.6, 5, 0), Vector3.new(1.5, 2, 1.5) }, { Vector3.new(2.6, 5, 0), Vector3.new(1.5, 2, 1.5) },
		{ Vector3.new(-2.2, 6.6, 0), Vector3.new(2.2, 1.2, 1.7) }, { Vector3.new(0, 6.6, 0), Vector3.new(2.2, 1.2, 1.7) },
		{ Vector3.new(2.2, 6.6, 0), Vector3.new(2.2, 1.2, 1.7) },
	}
	local FALL = { 8, 7, 9, 5, 6 } -- l'ordine in cui si staccano

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local stone = item.colors[1] or Color3.fromRGB(190, 180, 160)
			local c = G.fxColor(item.fx, DUST)
			dir = dir or S.dir(u)
			local A = S.ground(G.pos(u) + dir * 5 + Vector3.new(-dir.Z, 0, dir.X) * 3)
			local parts, free = {}, {}
			for i = 1, #BLOCKS do
				parts[i] = S.part({ size = BLOCKS[i][2], color = (i % 2 == 0) and (item.colors[2] or stone) or stone, mat = "Slate", life = 9 })
			end
			local cf = S.face(A - UP * 8, dir)
			S.loop(function()
				if not S.alive(rec) then
					return false
				end
				for i = 1, #parts do
					if not free[i] and parts[i].Parent then
						parts[i].CFrame = cf * CFrame.new(BLOCKS[i][1])
					end
				end
				return true
			end, 9)
			S.fx("uproot", { pos = A, r = 4 })
			S.anim(0.5, function(a)
				cf = S.face(A - UP * 8 * (1 - S.ease.out(a)), dir)
			end)
			local P, target
			S.seq({
				{ 0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					target = S.enemy(u, 50)
					P = target and S.ground(G.pos(target)) or S.ground(G.pos(u) + dir * 16)
					S.warn(P, 5, 1, c)
					S.say(P + UP * 3, "ATTENTO, ARCO!", stone, 0.9)
					local f = G.flatDir(A, P)
					S.anim(0.9, function(a)
						cf = S.face(A:Lerp(P, a) + UP * (10 * 4 * a * (1 - a)), f) * CFrame.Angles(0, a * math.pi * 2, 0)
					end)
				end },
				{ 1.45, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.shake(P, 2)
					S.fx("thud", { pos = P, r = 5 })
					S.show("label", P + UP * 8, { tx = "TUMM!", c = stone, size = 1.3 })
					S.hit(u, P, 5, 6 * k, { knock = 12, fx = item.fx, bag = rec })
				end },
			})
			-- i blocchi cadono uno alla volta, ognuno con la sua ombra
			for n = 1, #FALL do
				G.after(1.8 + (n - 1) * 0.55, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local i = FALL[n]
					local b = parts[i]
					if not b.Parent then
						return
					end
					free[i] = true
					local aimAt = target and target.alive and G.pos(target) or P
					local D = S.ground(Vector3.new(b.Position.X, P.Y, b.Position.Z):Lerp(aimAt, 0.6))
					local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = Color3.new(0, 0, 0), transp = 0.45, cf = CFrame.new(D + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), life = 0.7 })
					S.warn(D, 2.2, 0.55, c)
					S.anim(0.55, function(a)
						if shadow.Parent then
							shadow.Size = Vector3.new(0.1, 0.5 + a * 3.5, 0.5 + a * 3.5)
						end
					end)
					local from = b.Position
					S.fly(b, from, D + UP * 0.6, 0.55, 1.5, function()
						if not b.Parent then
							return
						end
						b.CFrame = CFrame.new(D + UP * 0.6) * CFrame.Angles(math.random() * 0.6, math.random() * 3, 0.3)
						S.fx("poof", { pos = D, r = 2, c = DUST })
						S.hit(u, D, 2.2, 5 * k, { knock = 8, fx = item.fx, bag = rec })
					end)
				end, "colosseo")
			end
			-- macerie: chi ci cammina in mezzo rallenta
			G.after(4.6, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				S.show("smoke", P, { c = DUST, n = 10, dur = 1.5 })
				S.say(P + UP * 3, "MACERIE!", stone, 1)
				S.loop(function(dt, t)
					if not (S.alive(rec) and u.alive) or t > 3.8 then
						for i = 1, #parts do
							S.fade(parts[i], 0.6)
						end
						return false
					end
					local list = S.targets(u.team, P, 5)
					for i = 1, #list do
						S.status(list[i].u, "slow", 0.5, 0.5, u)
					end
					return true
				end, 4)
			end, "colosseo")
		end,
	}
end
