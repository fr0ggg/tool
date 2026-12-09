-- CONTADINO (stella G, summon): le galline escono dal pollaio come sempre, ma il contadino lancia anche un
-- sacco di mangime che vola sopra il nemico, si rovescia e sparge chicchi gialli tutto attorno a lui
-- ("PI PI PI... A TAVOLA!"). Le galline corrono in cerchio sui chicchi e partono a beccare tutte insieme:
-- "TOC TOC TOC!", tre beccate a raffica e una nuvola di piume. Poco prima della fine il sacco torna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SACK = Color3.fromRGB(190, 160, 110)
	local CORN = Color3.fromRGB(250, 205, 50)
	local FEATHER = Color3.fromRGB(245, 245, 240)

	local function feed(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CORN)
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local R = 4.5
		local A = G.pos(u) + UP * 4
		local sack = S.part({ size = Vector3.new(1.8, 2.4, 1.4), color = SACK, mat = "Fabric", life = 1.6, cf = CFrame.new(A) })
		S.say(sack, "PI PI PI...", c, 0.7)
		S.warn(P, R, 1.3, c)
		S.fly(sack, A, P + UP * 6, 0.5, 4, function()
			if not sack.Parent then
				return
			end
			-- si rovescia e sparge i chicchi
			S.spin(sack, 0.5, 0.25, "x")
			S.show("label", P + UP * 7, { tx = "A TAVOLA!", c = c, size = 1 })
			for i = 1, 10 do
				local a = i * 2.4
				local r = 1 + (i % 4) * 0.9
				local g = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = c, neon = true, life = 2.6 })
				S.fly(g, P + UP * 5, P + Vector3.new(math.cos(a) * r, 0.25, math.sin(a) * r), 0.3, 1)
			end
			S.fade(sack, 0.5)
		end, 1)
		-- le galline accorrono in cerchio
		local birds = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and b.model.Parent and #birds < 6 then
				birds[#birds + 1] = b
			end
		end
		for i = 1, #birds do
			local b = birds[i]
			S.hold(b, 2.2)
			local a = i / #birds * math.pi * 2
			local goal = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.5)
			local from = b.pos
			S.anim(0.6, function(t)
				if b.alive then
					b.pos = S.ground(from:Lerp(goal, S.ease.out(t)))
					b.facing = G.flatDir(b.pos, P)
				end
			end)
		end
		-- tre beccate a raffica
		for n = 0, 2 do
			G.after(1.3 + n * 0.3, function()
				if not S.alive(rec) then
					return
				end
				local src = birds[1] and birds[1].alive and birds[1] or u
				for i = 1, #birds do
					local b = birds[i]
					if b.alive and b.model then
						S.pose(b.model, "Head", CFrame.Angles(math.rad(-55), 0, 0), 0.08)
						G.after(0.15, function()
							if b.model and b.model.Parent then
								S.pose(b.model, "Head", CFrame.new(), 0.08)
							end
						end, "becco")
					end
				end
				S.show("label", P + UP * (4 + n), { tx = (n == 2) and "TOC TOC TOC!" or "TOC!", c = c, size = 0.7 + n * 0.2 })
				S.hit(src, P, R, 4 * k, { knock = (n == 2) and 25 or 3, up = (n == 2) and 15 or 0, fx = item.fx, bag = rec })
				if n == 2 then
					S.show("props", P + UP * 2, { mode = "wedge", c = FEATHER, c2 = item.colors[2] or FEATHER, n = 14, r = 5, size = 0.4 })
					S.say(P + UP * 2, "COCCODE'!", FEATHER, 0.8)
				end
			end, "contadino")
		end
	end

	return {
		onSpawn = function(rec)
			G.after(0.4, function()
				feed(rec)
			end, "contadino")
			G.after(8, function()
				feed(rec)
			end, "contadino")
		end,
	}
end
