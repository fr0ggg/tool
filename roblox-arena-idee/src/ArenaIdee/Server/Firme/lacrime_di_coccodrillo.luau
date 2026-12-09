-- LACRIME DI COCCODRILLO (stella G, buff): la protezione e la cura normali restano. In piu' scoppi in un
-- finto pianto "BUAAAH!" e ti cade un lacrimone gigante che rotola per terra fino al nemico. Li' si
-- spiaccica in una pozza... da cui spuntano due occhi gialli (il cerchio avvisa). Poi dall'acqua
-- scattano su due enormi fauci verdi: "SNAP!". E tu, asciugandoti: "HIHI, ERA TUTTO FINTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TEAR = Color3.fromRGB(120, 200, 255)
	local CROC = Color3.fromRGB(70, 140, 60)
	local EYE = Color3.fromRGB(255, 220, 40)

	local function fake(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or TEAR)
		local green = item.colors[2] or CROC
		local st = {}
		S.say(u.model, "BUAAAH!", c, 1)
		S.show("glyphs", u, { tx = "!", c = c, n = 3, mode = "rise" })
		local drop = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, mat = "Glass", transp = 0.2, life = 1.2 })
		S.fly(drop, G.pos(u) + UP * 3, S.ground(G.pos(u)) + UP * 1, 0.2, 0)
		S.seq({
			-- il lacrimone rotola: mira bloccata qui
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
				st.P = P
				S.warn(P, 4, 1.4, green)
				S.fly(drop, S.ground(G.pos(u)) + UP * 1, P + UP * 1, 0.6, 0.5, nil, 3)
			end },
			-- pozza e occhi
			{ 0.8, function()
				local P = st.P
				S.remove(drop)
				if not (P and u.alive) then
					return
				end
				S.fx("pop", { c = c, pos = P, r = 3 })
				st.pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 8, 8), color = c, transp = 0.3, life = 2.2,
					cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2) })
				local side = G.flatDir(G.pos(u), P)
				side = Vector3.new(-side.Z, 0, side.X)
				for i = -1, 1, 2 do
					local eye = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = EYE, neon = true, life = 0.8 })
					S.fly(eye, P + side * i * 0.8 - UP * 0.3, P + side * i * 0.8 + UP * 0.4, 0.3, 0)
				end
				S.say(P + UP * 2, "...", EYE, 0.7)
			end },
			-- SNAP!
			{ 1.6, function()
				local P = st.P
				if not (P and u.alive) then
					return
				end
				local d = G.flatDir(G.pos(u), P)
				local base = S.face(P, d)
				local up = S.part({ shape = "Wedge", size = Vector3.new(3, 1, 5), color = green, mat = "Slate", life = 0.9 })
				local lo = S.part({ shape = "Wedge", size = Vector3.new(3, 1, 5), color = green, mat = "Slate", life = 0.9 })
				S.anim(0.35, function(a)
					local rise = math.min(1, a * 2.5)
					local shut = math.max(0, (a - 0.4) / 0.6)
					local ang = math.rad(70 * (1 - shut))
					local cf = base * CFrame.new(0, -3 + 4 * S.ease.out(rise), 0) * CFrame.Angles(math.rad(-90), 0, 0)
					if up.Parent then
						up.CFrame = cf * CFrame.Angles(ang * 0.5, 0, 0) * CFrame.new(0, 0.5, -2.5)
						lo.CFrame = cf * CFrame.Angles(-ang * 0.5, 0, math.pi) * CFrame.new(0, 0.5, -2.5)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SNAP!", c = green, size = 1.3 })
					S.shake(P, 1)
					S.hit(u, P, 4, 9 * k, { knock = 25, up = 20, stun = 0.8, fx = item.fx, bag = bag })
					S.fade(up, 0.4)
					S.fade(lo, 0.4)
				end)
			end },
			{ 2.3, function()
				if u.alive then
					S.say(u.model, "HIHI, ERA TUTTO FINTO!", green, 1.2)
				end
				if st.pool then
					S.fade(st.pool, 0.5)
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
			fake(ps, item)
		end,
	}
end
