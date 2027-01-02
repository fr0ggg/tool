-- CANNONE (stella B): un cannone da circo spunta accanto a te e gira la bocca verso i nemici; tu ti
-- infili dentro ("DENTRO!"), a terra si accende la traiettoria e il cerchio d'arrivo. "FUOCO!": vieni
-- sparato come palla umana dentro una sfera dei tuoi colori, travolgi chi c'e' sulla traiettoria e atterri
-- con una capriola che fa un'onda d'urto. Intanto il cannone spara da solo un'ultima palla sul nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(60, 60, 65)
	local FLASH = Color3.fromRGB(255, 200, 90)
	local SMOKE = Color3.fromRGB(200, 200, 200)
	local STAR = Color3.fromRGB(255, 240, 120)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLASH)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local me = (u and u.root) and u.root.Position or spot
		local base = S.ground(me + side * 3.5)
		local gun = S.model(item, { height = 4 })
		rec.model = gun
		local gh = math.clamp(S.height(gun), 2, 6)
		S.place(gun, S.face(base, dir) - UP * gh)
		S.fx("uproot", { pos = base, r = 3 })
		local extra = {}
		rec.extra = extra

		local land, aimDir
		local function plan()
			local e = S.enemy(u, 55)
			local goal = e and S.ground(G.pos(e)) or S.ground(base + dir * 24)
			aimDir = G.flatDir(base, goal)
			if aimDir.Magnitude < 0.1 then
				aimDir = dir
			end
			local dist = math.clamp((Vector3.new(goal.X, base.Y, goal.Z) - base).Magnitude + 4, 14, 36)
			land = S.ground(base + aimDir * dist)
		end

		-- 1) il cannone esce e gira la bocca verso i nemici
		S.say(gun, "PRONTI?", FLASH, 0.8)
		S.anim(0.5, function(a)
			if gun.Parent then
				S.place(gun, S.face(base, dir) - UP * (gh * (1 - S.ease.back(a))))
			end
		end, function()
			if not okm(rec, gun) then
				return
			end
			plan()
			local f0 = S.cf(gun)
			local f1 = S.face(base, aimDir) * CFrame.Angles(math.rad(25), 0, 0)
			S.anim(0.4, function(a)
				if gun.Parent then
					S.place(gun, f0:Lerp(f1, S.ease.inOut(a)))
				end
			end)
		end)

		local ball
		S.seq({
			-- 2) ti infili dentro: traiettoria e cerchio d'arrivo (avviso)
			{ 1.0, function()
				if not okm(rec, gun) then
					return
				end
				plan()
				if u and u.alive then
					S.say(u.model, "DENTRO!", Color3.new(1, 1, 1), 0.7)
				end
				S.warn(land, 7, 1.4, c)
				-- puntini della traiettoria a terra
				for i = 1, 5 do
					local p = S.ground(base:Lerp(land, i / 6))
					S.warn(p, 1.5, 1.1, STAR)
				end
				S.fx("line", { from = base + UP * 0.2, to = land + UP * 0.2, c = STAR, w = 3 })
				S.show("count", gun, { n = 3, tx = "FUOCO!", c = FLASH, dur = 0.9 })
			end },
			-- 3) FUOCO: palla umana
			{ 1.9, function()
				if not okm(rec, gun) then
					return
				end
				local mouth = base + UP * (gh * 0.8) + aimDir * 1.5
				S.fx("muzzle", { pos = mouth, c = FLASH })
				S.fx("blast", { pos = mouth, r = 3, c = c })
				S.fx("poof", { pos = mouth, r = 3.5, c = SMOKE })
				S.say(gun, "BUUUM!", FLASH, 0.7)
				S.shake(base, 1.5)
				local flight = 0.9
				local arcH = 10
				if u and u.alive and u.root then
					local col = (rec.ps and rec.ps.color) or STAR
					ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = col, neon = true, transp = 0.45, life = 3 })
					extra[#extra + 1] = ball
					-- il giocatore vola davvero sulla stessa traiettoria
					local g = workspace.Gravity
					local v = G.arcVel(u.root.Position, land + UP * 3, flight, g)
					G.motion(u, "impulse", v)
					S.say(u.model, "WIIIIII!", STAR, 0.9)
				end
				local seen = {}
				local last = mouth
				local trail = 0
				S.anim(flight, function(a)
					local p = mouth:Lerp(land + UP * 2, a) + UP * (arcH * 4 * a * (1 - a))
					if ball and ball.Parent then
						ball.CFrame = CFrame.new(p) * CFrame.Angles(a * 12, 0, 0)
					end
					S.sweep(u, last, p, 2.6, 8 * k, { knock = 45, up = 20, fx = item.fx, bag = rec }, seen)
					last = p
					if a >= trail then
						trail = a + 0.12
						S.fx("poof", { pos = p, r = 1.6, c = SMOKE })
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					-- capriola e onda d'urto all'atterraggio
					S.fx("nova", { pos = land, r = 7, c = c })
					S.fx("thud", { pos = land, r = 5 })
					S.show("label", land + UP * 5, { tx = "TA-DAAA!", c = STAR })
					S.show("confetti", land + UP * 2, { c = STAR, c2 = item.colors[1] })
					S.hit(u, land + UP * 1.5, 7, 9 * k, { knock = 55, fx = item.fx, bag = rec })
					if ball and ball.Parent then
						S.anim(0.4, function(a)
							if ball.Parent then
								ball.CFrame = CFrame.new(land + UP * (2 + 2 * math.sin(a * math.pi))) * CFrame.Angles(-a * math.pi * 2, 0, 0)
							end
						end, function()
							if ball.Parent then
								S.fade(ball, 0.3)
							end
						end)
					end
				end)
			end },
			-- 4) il cannone spara da solo l'ultima palla sul nemico
			{ 2.6, function()
				if not okm(rec, gun) then
					return
				end
				local e = S.enemy(u, 50)
				local to = e and S.ground(G.pos(e)) or S.ground(base + aimDir * 18)
				S.warn(to, 6, 1.0, IRON)
				S.say(gun, "PALLA EXTRA OMAGGIO!", FLASH, 0.8)
				S.place(gun, S.face(base, G.flatDir(base, to)) * CFrame.Angles(math.rad(35), 0, 0))
				local mouth = base + UP * (gh * 0.8)
				S.fx("muzzle", { pos = mouth, c = FLASH })
				local shot = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = IRON, mat = "Metal", life = 2 })
				S.fly(shot, mouth, to + UP * 0.8, 1.0, 12, function()
					S.remove(shot)
					if not S.alive(rec) then
						return
					end
					S.fx("boom", { pos = to, r = 6, c = c })
					S.fx("quake", { pos = to, r = 8 })
					S.hit(u, to + UP * 1.5, 6, 12 * k, { knock = 60, fx = item.fx, bag = rec })
				end)
			end },
			-- 5) il cannone rientra nel terreno
			{ 4.2, function()
				if not okm(rec, gun) then
					return
				end
				local f0 = S.cf(gun)
				S.fx("poof", { pos = base, r = 3, c = SMOKE })
				S.anim(0.5, function(a)
					if gun.Parent then
						S.place(gun, f0 - UP * (gh * a))
					end
				end, function()
					if gun.Parent then
						gun:Destroy()
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, spot or S.front(u, 6), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
