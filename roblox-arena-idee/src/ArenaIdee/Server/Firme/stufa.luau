-- STUFA (stella J, aura): il calore che scotta chi ti sta vicino resta. In piu' accanto a te sale da terra
-- una stufa di ghisa col tubo: lo sportello si spalanca sul fuoco e parte il TIRAGGIO: "FUUUUH!", l'aria
-- (e il nemico) viene risucchiata verso la bocca della stufa mentre davanti si accende la zona d'avviso.
-- Poi la stufa fa il rutto: "SBRAAAM!", una vampata di braci a ventaglio. Il tubo sbuffa "CIUF!" e lo
-- sportello si richiude: "CLANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(55, 55, 60)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local SMOKE = Color3.fromRGB(90, 90, 95)

	local function draft(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or IRON
		local c = G.fxColor(item.fx, item.colors[2] or FIRE)
		local e = S.enemy(u, 45)
		local O = S.ground(G.pos(u))
		local d = e and G.flatDir(O, G.pos(e)) or S.dir(u, ps.aim)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = O + side * 4
		local body = S.part({ size = Vector3.new(3, 3.4, 3), color = cI, mat = "Metal", life = 3.4 })
		local pipe = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.9, 0.9), color = cI, mat = "Metal", life = 3.4 })
		local fire = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, neon = true, life = 3.4 })
		local door = S.part({ size = Vector3.new(2, 2, 0.2), color = cI, mat = "Metal", life = 3.4 })
		local st = { rise = 0, door = 0 }
		S.loop(function(dt, t)
			if not body.Parent or t > 3.3 then
				return false
			end
			local cf = S.face(B + UP * (1.7 - 3.6 * (1 - st.rise)), d)
			body.CFrame = cf
			pipe.CFrame = cf * CFrame.new(0, 3.6, 0.6) * CFrame.Angles(0, 0, math.pi / 2)
			fire.CFrame = cf * CFrame.new(0, -0.2, -0.6)
			fire.Size = Vector3.new(2, 2, 2) * (1 + math.sin(t * 20) * 0.08)
			-- sportello sul cardine a sinistra
			door.CFrame = cf * CFrame.new(-1, -0.2, -1.6) * CFrame.Angles(0, -st.door, 0) * CFrame.new(1, 0, 0)
			return true
		end, 3.4)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		local D = B + d * 1.8
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.door = a * 1.9
				end)
				S.say(body, "FUUUUH!", c, 0.9)
				S.show("label", D + UP * 6, { tx = "TIRAGGIO!", c = c, size = 1 })
				S.warn(D + d * 8, 8, 1.2, c)
			end },
		})
		-- il tiraggio risucchia verso lo sportello
		for n = 1, 3 do
			G.after(0.55 + n * 0.25, function()
				if not u.alive then
					return
				end
				local list = S.targets(u.team, D + d * 8, 12)
				for i = 1, #list do
					local t = list[i].u
					if t.alive then
						local tp = G.pos(t)
						S.fx("line", { c = SMOKE, from = tp + UP, to = D + UP, w = 0.4 })
						G.knock(t, G.flatDir(tp, D) * 16 + UP * 2)
					end
				end
				S.show("smoke", D + d * 6 + UP * 2, { c = SMOKE, n = 3 })
			end, "stufa")
		end
		S.seq({
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", D + UP * 7, { tx = "SBRAAAM!", c = c, size = 1.3 })
				S.fx("cone", { c = c, dir = d, from = D + UP, range = 16 })
				S.show("props", D + d * 6 + UP * 2, { c = c, n = 10, mode = "ball", dur = 0.7 })
				S.shake(D, 0.6)
				S.cone(u, D, d, 16, 70, 7 * k, { knock = 30, up = 10, burn = 2, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				if pipe.Parent then
					S.say(pipe, "CIUF!", SMOKE, 0.6)
					S.show("smoke", pipe.Position + UP * 2, { c = SMOKE, n = 6 })
				end
				S.anim(0.2, function(a)
					st.door = 1.9 * (1 - a)
				end, function()
					S.say(B + UP * 4, "CLANG!", cI, 0.5)
				end)
			end },
			{ 2.8, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			draft(ps, item)
		end,
	}
end
