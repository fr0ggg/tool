-- CASERMA DEI POMPIERI (stella H, summon): i pompieri spazzano tutto con le manichette come sempre, ma ogni
-- tanto suonano la campanella ("DLIN DLIN! ARCO D'ACQUA!"): corrono ai due lati del nemico e alzano le lance
-- verso il cielo, come per la festa d'onore. I due getti salgono, si incrociano proprio sopra di lui e formano
-- un ARCO d'acqua (il cerchio avvisa)... finche' la pressione e' troppa e l'arco gli crolla addosso: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 35)
	local WATER = Color3.fromRGB(90, 170, 255)
	local FOAM = Color3.fromRGB(230, 245, 255)
	local NB = 7

	local function arch(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP).Unit
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or RED
		local cW = G.fxColor(item.fx, WATER)
		local crew = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and #crew < 2 then
				crew[#crew + 1] = b
			end
		end
		if #crew == 0 then
			return
		end
		local feet = {}
		for i = 1, 2 do
			feet[i] = S.ground(P + side * ((i == 1) and (R + 2) or -(R + 2)))
		end
		for i = 1, #crew do
			local b = crew[i]
			S.hold(b, 2.6)
			local from = b.pos
			S.anim(0.4, function(a)
				if b.alive then
					b.pos = S.ground(from:Lerp(feet[i], S.ease.out(a)))
					b.facing = G.flatDir(b.pos, P)
				end
			end)
			S.pose(b.model, "ArmL", CFrame.Angles(math.rad(-130), 0, 0), 0.3)
			S.pose(b.model, "ArmR", CFrame.Angles(math.rad(-130), 0, 0), 0.3)
		end
		S.say(crew[1].model, "DLIN DLIN! ARCO D'ACQUA!", c1, 0.9)
		-- le gocce dei due getti: grow = quanto e' salito il getto, drop = crollo (0..1)
		local balls = {}
		for i = 1, 2 do
			balls[i] = {}
			for j = 1, NB do
				balls[i][j] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (j % 2 == 0) and FOAM or cW, transp = 0.2, life = 2.7 })
			end
		end
		local top = P + UP * 10
		local st = { grow = 0, drop = 0, wob = 0 }
		local function arcPos(i, s)
			local A = feet[i] + UP * 2.5
			return A:Lerp(top, s) + UP * (4 * s * (1 - s) * 3)
		end
		S.loop(function(dt, t)
			if not balls[1][1].Parent then
				return false
			end
			for i = 1, 2 do
				for j = 1, NB do
					local s = (j / NB) * st.grow
					local p = arcPos(i, s) + UP * math.sin(t * 30 + j) * 0.15 * st.wob
					local fall = S.ground(P + side * ((i == 1) and 1 or -1) * (j / NB) * 2) + UP * 0.6
					balls[i][j].CFrame = CFrame.new(p:Lerp(fall, st.drop * st.drop))
				end
			end
			return true
		end, 2.7)
		S.seq({
			{ 0.4, function()
				if S.alive(rec) then
					S.warn(P, R, 1.15, cW)
				end
				S.anim(0.55, function(a)
					st.grow = S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				st.wob = 1
				S.show("label", top + UP * 2, { tx = "PRESSIONE AL MASSIMO!", c = c1, size = 0.9 })
				S.show("sparkle", top, { c = FOAM, n = 8 })
			end },
			{ 1.3, function()
				st.wob = 2.5
				S.anim(0.25, function(a)
					st.drop = a
				end)
			end },
			{ 1.55, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = cW, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = cW, c2 = FOAM, n = 14, r = 6, size = 0.45 })
				S.shake(P, 0.4)
				local _, list = S.hit(u, P, R, 10 * k, { knock = 8, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "slow", 1.8)
				end
				S.warn(P, R + 1.5, 0.6, cW)
			end },
			{ 2.15, function()
				if not S.alive(rec) then
					return
				end
				S.show("ring", P + UP * 0.3, { c = cW, c2 = FOAM, r = R + 2, n = 2 })
				S.hit(u, P, R + 1.5, 4 * k, { knock = 24, fx = item.fx, bag = rec })
				if crew[1].alive then
					S.say(crew[1].model, "DOCCIA D'ONORE!", c1, 0.7)
				end
			end },
			{ 2.3, function()
				for i = 1, 2 do
					for j = 1, NB do
						S.fade(balls[i][j], 0.3)
					end
				end
				for i = 1, #crew do
					local b = crew[i]
					if b.model and b.model.Parent then
						S.pose(b.model, "ArmL", CFrame.new(), 0.3)
						S.pose(b.model, "ArmR", CFrame.new(), 0.3)
					end
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.5, function()
				arch(rec)
			end, "caserma arco")
			G.after(9, function()
				arch(rec)
			end, "caserma arco")
		end,
	}
end
