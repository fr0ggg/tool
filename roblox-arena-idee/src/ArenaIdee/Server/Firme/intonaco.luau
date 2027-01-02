-- INTONACO (stella Q, transform): ti spalmi di intonaco e diventi una statua dura come il muro, come sempre.
-- In piu' la tua statua fa il "RINZAFFO!": tira al nemico tre palle di intonaco come un vero muratore
-- (ogni palla ha il suo cerchio), "SPLAC!", e lui si ritrova coperto da una crosta bianca sempre piu'
-- grossa. Poi dal cielo arriva il frattazzo, gli si posa in testa e "SFRIIIII!" lo liscia girando cosi'
-- forte che lui parte come una trottola, tutto confuso, mentre la crosta salta via a pezzetti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLASTER = Color3.fromRGB(238, 234, 222)
	local WOOD = Color3.fromRGB(190, 140, 90)

	local function rinzaffo(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PLASTER
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 150, 155))
		local L = 3.6
		local crust = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cP, mat = "Sand", transp = 0.25, life = L })
		local st = { s = 0.5 }
		S.loop(function()
			if not crust.Parent then
				return false
			end
			if e.alive then
				crust.Size = Vector3.new(st.s, st.s * 1.3, st.s)
				crust.CFrame = CFrame.new(G.pos(e))
			end
			return true
		end, L)
		S.say(u.model, "RINZAFFO!", cP, 0.8)
		for i = 1, 3 do
			S.seq({
				{ 0.15 + (i - 1) * 0.45, function()
					if not (u.alive and u.root and e.alive) then
						return
					end
					local P = S.ground(G.pos(e))
					S.warn(P, 3, 0.6, c)
					local blob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cP, mat = "Sand", life = 1 })
					S.fly(blob, u.root.Position + UP * 2.5, P + UP * 2.5, 0.6, 4, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5.5, { tx = "SPLAC!", c = cP, size = 0.7 + i * 0.1 })
						S.fx("poof", { c = cP, pos = P + UP * 2.5, r = 1.5 })
						S.hit(u, P, 3, 3 * k, { knock = 3, slow = 1.2, fx = item.fx, bag = bag })
						S.anim(0.15, function(a)
							st.s = 1.6 + i * 0.9 * a + (i - 1) * 0.9
						end)
						S.fade(blob, 0.1)
					end)
				end },
			})
		end
		S.seq({
			{ 1.9, function()
				if not (u.alive and e.alive) then
					return
				end
				local P = S.ground(G.pos(e))
				S.warn(P, 3.6, 0.8, c)
				S.say(P + UP * 9, "E ORA SI LISCIA!", WOOD, 0.7)
				local board = S.part({ size = Vector3.new(3.2, 0.3, 2), color = item.colors[2] or WOOD, mat = "Wood", life = 1.8 })
				local grip = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.5, 0.5), color = WOOD, mat = "Wood", life = 1.8 })
				local spin = { a = 0, y = 14 }
				S.loop(function(dt)
					if not board.Parent then
						return false
					end
					local cf = CFrame.new(P + UP * spin.y) * CFrame.Angles(0, spin.a, 0)
					board.CFrame = cf
					grip.CFrame = cf * CFrame.new(0, 0.5, 0)
					return true
				end, 1.8)
				S.anim(0.5, function(a)
					spin.y = 14 - 8.5 * S.ease.out(a)
				end)
				S.seq({
					{ 0.5, function()
						S.show("label", P + UP * 8, { tx = "SFRIIIII!", c = cP, size = 1 })
						S.anim(0.6, function(a)
							spin.a = a * 14
						end)
					end },
					{ 0.8, function()
						if not u.alive then
							return
						end
						local _, list = S.hit(u, P, 3.6, 8 * k, { knock = 24, up = 6, fx = item.fx, bag = bag })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.5)
						end
						S.show("props", P + UP * 3, { mode = "cube", c = cP, n = 10, size = 0.5 })
						S.fade(crust, 0.15)
					end },
					{ 1.2, function()
						S.fade(board, 0.4)
						S.fade(grip, 0.4)
					end },
				})
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				rinzaffo(ps, item)
			end, "intonaco")
		end,
	}
end
