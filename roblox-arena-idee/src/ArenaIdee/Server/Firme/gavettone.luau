-- GAVETTONE (stella D, bomba): il palloncino d'acqua ti compare sopra la testa e tremola come una
-- gelatina ("BLOB BLOB"). Lo lanci in alto: sotto il nemico si accende il cerchio azzurro e
-- "SPLASH!" gli scoppia in testa, lasciandolo fradicio e lento (gocce che cadono). L'acqua per terra
-- diventa uno SCIVOLO: una striscia lucida si allunga dietro di lui (l'avviso) e un attimo dopo chi ci
-- sta sopra parte in scivolata lungo la striscia, tutti insieme in fila ("SCIVOLONE!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 255)
	local SHINE = Color3.fromRGB(190, 235, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local B = 2.2 * math.clamp(item.size or 1, 0.7, 1.6)
		local ball = S.part({ shape = "Ball", size = Vector3.new(B, B, B), color = item.colors[1] or WATER, transp = 0.2, life = 2.5 })
		local knot = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = item.colors[1] or WATER, life = 2.5 })
		S.say(ball, "BLOB BLOB", c, 0.8)
		-- tremola sopra la tua testa
		S.anim(0.8, function(a)
			if ball.Parent and u.alive then
				local p = G.pos(u) + UP * 4
				local s = math.sin(a * 40) * 0.25
				ball.Size = Vector3.new(B * (1 + s), B * (1 - s), B * (1 + s))
				ball.CFrame = CFrame.new(p)
				knot.CFrame = CFrame.new(p + UP * (B * (1 - s) / 2 + 0.1))
			end
		end)
		local target, land
		S.seq({
			{ 0.3, function()
				-- sceglie il bersaglio dopo l'entrata e fissa il punto (avviso)
				target = u.alive and S.enemy(u, 40)
				land = target and S.ground(G.pos(target)) or S.ground(spot + dir * 8)
				if (land - G.pos(u)).Magnitude > 2 then
					dir = G.flatDir(G.pos(u), land)
				end
				S.warn(land, 3.5, 1.1, c)
			end },
			{ 0.8, function()
				if not (u.alive and ball.Parent) then
					S.remove(ball)
					S.remove(knot)
					return
				end
				S.remove(knot)
				ball.Size = Vector3.new(B, B, B)
				S.fly(ball, G.pos(u) + UP * 4, land + UP * 3, 0.6, 10, nil, 1)
			end },
			{ 1.4, function()
				S.remove(ball)
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", land + UP * 6, { tx = "SPLASH!", c = c })
				S.fx("geyser", { c = c, pos = land, r = 3.5 })
				local n, list = S.hit(u, land, 3.5, 9 * k, { fx = item.fx, knock = 10, slow = 2.5, bag = rec })
				for i = 1, #(list or {}) do
					S.show("glyphs", list[i].u, { tx = "'", c = c, mode = "rain" })
				end
				-- lo scivolo: la striscia lucida si allunga dietro di lui
				local slide = S.part({ size = Vector3.new(3, 0.12, 0.1), color = SHINE, mat = "Glass", transp = 0.3, life = 2.4 })
				S.anim(0.4, function(a)
					if slide.Parent then
						local len = math.max(0.1, 16 * a)
						slide.Size = Vector3.new(3, 0.12, len)
						slide.CFrame = S.face(land + dir * (len / 2 - 2) + UP * 0.1, dir)
					end
				end)
				S.warn(land + dir * 6, 4, 0.7, SHINE)
			end },
			-- SCIVOLONE!: chi sta sulla striscia parte in fila
			{ 2.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local a = land - dir * 2
				local b = land + dir * 14
				local n = S.line(u, a, b, 1.6, 6 * k, { fx = item.fx, knock = 0, bag = rec })
				local list = S.targets(u.team, land + dir * 6, 9)
				for i = 1, #list do
					local o = list[i].u
					if G.hitDist(o, a, b) <= 1.6 + (o.radius or 1) then
						G.knock(o, dir * 75 + UP * 8)
						S.show("label", o, { tx = "SCIVOLONE!", c = SHINE })
					end
				end
				S.show("smoke", land + dir * 6, { c = SHINE, n = 6 })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 4
			rec.expires = G.now() + 4
			run(rec, spot, dir or S.dir(u))
		end,
	}
end
