-- DELFINO (stella B): una pozza d'acqua si apre davanti a te e il delfino ne schizza fuori. Davanti a lui
-- compaiono a uno a uno tre cerchi d'acqua sospesi: li attraversa con tre salti ad arco verso il nemico e
-- ogni tuffo (cerchio a terra prima) fa SPLASH col muso. Poi si drizza sulla coda, gonfia il petto e
-- fischia: tre anelli di ultrasuoni si allargano e stordiscono. Finale: "CLIC CLIC!", ti cura un po'
-- e si rituffa nella pozza, che si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(70, 170, 255)
	local FOAM = Color3.fromRGB(220, 245, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local H = math.clamp(3 * size, 2, 8)
		local c = G.fxColor(item.fx, SEA)
		local dolphin = S.model(item, { height = H })
		rec.model = dolphin
		rec.parts = {}
		local function keep(p)
			rec.parts[#rec.parts + 1] = p
			return p
		end
		local function puddle(at, life)
			local p = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, transp = 0.35, mat = "Glass", life = life }))
			S.anim(0.35, function(a)
				if p.Parent then
					local r = H * 1.6 * S.ease.back(a)
					p.Size = Vector3.new(0.2, r, r)
				end
			end)
			return p
		end
		-- il delfino segue un arco: muso orientato lungo il salto
		local function arc(from, to, top, time, done)
			local flat = G.flatDir(from, to)
			local last = from
			return S.anim(time, function(a)
				if not dolphin.Parent then
					return
				end
				local p = from:Lerp(to, a) + UP * (top * 4 * a * (1 - a))
				local v = p - last
				if v.Magnitude < 0.01 then
					v = flat
				end
				last = p
				S.place(dolphin, CFrame.lookAt(p, p + v.Unit + flat * 0.01))
			end, done)
		end
		local home = S.ground(spot)
		puddle(home, 10)
		S.place(dolphin, CFrame.new(home - UP * H) * CFrame.Angles(math.pi / 2, 0, 0))
		S.title(u, "SALTI D'ACQUA!", c)
		-- 1) esce dalla pozza in verticale, con una piroetta
		S.fx("geyser", { pos = home, r = 3, c = c })
		S.anim(0.6, function(a)
			if dolphin.Parent then
				local y = -H + (H * 2.5) * math.sin(a * math.pi * 0.75)
				S.place(dolphin, CFrame.new(home + UP * y) * CFrame.Angles(0, a * math.pi * 4, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
			end
		end)
		S.seq({ { 0.3, function()
			S.say(dolphin, "IIH IIH!", FOAM, 0.9)
		end } })

		-- 2) tre salti attraverso i cerchi d'acqua
		local cur = home
		local jumps = 0
		local whistle
		local function jump()
			if not (S.alive(rec) and u and u.alive and dolphin.Parent) then
				return
			end
			jumps = jumps + 1
			local e = S.enemy(u, 50)
			local goal = e and S.ground(G.pos(e)) or S.ground(home + dir * 24)
			local left = 4 - jumps
			local land = S.ground(cur:Lerp(goal, 1 / left))
			if (land - cur).Magnitude < 4 then
				land = S.ground(cur + G.flatDir(cur, goal) * 5)
			end
			local top = H * 1.6 + 3
			local mid = (cur + land) / 2 + UP * (top + H * 0.3)
			local fwd = G.flatDir(cur, land)
			-- il cerchio d'acqua sospeso (si allarga) e l'avviso dove ricadra'
			local hoop = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.5, 0.5), cf = CFrame.lookAt(mid, mid + fwd) * CFrame.Angles(0, math.pi / 2, 0), color = FOAM, neon = true, transp = 0.45, life = 2 }))
			S.anim(0.25, function(a)
				if hoop.Parent then
					local r = (H + 3) * S.ease.back(a)
					hoop.Size = Vector3.new(0.4, r, r)
				end
			end)
			S.warn(land, 4, 0.75, c)
			S.fx("pulse", { pos = cur, r = 2.5, c = c })
			arc(cur + UP * 0.5, land, top, 0.75, function()
				if hoop.Parent then
					S.show("props", hoop.Position, { c = FOAM, n = 8, mode = "ball" })
					hoop:Destroy()
				end
				if not (S.alive(rec) and u.alive) then
					return
				end
				-- tuffo: SPLASH col muso
				S.fx("geyser", { pos = land, r = 3.5, c = c })
				S.fx("pop", { pos = land, r = 4, c = FOAM })
				local n = S.hit(u, land, 4, 7 * k, { knock = 25, up = 30, fx = item.fx, bag = rec })
				S.say(land + UP * 3, n > 0 and "SPLASH!" or "SPLOSH", FOAM, 0.7)
				puddle(land, 1.2)
				cur = land
				if jumps < 3 then
					G.after(0.1, jump, "delfino")
				else
					G.after(0.15, function()
						whistle(cur)
					end, "delfino")
				end
			end)
		end

		-- 3) si drizza sulla coda e fischia: anelli di ultrasuoni
		whistle = function(at)
			if not (S.alive(rec) and u.alive and dolphin.Parent) then
				return
			end
			local face = G.flatDir(at, G.pos(u))
			local stand = at + UP * (H * 0.5)
			S.anim(0.3, function(a)
				if dolphin.Parent then
					S.place(dolphin, CFrame.new(at + UP * (H * 0.5 * a)) * CFrame.lookAt(Vector3.new(), face).Rotation * CFrame.Angles(math.pi / 2 * a, 0, 0))
				end
			end)
			-- dimena la coda (si tiene in piedi) mentre carica il fischio: avviso 0,8 s
			S.anim(1.3, function(a, dt)
				if dolphin.Parent and a > 0.25 then
					local wob = math.sin(a * 40) * 0.12
					S.place(dolphin, CFrame.new(stand) * CFrame.lookAt(Vector3.new(), face).Rotation * CFrame.Angles(math.pi / 2, wob, 0))
				end
			end)
			local R = 11 * math.sqrt(size)
			S.warn(S.ground(at), R, 0.8, Color3.fromRGB(150, 230, 255))
			S.say(dolphin, "IIIIIIIII!", Color3.fromRGB(150, 230, 255), 1.2)
			S.show("glyphs", stand + UP * H, { tx = ")))", c = FOAM, n = 6, dur = 1.2, mode = "rise" })
			S.seq({
				{ 0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 0, 2 do
						G.after(i * 0.18, function()
							local ring = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), cf = CFrame.new(stand) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(170, 235, 255), neon = true, transp = 0.3, life = 0.8 }))
							S.anim(0.6, function(a)
								if ring.Parent then
									local r = R * 2 * a
									ring.Size = Vector3.new(0.3, r, r)
									ring.Transparency = 0.3 + 0.7 * a
									ring.CFrame = CFrame.new(stand - UP * (H * 0.4 * a)) * CFrame.Angles(0, 0, math.pi / 2)
								end
							end)
						end, "ultrasuoni")
					end
					local n, list = S.hit(u, S.ground(at), R, 6 * k, { knock = 18, stun = 1.2, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
						S.say(G.pos(list[i].u) + UP * 3, "@_@", Color3.new(1, 1, 1), 1)
					end
					S.show("shake", stand, { r = R + 6, size = 0.6 })
				end },
				-- 4) finale: ti cura e si rituffa
				{ 1.7, function()
					if not dolphin.Parent then
						return
					end
					S.say(dolphin, "CLIC CLIC!", FOAM, 0.9)
					if u and u.alive then
						G.heal(u, 10 * k, u)
						S.fx("heal", { amt = math.floor(10 * k), pos = G.pos(u) + UP * 3 })
					end
					local pool = S.ground(at + face * 3)
					puddle(pool, 1.6)
					arc(stand, pool - UP * H, H + 2, 0.7, function()
						S.fx("geyser", { pos = pool, r = 3, c = c })
						S.remove(dolphin)
						if S.alive(rec) then
							rec.expires = math.min(rec.expires, G.now() + 0.8)
						end
					end)
				end },
			})
		end

		S.seq({ { 0.7, jump } })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 9
			rec.expires = G.now() + 9
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 8), dir)
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					S.remove(rec.parts[i])
				end
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
