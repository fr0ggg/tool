-- GUFO (stella D, creatura): il gufo caccia come sempre. Ogni tanto vola a posarsi sulla tua spalla e
-- fa la ronda: due grandi occhi gialli gli girano tutto attorno alla testa ("UH-UH?"), a 360 gradi,
-- mentre a terra si allarga il cerchio di guardia attorno a te. Chi c'e' dentro viene notato: sotto di
-- lui si accende un cerchio scuro e il gufo plana a beccarlo ("TOC!"), gli porta via il cappello e lo
-- lascia cadere lontano ridacchiando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(255, 215, 40)
	local HAT = Color3.fromRGB(70, 50, 120)

	local function perch(o)
		local right = o.root and o.root.CFrame.RightVector or Vector3.new(1, 0, 0)
		return G.pos(o) + right * 1.6 + UP * 2.5
	end

	local function watch(me, t, rec)
		local o = S.owner(rec)
		if not (me.model and o and o.alive and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(90, 60, 140))
		local guard = 18 * math.clamp(item.size or 1, 0.8, 1.4)
		print("GUFODBG start")
		S.hold(me, 2.4)
		-- 1) si posa sulla spalla
		local from = me.pos
		S.pose(me.model, "WingL", CFrame.Angles(0, 0, -0.8), 0.15)
		S.pose(me.model, "WingR", CFrame.Angles(0, 0, 0.8), 0.15)
		-- 2) la ronda: gli occhi girano a 360 gradi
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = EYE, neon = true, life = 1.4 })
		end
		S.say(me.model, "UH-UH?", EYE, 1)
		S.show("ring", G.pos(o), { c = c, r = guard, n = 1 })
		S.anim(1, function(a)
			if not (o.alive and me.model and me.model.Parent) then
				return
			end
			me.pos = from:Lerp(perch(o), S.ease.out(math.min(1, a * 3)))
			local head = S.cf(me.model).Position + UP * (S.height(me.model) * 0.4 + 0.4)
			for i = 1, 2 do
				local ang = a * math.pi * 2 + (i == 1 and -0.35 or 0.35)
				eyes[i].CFrame = CFrame.new(head + Vector3.new(math.sin(ang), 0, math.cos(ang)) * 0.8)
			end
		end, function()
			S.remove(eyes[1])
			S.remove(eyes[2])
			S.pose(me.model, "WingL", CFrame.new(), 0.1)
			S.pose(me.model, "WingR", CFrame.new(), 0.1)
			if not (me.alive and o.alive and S.alive(rec)) then
				return
			end
			print("GUFODBG stage3")
			-- 3) chi e' nel cerchio di guardia viene notato
			local e = G.nearestEnemy(o.team, G.pos(o), guard) or (t.alive and t)
			if not e then
				return
			end
			local spot = S.ground(G.pos(e))
			print("GUFODBG spot")
			S.warn(spot, 3.5, 0.6, c)
			S.show("label", spot + UP * 5, { tx = "!", c = EYE })
			local start = me.pos
			S.seq({
				{ 0.35, function()
					if not me.alive then
						return
					end
					S.anim(0.25, function(a)
						me.pos = start:Lerp(spot + UP * 1.5, a * a)
					end, function()
						if not me.alive then
							return
						end
						S.show("label", spot + UP * 4, { tx = "TOC!", c = Color3.new(1, 1, 1) })
						print("GUFODBG", S.hit(me, spot, 3.5, 7 * k, { knock = 25, fx = item.fx, bag = rec }), (G.pos(e) - spot).Magnitude, e == t, e.isPlayer)
						S.status(e, "confuse", 1.2, 1, me)
						-- il cappello rubato vola via
						local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.6, 1.6), color = HAT, life = 2 })
						local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.6, 2.6), color = HAT, life = 2 })
						local away = S.ground(spot + G.flatDir(G.pos(o), spot) * 14) + UP * 0.5
						S.anim(0.9, function(a)
							local p = (spot + UP * 4):Lerp(away, a) + UP * (5 * math.sin(a * math.pi))
							local cf = CFrame.new(p) * CFrame.Angles(a * 6, 0, math.pi / 2)
							if hat.Parent then
								hat.CFrame = cf
								brim.CFrame = cf * CFrame.new(-0.6, 0, 0)
							end
						end, function()
							S.say(away + UP * 2, "IH IH IH!", EYE, 0.7)
							S.fade(hat, 0.5)
							S.fade(brim, 0.5)
						end)
					end)
				end },
			})
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return watch(me, t, rec)
				end,
			}
		end,
	}
end
