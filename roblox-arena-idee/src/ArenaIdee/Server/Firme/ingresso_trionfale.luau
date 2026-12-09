-- INGRESSO TRIONFALE (stella Q, move): compari in mezzo ai nemici e li butti per aria, come sempre. Ma una
-- star non entra mai in silenzio: sotto i piedi ti si srotola un tappetino rosso, si accende l'occhio di bue
-- e ai tuoi lati spuntano due tamburi: "RULLO DI TAMBURI...", "TRRRRR!". E i tamburi RULLANO davvero: si
-- coricano e rotolano come ruote fino al nemico (cerchio d'avviso), "BUM! BUM!". Per finire dall'alto cala
-- il piatto d'oro: "TSSSS!". E tu, inchino: "TA-DAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 30, 45)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local SKIN = Color3.fromRGB(250, 245, 230)
	local WOOD = Color3.fromRGB(150, 100, 55)

	local function entrance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cG)
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- il tappetino rosso che si srotola sotto di te
		local carpet = S.part({ size = Vector3.new(3, 0.12, 0.2), color = cR, mat = "Fabric", life = 3, cf = S.face(O - d * 3 + UP * 0.08, d) })
		S.anim(0.35, function(a)
			if carpet.Parent then
				local L = 0.2 + 7 * S.ease.out(a)
				carpet.Size = Vector3.new(3, 0.12, L)
				carpet.CFrame = S.face(O - d * (3.5 - L / 2) + UP * 0.08, d)
			end
		end)
		S.show("spot", u.model, { c = cG, dur = 2.6 })
		-- i due tamburi con le bacchette
		local drums = {}
		for i = 1, 2 do
			local sg = (i == 1) and 1 or -1
			local dr = {
				start = O + side * (2.8 * sg) + d * 1,
				goal = P - side * (1.2 * sg),
				tip = 0, roll = 0, a = 0,
				shell = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 3.2, 3.2), color = cR, life = 3 }),
				skin = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3, 3), color = SKIN, life = 3 }),
				sticks = {
					S.part({ size = Vector3.new(0.18, 0.18, 1.8), color = WOOD, life = 1.2 }),
					S.part({ size = Vector3.new(0.18, 0.18, 1.8), color = WOOD, life = 1.2 }),
				},
			}
			drums[i] = dr
		end
		S.loop(function(dt, t)
			if not drums[1].shell.Parent then
				return false
			end
			for i = 1, 2 do
				local dr = drums[i]
				local pos = dr.start:Lerp(dr.goal, dr.a)
				local trav = G.flatDir(dr.start, dr.goal)
				if trav.Magnitude < 0.1 then
					trav = d
				end
				local y = 0.9 + 0.7 * dr.tip
				local cf = CFrame.lookAt(pos + UP * y, pos + UP * y + trav) * CFrame.Angles(0, 0, (1 - dr.tip) * math.pi / 2) * CFrame.Angles(dr.roll, 0, 0)
				dr.shell.CFrame = cf
				dr.skin.CFrame = cf * CFrame.new(0.92, 0, 0)
				for j = 1, 2 do
					local s = dr.sticks[j]
					if s.Parent then
						local bob = math.abs(math.sin(t * 30 + j * 1.6)) * 0.6
						s.CFrame = CFrame.lookAt(pos + UP * (2.4 + bob) + side * ((j - 1.5) * 0.9), pos + UP * 1.8 + side * ((j - 1.5) * 0.4) + trav * 0.3)
					end
				end
			end
			return u.alive
		end, 3)
		S.say(u.model, "RULLO DI TAMBURI...", cG, 0.8)
		S.show("label", O + UP * 6, { tx = "TRRRRR!", c = cR, size = 1 })
		-- dove sta il nemico dopo il tuo arrivo: li' rotoleranno i tamburi
		local function relock()
			local e2 = S.enemy(u, 45)
			if e2 then
				P = S.ground(G.pos(e2))
			end
		end
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				relock()
				for i = 1, 2 do
					drums[i].goal = P - side * ((i == 1) and 1.2 or -1.2)
				end
				S.warn(P, 3.5, 1.0, c)
			end },
			-- i tamburi si coricano e rotolano
			{ 0.8, function()
				for i = 1, 2 do
					for j = 1, 2 do
						S.remove(drums[i].sticks[j])
					end
				end
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					for i = 1, 2 do
						drums[i].tip = a
					end
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					for i = 1, 2 do
						drums[i].a = a * a
						drums[i].roll = -a * 8
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BUM! BUM!", c = cR, size = 1.3 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.5, 6 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				end)
			end },
			-- il piatto d'oro cala dall'alto
			{ 1.4, function()
				if not u.alive then
					return
				end
				relock()
				S.warn(P, 4.5, 0.7, c)
				local cym = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 5, 5), color = cG, mat = "Metal", life = 1.6, cf = CFrame.new(P + UP * 14) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.7, function(a)
					if cym.Parent then
						cym.CFrame = CFrame.new(P + UP * (14 - 12.5 * a * a)) * CFrame.Angles(0, a * 12, math.pi / 2)
					end
				end, function()
					S.fade(cym, 0.5)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "TSSSS!", c = cG, size = 1.4 })
					S.show("ring", P + UP * 1.2, { c = cG, r = 5, dur = 0.5 })
					S.hit(u, P, 4.5, 7 * k, { knock = 22, up = 20, fx = item.fx, bag = bag })
				end)
			end },
			-- inchino finale
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.say(u.model, "TA-DAAA!", cG, 0.9)
				S.show("confetti", u.model, { c = cG, c2 = cR, n = 18 })
				for i = 1, 2 do
					S.fade(drums[i].shell, 0.4)
					S.fade(drums[i].skin, 0.4)
				end
				S.fade(carpet, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			entrance(ps, item)
		end,
	}
end
