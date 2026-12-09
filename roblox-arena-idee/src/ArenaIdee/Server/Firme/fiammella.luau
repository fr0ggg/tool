-- FIAMMELLA (stella J, trasformazione): diventi una fiammella viva come sempre. In piu' una tua scintilla
-- salta in testa al nemico piu' vicino (cerchio arancione): "SEI UNA CANDELA!". Gli resta accesa sul capo
-- come su uno stoppino, la cera bianca gli cola giu' a gocce e lui si accorcia ("MI SCIOLGO!"). Alla fine
-- la fiammella si spegne con un "PUFF!" e un ricciolo di fumo, e la pozza di cera bollente scoppietta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 150, 40)
	local CORE = Color3.fromRGB(255, 235, 120)
	local WAX = Color3.fromRGB(250, 245, 230)

	local function candela(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or FIRE)
		local P = S.ground(G.pos(e))
		local st = { on = false, drips = 0, last = 0 }
		local flame, core, puddle
		S.say(u.model, "SCINTILLA... VAI!", c, 0.7)
		S.warn(P, 4, 0.6, c)
		local spark = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = CORE, neon = true, life = 0.8 })
		S.fly(spark, u.root.Position + UP * 2, P + UP * 4, 0.6, 6, function()
			S.remove(spark)
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SEI UNA CANDELA!", c = c, size = 1.1 })
				local n, list = S.hit(u, P, 4, 4 * k, { knock = 4, burn = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.2)
				end
				flame = S.part({ shape = "Ball", size = Vector3.new(1.2, 2.2, 1.2), color = c, neon = true, transp = 0.2, life = 2.4 })
				core = S.part({ shape = "Ball", size = Vector3.new(0.6, 1, 0.6), color = CORE, neon = true, life = 2.4 })
				puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = item.colors[2] or WAX, life = 3.2,
					cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				st.on = true
				-- la fiamma sta sulla testa, tremola, e la cera cola
				S.loop(function(dt, t)
					if not (st.on and flame.Parent and e.alive) then
						return false
					end
					local head = G.pos(e) + UP * 3.4
					local fl = math.sin(t * 23) * 0.15
					flame.CFrame = CFrame.new(head + UP * (1 + fl)) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.15)
					core.CFrame = CFrame.new(head + UP * (0.8 + fl * 0.5))
					if t - st.last > 0.3 and st.drips < 5 then
						st.last = t
						st.drips = st.drips + 1
						local side = Vector3.new(math.cos(st.drips * 2.1), 0, math.sin(st.drips * 2.1)) * 0.9
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.45), color = WAX, life = 0.7 })
						local top = head - UP * 0.4 + side
						S.anim(0.6, function(a)
							if drop.Parent then
								drop.CFrame = CFrame.new(top - UP * (3.3 * a * a))
							end
						end, function()
							S.remove(drop)
							if puddle and puddle.Parent then
								local s = 1 + st.drips * 1.2
								puddle.Size = Vector3.new(0.15, s, s)
								puddle.CFrame = CFrame.new(S.ground(G.pos(e)) + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end
					return true
				end, 2)
			end },
			{ 1.1, function()
				if e.alive and e.model then
					S.say(e.model, "MI SCIOLGO!", WAX, 0.8)
				end
			end },
			{ 1.6, function()
				if not (u.alive and puddle and puddle.Parent) then
					return
				end
				P = S.ground(puddle.Position)
				S.warn(P, 4.5, 0.6, c)
				S.say(P + UP * 6, "FFF... FFF...", c, 0.5)
			end },
			{ 2.2, function()
				st.on = false
				if flame then
					S.remove(flame)
					S.remove(core)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PUFF!", c = Color3.fromRGB(150, 150, 150), size = 1.2 })
				S.show("smoke", P + UP * 4, { c = Color3.fromRGB(120, 120, 120), n = 6 })
				S.show("sparkle", P + UP * 0.5, { c = c, n = 10 })
				S.hit(u, P, 4.5, 7 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
				if puddle then
					S.fade(puddle, 0.8)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			candela(ps, item)
		end,
	}
end
