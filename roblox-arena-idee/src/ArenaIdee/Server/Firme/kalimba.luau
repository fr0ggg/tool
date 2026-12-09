-- KALIMBA (stella I, buff): le note gentili che ti ridanno vita restano. In piu' davanti a te si alza una
-- kalimba gigante: due grossi pollici pizzicano le sue linguette d'acciaio una dopo l'altra, "PLIN! PLON!",
-- e ogni linguetta che vibra lancia una goccia d'acqua. Le gocce chiare ti cadono addosso e ti curano;
-- quelle blu cadono sul nemico (cerchio a terra) e lo bagnano. Finale: tutte insieme, "PLIN-PLIN-PLOOON!",
-- e un goccione enorme lo inzuppa e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(220, 185, 135)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local AQUA = Color3.fromRGB(160, 230, 255)
	local BLUE = Color3.fromRGB(40, 120, 255)
	local NT = 7

	local function play(ps, item)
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
		local c = G.fxColor(item.fx, BLUE)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + d * 4) + UP * 4
		-- la tavola sta in piedi e guarda verso di te
		local F = CFrame.lookAt(B, B - d) * CFrame.Angles(math.rad(-15), 0, 0)
		local board = S.part({ size = Vector3.new(5.4, 4, 0.6), cf = F, color = item.colors[1] or WOOD, mat = "Wood", life = 3.6 })
		local tines, thumbs = {}, {}
		for i = 1, NT do
			local x = (i - (NT + 1) / 2) * 0.68
			local len = 3 - math.abs(x) * 0.45
			tines[i] = { p = S.part({ size = Vector3.new(0.35, len, 0.12), color = item.colors[2] or STEEL, mat = "Metal", life = 3.6 }), x = x, len = len, bend = 0 }
		end
		for i = 1, 2 do
			thumbs[i] = S.part({ size = Vector3.new(1.1, 1.5, 0.9), color = Color3.fromRGB(235, 190, 150), life = 3.6 })
		end
		local st = { th = { 1, NT }, push = { 0, 0 } }
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			for i = 1, NT do
				local tn = tines[i]
				tn.bend = tn.bend * 0.9
				local wob = tn.bend * math.sin(t * 60)
				tn.p.CFrame = F * CFrame.new(tn.x, 1.9 - tn.len / 2, -0.4) * CFrame.Angles(wob, 0, 0)
			end
			for j = 1, 2 do
				local tn = tines[st.th[j]]
				thumbs[j].CFrame = F * CFrame.new(tn.x, 1.9 - tn.len + 0.6 + st.push[j] * 0.8, -1.2 + st.push[j] * 0.5)
			end
			return t < 3.5
		end, 3.6)
		S.say(board, "PLIN! PLON!", c, 0.9)
		local P = S.ground(G.pos(e))
		S.warn(P, 4, 2.3, c)
		local function pluck(i, toMe)
			if not (u.alive and board.Parent) then
				return
			end
			local j = (i % 2 == 1) and 1 or 2
			st.th[j] = i
			S.anim(0.15, function(a)
				st.push[j] = math.sin(a * math.pi)
			end)
			tines[i].bend = 0.5
			local from = tines[i].p.Position - d * 0.5
			local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.1, 0.9), color = toMe and AQUA or c, transp = 0.2, mat = "Glass", life = 1 })
			local to = toMe and (G.pos(u) + UP * 2) or (P + UP * 0.5)
			S.fly(drop, from, to, 0.45, 4, function()
				S.remove(drop)
				if not u.alive then
					return
				end
				S.show("smoke", to, { c = toMe and AQUA or c, n = 3, r = 1 })
				if toMe then
					G.heal(u, 3, u)
					S.fx("heal", { amt = 3, pos = G.pos(u) })
				else
					S.hit(u, P, 4, 2.5 * k, { knock = 2, slow = 1, fx = item.fx, bag = bag })
				end
			end)
		end
		local steps = {}
		for i = 1, 6 do
			steps[#steps + 1] = { 0.3 + (i - 1) * 0.28, function() pluck(i, i % 2 == 1) end }
		end
		steps[#steps + 1] = { 2.0, function()
			if not (u.alive and board.Parent) then
				return
			end
			for i = 1, NT do
				tines[i].bend = 0.6
			end
			S.show("label", B + UP * 4, { tx = "PLIN-PLIN-PLOOON!", c = c, size = 1.1 })
			S.warn(P, 5.5, 0.85, c)
			local big = S.part({ shape = "Ball", size = Vector3.new(2.6, 3, 2.6), color = c, transp = 0.15, mat = "Glass", life = 1.2 })
			S.fly(big, B + UP * 2, P + UP * 1, 0.85, 8, function()
				S.remove(big)
				if not u.alive then
					return
				end
				S.fx("geyser", { c = c, pos = P, r = 5 })
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = AQUA, size = 1.2 })
				S.hit(u, P, 5.5, 7 * k, { knock = 25, up = 10, slow = 2, fx = item.fx, bag = bag })
			end)
		end }
		steps[#steps + 1] = { 3.1, function()
			S.fade(board, 0.4)
			for i = 1, NT do
				S.fade(tines[i].p, 0.4)
			end
			S.fade(thumbs[1], 0.3)
			S.fade(thumbs[2], 0.3)
		end }
		S.seq(steps)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			play(ps, item)
		end,
	}
end
