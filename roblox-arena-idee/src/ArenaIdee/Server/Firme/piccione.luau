-- PICCIONE (stella D): i piccioni volano e bombardano come sempre. Ogni tanto uno si ferma e passeggia
-- avanti e indietro muovendo la testa a scatti ("CRU?"); poi sopra la testa del nemico compare un panino
-- ("IL MIO PANINO!") che vola dritto nel becco del piccione. Arriva lo stormo che tuba "CRU CRU!" e gira
-- sopra il nemico (il cerchio bianco e' l'avviso): piovono ricordini bianchi appiccicosi, SPLAT!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 165)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BREAD = Color3.fromRGB(225, 180, 110)
	local LEAF = Color3.fromRGB(110, 190, 70)

	local function prank(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WHITE)
		S.hold(me, 3.2)
		local home = me.pos or G.pos(me)
		local fwd = G.flatDir(home, G.pos(target))
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		-- 1) passeggia avanti e indietro con la testa a scatti
		S.say(model, "CRU?", GREY, 0.8)
		for i = 0, 5 do
			G.after(i * 0.15, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(0, 0, (i % 2 == 0) and -0.35 or 0.15), 0.05)
				end
			end, "piccione")
		end
		S.anim(0.9, function(a)
			if me.alive and me.pos then
				me.pos = home + side * math.sin(a * math.pi * 2) * 1.5
			end
		end)
		S.seq({
			-- 2) il panino del nemico vola nel becco del piccione
			{ 0.9, function()
				if not (me.alive and target.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.1)
				local over = G.pos(target) + UP * 3.5
				S.say(over, "IL MIO PANINO!", BREAD, 1)
				local bits = {
					S.part({ size = Vector3.new(1.4, 0.35, 1), color = BREAD, life = 1.5 }),
					S.part({ size = Vector3.new(1.5, 0.12, 1.1), color = LEAF, life = 1.5 }),
					S.part({ size = Vector3.new(1.4, 0.35, 1), color = BREAD, life = 1.5 }),
				}
				S.anim(0.5, function(a)
					if not me.alive then
						return
					end
					local p = over:Lerp(G.pos(me) + UP, a) + UP * (2 * a * (1 - a) * 3)
					for j = 1, 3 do
						bits[j].CFrame = CFrame.new(p + UP * ((j - 2) * 0.3))
					end
				end, function()
					for j = 1, 3 do
						S.remove(bits[j])
					end
					if me.alive then
						S.say(model, "GNAM!", GREY, 0.6)
					end
				end)
			end },
			-- 3) lo stormo arriva e gira sopra il nemico (mira bloccata qui)
			{ 1.4, function()
				if not (me.alive and target.alive and S.alive(rec)) then
					return
				end
				local spot = S.ground(G.pos(target))
				local r = 4.5
				S.warn(spot, r, 1.1, c)
				S.say(spot + UP * 9, "CRU CRU!", GREY, 1)
				local flock = {}
				for j = 1, 5 do
					flock[j] = S.part({ size = Vector3.new(0.9, 0.7, 1.3), shape = "Ball", color = (j % 2 == 0) and GREY or item.colors[2] or GREY, life = 2.4 })
				end
				S.anim(1.6, function(a)
					for j = 1, 5 do
						local ang = j * 1.256 + a * 7
						local rr = 3 + (1 - math.min(1, a * 2)) * 10
						local p = spot + UP * (9 + math.sin(a * 12 + j) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr
						local tg = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						if a > 0.8 then
							p = p + tg * (a - 0.8) * 40 + UP * (a - 0.8) * 20
						end
						flock[j].CFrame = CFrame.lookAt(p, p + tg)
					end
				end, function()
					for j = 1, 5 do
						S.remove(flock[j])
					end
				end)
				-- 4) i ricordini bianchi
				G.after(0.8, function()
					for j = 1, 5 do
						local ang = j * 1.256
						local p = spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (j % 2 == 0 and 2.5 or 1)
						local drop = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = WHITE, life = 1 })
						S.fly(drop, p + UP * 8.5, p + UP * 0.2, 0.3, 0, function()
							S.remove(drop)
							S.part({ size = Vector3.new(0.08, 1.3, 1.3), shape = "Cylinder", cf = CFrame.new(p + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = WHITE, life = 2.5 })
						end)
					end
				end, "piccione")
				G.after(1.1, function()
					if not S.alive(rec) then
						return
					end
					local _, list = S.hit(me, spot, r, 7 * k, { knock = 5, fx = item.fx, bag = rec })
					for j = 1, #list do
						S.status(list[j].u, "sticky", 1.5, 1, me)
					end
					S.show("label", spot + UP * 4, { tx = "SPLAT!", c = WHITE })
				end, "piccione")
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return prank(me, t, rec)
				end,
			}
		end,
	}
end
