-- MATTONCINI (stella D, costruzione): il fortino normale si costruisce come sempre. Poi dal fortino
-- saltano via dei mattoncini colorati: volano ad arco e si incastrano a terra attorno al nemico con un
-- "CLIC CLIC!" (sotto ognuno un cerchietto, 0,6 s prima che atterri). Restano li' sparsi: chi ne
-- pesta uno salta per il dolore "AHIA!" e il mattoncino schizza via. Dopo qualche secondo spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SIDE = CFrame.Angles(0, 0, math.pi / 2)

	-- mattoncino: corpo + due bottoncini sopra
	local function brick(col)
		local b = {
			S.part({ size = Vector3.new(1.6, 0.7, 0.8), color = col, life = 9 }),
			S.part({ size = Vector3.new(0.3, 0.45, 0.45), shape = "Cylinder", color = col, life = 9 }),
			S.part({ size = Vector3.new(0.3, 0.45, 0.45), shape = "Cylinder", color = col, life = 9 }),
		}
		function b.place(cf)
			b[1].CFrame = cf
			b[2].CFrame = cf * CFrame.new(-0.4, 0.45, 0) * SIDE
			b[3].CFrame = cf * CFrame.new(0.4, 0.45, 0) * SIDE
		end
		function b.drop()
			for i = 1, 3 do
				S.remove(b[i])
			end
		end
		return b
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local from = S.ground(G.pos(u) + S.dir(u, rec.ps.aim) * 3) + UP * 5
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 50)
				local at = t and S.ground(G.pos(t)) or S.front(u, 14)
				local n = math.clamp(4 + math.floor(item.count or 1), 5, 7)
				local bricks = {}
				S.say(from, "CLIC CLIC!", item.colors[2], 1)
				for i = 1, n do
					local a = (i / (n - 1)) * math.pi * 2
					local land = (i == n) and at or S.ground(at + Vector3.new(math.cos(a), 0, math.sin(a)) * 3)
					local b = brick(item.colors[(i - 1) % 3 + 1] or Color3.fromRGB(220, 50, 50))
					b.pos = land
					bricks[i] = b
					S.warn(land, 1.6, 0.6, item.colors[1])
					local yaw = math.random() * math.pi
					S.anim(0.6, function(x)
						local p = from:Lerp(land + UP * 0.35, x) + UP * (6 * 4 * x * (1 - x))
						b.place(CFrame.new(p) * CFrame.Angles(x * 7, yaw, 0))
					end, function()
						b.place(CFrame.new(land + UP * 0.35) * CFrame.Angles(0, yaw, 0))
						b.armed = true
						S.fx("pop", { pos = land, r = 0.8, c = b[1].Color })
					end)
				end
				-- le trappole: chi pesta un mattoncino salta
				S.loop(function(dt, tt)
					if tt > 7 or not (S.alive(rec) and u.alive) then
						for i = 1, #bricks do
							bricks[i].drop()
						end
						return false
					end
					for i = 1, #bricks do
						local b = bricks[i]
						if b.armed then
							local list = S.targets(u.team, b.pos, 1.6)
							if list[1] then
								local o = list[1].u
								b.armed = false
								S.hitOne(u, o, 5 * k, { knock = 8, fx = item.fx, bag = rec })
								G.knock(o, UP * 38)
								S.say(b.pos + UP * 3, "AHIA!", Color3.fromRGB(255, 90, 60), 0.9)
								S.fly(b[1], b[1].Position, b.pos + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), 0.5, 4)
								S.remove(b[2])
								S.remove(b[3])
								S.remove(b[1], 0.6)
							end
						end
					end
					return true
				end, 8)
			end, "mattoncini")
		end,
	}
end
