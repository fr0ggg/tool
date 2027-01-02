-- CATENA (stella F, arma): gli schiocchi normali restano. Al primo colpo e poi ogni 4 la catena vola
-- verso il nemico e gli si chiude attorno alla caviglia con un lucchetto: "CLICK!". All'altro capo cade
-- dal cielo una grossa palla di ferro che lui si trascina dietro, lento lento. Poi dai lo STRATTONE: la
-- palla si alza, fa un arco sopra la sua testa (cerchio d'avviso) e gli ricade addosso. "BONG!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(70, 70, 80)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local N = 6

	local function drawChain(links, a, b, sag)
		for i = 1, #links do
			local f = (i - 0.5) / #links
			local p = a:Lerp(b, f) - UP * sag * 4 * f * (1 - f)
			if links[i].Parent then
				links[i].CFrame = CFrame.lookAt(p, b) * CFrame.Angles(0, 0, (i % 2) * math.pi / 2)
			end
		end
	end

	local function shackle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 22)
		local t = G.nearestEnemy(u.team, aim, 8)
		if not t or (G.pos(t) - G.pos(u)).Magnitude > 22 then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or IRON)
		local links = {}
		for i = 1, N do
			links[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.9, 0.9), color = c, mat = "Metal", life = 3.4 })
		end
		local feet = function()
			return G.pos(t) - UP * 2.2
		end
		S.warn(S.ground(G.pos(t)), 2, 0.5, c)
		-- 1) la catena vola fino alla caviglia
		S.anim(0.45, function(a)
			if u.alive and t.alive then
				local hand = u.root.Position + UP
				drawChain(links, hand, hand:Lerp(feet(), a), 0)
			end
		end)
		local lock, ball
		local st = { drag = false }
		S.seq({
			{ 0.5, function()
				if not (u.alive and t.alive) then
					return
				end
				S.show("label", t, { tx = "CLICK!", c = GOLD })
				S.hitOne(u, t, 4 * k, { knock = 0, slow = 3, fx = item.fx, bag = w })
				lock = S.part({ size = Vector3.new(0.8, 1, 0.4), color = GOLD, mat = "Metal", life = 3 })
				ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = IRON, mat = "Metal", life = 3 })
				local side = Vector3.new(-G.flatDir(G.pos(u), G.pos(t)).Z, 0, G.flatDir(G.pos(u), G.pos(t)).X)
				local land = S.ground(G.pos(t) + side * 3.5)
				S.warn(land, 1.8, 0.5, c)
				S.fly(ball, land + UP * 16, land + UP * 1.3, 0.5, 0, function()
					S.fx("thud", { pos = land, r = 2 })
					st.drag = true
				end)
				-- la palla si trascina dietro al nemico, la catena li unisce
				S.loop(function()
					if not (t.alive and ball.Parent and lock.Parent) then
						return false
					end
					local fp = feet()
					lock.CFrame = CFrame.new(fp + UP * 0.4)
					if st.drag then
						local bp = ball.Position
						local d = Vector3.new(fp.X - bp.X, 0, fp.Z - bp.Z)
						if d.Magnitude > 4 then
							local np = bp + d.Unit * (d.Magnitude - 4)
							ball.CFrame = CFrame.new(S.ground(np) + UP * 1.3)
						end
					end
					drawChain(links, fp + UP * 0.4, ball.Position, 0.6)
					return true
				end, 2.6)
			end },
			-- 2) lo strattone: la palla vola ad arco sopra di lui e gli ricade addosso
			{ 1.4, function()
				if not (u.alive and t.alive and ball and ball.Parent) then
					return
				end
				st.drag = false
				S.say(u.model, "STRATTONE!", c, 0.7)
				local land = S.ground(G.pos(t))
				S.warn(land, 3.2, 0.7, c)
				S.fly(ball, ball.Position, land + UP * 1.3, 0.7, 10, function()
					S.show("label", land + UP * 4, { tx = "BONG!", c = GOLD })
					S.fx("quake", { pos = land, r = 4 })
					if u.alive then
						S.hit(u, land, 3.2, 11 * k, { knock = 25, stun = 0.8, fx = item.fx, bag = w })
					end
					for i = 1, N do
						if links[i].Parent then
							S.fade(links[i], 0.4)
						end
					end
					if lock.Parent then
						S.fade(lock, 0.4)
					end
					S.fade(ball, 0.6)
				end)
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return shackle(ps, item, w)
		end,
	}
end
