-- CAMPANELLO (stella F, trappola): il campanello mette due zampette e corre in punta di piedi accanto al
-- nemico ("shh..."). Si suona da solo, "DIN DON!", e davanti al nemico spunta da terra una porta
-- (cerchio d'avviso: "CHI E'?"). La porta si spalanca di colpo in faccia: "SBAM!", stordito. Il
-- campanello scappa ridacchiando ("HIHIHI!") e poco dopo rifa' lo scherzo, piu' forte: "DRIIIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 200, 60)
	local DOOR = Color3.fromRGB(150, 90, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GOLD)
			local bell = S.model(item, { height = 1.6 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(bell, 8)
			S.place(bell, S.face(S.ground(spot), S.dir(u, rec.ps.aim)))
			local walker = S.legs(bell, { n = 2, len = 1.2, color = WHITE })
			local lock, side = S.ground(spot), Vector3.new(1, 0, 0)

			local function sneak()
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				local p = G.pos(e)
				local d = G.flatDir(G.pos(u), p)
				side = Vector3.new(-d.Z, 0, d.X)
				walker:go(p + side * 4, 28)
				S.say(bell, "shh...", WHITE, 0.8)
			end

			local function prank(n)
				if not (S.alive(rec) and u.alive and bell.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				lock = e and S.ground(G.pos(e)) or S.ground(S.cf(bell).Position)
				local face = G.flatDir(S.cf(bell).Position, lock)
				S.say(bell, n == 1 and "DIN DON!" or "DRIIIN!", c, 0.9)
				S.show("ring", S.cf(bell).Position, { c = c, r = 4, n = 2 })
				S.show("glyphs", bell, { tx = "♪", c = c, n = 4, mode = "rise", dur = 0.8 })
				S.warn(lock, 4, 0.7, c)
				S.say(lock + UP * 6, "CHI E'?", WHITE, 0.7)
				-- la porta spunta tra il campanello e il nemico, girata verso di lui
				local hingeCf = S.face(lock - face * 1.8 - side * 1.5, face)
				local frame = S.part({ size = Vector3.new(3.6, 0.4, 0.5), color = item.colors[2] or WHITE, life = 1.8 })
				local door = S.part({ size = Vector3.new(3, 5, 0.3), color = DOOR, mat = "Wood", life = 1.8 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = GOLD, life = 1.8 })
				local function put(rise, open)
					local h = hingeCf + UP * (rise - 2.5)
					frame.CFrame = h * CFrame.new(1.5, 5.2, 0)
					door.CFrame = h * CFrame.Angles(0, -open, 0) * CFrame.new(1.5, 2.5, 0)
					knob.CFrame = door.CFrame * CFrame.new(1, 0, 0.25)
				end
				S.anim(0.5, function(a)
					put(S.ease.back(a) * 2.5, 0)
				end)
				S.seq({ { 0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						if door.Parent then
							put(2.5, a * 1.6)
						end
					end)
					S.show("label", lock + UP * 4.5, { tx = "SBAM!", c = DOOR })
					S.hit(u, lock, 4, (n == 1 and 8 or 10) * k, { knock = 50, stun = n == 1 and 0.6 or 1, fx = item.fx, bag = rec })
					G.after(0.6, function()
						S.fade(door, 0.4)
						S.fade(frame, 0.4)
						S.fade(knob, 0.4)
					end, "campanello porta")
					-- scappa ridacchiando
					if bell.Parent then
						S.say(bell, "HIHIHI!", WHITE, 0.9)
						walker:go(S.cf(bell).Position + side * 8 - face * 4, 30)
					end
				end } })
			end

			S.seq({
				{ 0.2, sneak },
				{ 1.1, function()
					prank(1)
				end },
				{ 3.6, sneak },
				{ 4.5, function()
					prank(2)
				end },
				{ 6.6, function()
					if bell.Parent then
						S.fx("poof", { pos = S.cf(bell).Position, r = 2, c = c })
						walker:stop()
						S.remove(bell)
					end
				end },
			})
		end,
	}
end
