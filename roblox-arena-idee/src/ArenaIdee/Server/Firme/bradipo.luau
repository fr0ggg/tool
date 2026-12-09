-- BRADIPO (stella D, potere): l'aura lenta normale resta. In piu' sopra di te spunta un ramo con un
-- bradipo appeso a testa in giu'. Il bradipo allunga il braccio piano piano verso il nemico ("ciaaao...")
-- e gli fa una carezza con l'unghia (cerchio d'avviso): lui si addormenta di colpo, "Zzz". Poi il ramo si
-- spezza, "CRACK!", e il bradipo cade sul nemico piu' vicino (cerchio d'avviso): "TUM!", e russa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 75, 45)
	local CLAW = Color3.fromRGB(235, 225, 200)
	local DREAM = Color3.fromRGB(170, 160, 255)

	local function nap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, DREAM)
		local fur = item.colors[1] or Color3.fromRGB(130, 95, 60)
		local dir = S.dir(u, ps.aim)
		local hang = G.pos(u) + dir * 4 + UP * 9
		local branch = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.8, 0.8), cf = S.face(hang + UP * 0.5, dir) * CFrame.Angles(0, math.pi / 2, 0), color = WOOD, mat = "Wood", life = 6 })
		local sloth = S.model(item, { height = 2.2 })
		S.place(sloth, S.face(hang, dir) * CFrame.Angles(0, 0, math.pi))
		S.remove(sloth, 6)
		S.say(sloth, "ciaaaao...", fur, 1.6)
		local arm = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = fur, mat = "Fabric", life = 2.2 })
		local claw = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.5, 0.8), color = CLAW, life = 2.2 })
		local target = S.enemy(u, 28)
		local lock = target and S.ground(G.pos(target)) or S.ground(hang + dir * 10)
		local from = hang - UP * 1.5
		-- il braccio si allunga lentissimo (si ferma sulla mira bloccata)
		S.anim(1.7, function(a)
			if not arm.Parent then
				return
			end
			local tip = from:Lerp(lock + UP * 2, S.ease.inOut(a))
			local len = math.max(0.1, (tip - from).Magnitude)
			arm.Size = Vector3.new(0.35, 0.35, len)
			arm.CFrame = CFrame.lookAt((from + tip) / 2, tip)
			claw.CFrame = CFrame.lookAt(tip, tip + (tip - from).Unit) * CFrame.Angles(math.sin(a * 20) * 0.3, 0, 0)
		end)
		local fallAt = nil
		S.seq({
			{ 1.0, function()
				S.warn(lock, 3.5, 0.7, c)
			end },
			-- la carezza: si addormenta
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.say(lock + UP * 4, "carezza...", c, 0.8)
				local n, list = S.hit(u, lock, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1.8, 1, u)
					S.show("glyphs", list[i].u, { tx = "Zzz", c = c, mode = "rise", n = 4, dur = 1.6 })
				end
				S.fade(arm, 0.3)
				S.fade(claw, 0.3)
			end },
			-- CRACK: il ramo si spezza, avviso dove cade
			{ 2.3, function()
				if not (u.alive and sloth.Parent) then
					return
				end
				S.say(branch, "CRACK!", WOOD, 0.7)
				S.anim(0.4, function(a)
					if branch.Parent then
						branch.CFrame = S.face(hang + UP * 0.5, dir) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, a * 0.8)
					end
				end)
				local t2 = S.enemy(u, 28)
				fallAt = t2 and S.ground(G.pos(t2)) or lock
				S.warn(fallAt, 4.5, 0.7, WOOD)
			end },
			{ 2.5, function()
				if not (u.alive and sloth.Parent and fallAt) then
					return
				end
				S.fly(sloth, hang, fallAt + UP * 0.2, 0.5, 1.5, function()
					if not (u.alive and sloth.Parent) then
						return
					end
					S.place(sloth, S.face(fallAt, dir) * CFrame.Angles(0, 0, math.pi / 2))
					S.fx("thud", { pos = fallAt, r = 4.5 })
					S.shake(fallAt, 1.5)
					S.show("label", fallAt + UP * 3, { tx = "TUM!", c = fur })
					S.hit(u, fallAt, 4.5, 8 * k, { knock = 20, fx = item.fx, bag = bag })
					S.show("glyphs", sloth, { tx = "ZZZ", c = c, mode = "rise", n = 5, dur = 2 })
					S.say(sloth, "RONF... RONF...", c, 1.8)
					G.after(2.2, function()
						if sloth.Parent then
							S.fade(sloth, 0.6)
						end
					end, "bradipo dorme")
				end, 1)
				if branch.Parent then
					S.fade(branch, 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			nap(ps, item)
		end,
	}
end
