-- BATTERIA (stella C): la batteria spunta davanti a te e due bacchette volanti battono il tempo
-- ("UN, DUE... UN DUE TRE QUATTRO!"). Tre colpi di grancassa: a ogni BUM! la batteria sobbalza e sotto
-- il nemico si apre un cerchio che trema e poi scuote il terreno. Finale: i due piatti si staccano,
-- girano come dischi, volano da destra e da sinistra e si chiudono sul nemico: CRASH!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 45)
	local BRASS = Color3.fromRGB(230, 190, 70)
	local STICK = Color3.fromRGB(235, 210, 160)
	local BEATS = { 1.3, 2.2, 3.1 }

	local function anchorAll(m)
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = item.colors[1] or RED
		local fxc = G.fxColor(item.fx, c)
		local base = S.ground(spot)
		local h = 4 * math.max(0.7, item.size or 1)
		local kit = S.model(item, { height = h })
		anchorAll(kit)
		local home = S.face(base, -dir) -- la batteria guarda il batterista invisibile: suona verso il nemico
		S.place(kit, home)
		S.grow(kit, 0.1, 1, 0.35)
		S.fx("spawn", { pos = base, r = 4, c = c })
		rec.kit = kit

		-- bacchette volanti sopra la batteria
		local sticks = {}
		for i = 1, 2 do
			sticks[i] = S.part({ size = Vector3.new(0.2, 0.2, 2.4), color = STICK, mat = "Wood", life = 7 })
		end
		local hitAt = -9
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.loop(function(dt, t)
			if not (S.alive(rec) and kit.Parent) then
				for i = 1, 2 do
					S.remove(sticks[i])
				end
				return false
			end
			local top = S.cf(kit).Position + UP * (h + 1)
			-- battono il tempo: giu' di colpo quando c'e' un BUM, altrimenti tic-tic leggero
			local since = G.now() - hitAt
			local slam = since < 0.15 and 1 or math.max(0, 1 - (since - 0.15) * 4)
			for i = 1, 2 do
				local s = sticks[i]
				if s.Parent then
					local tick = math.max(0, math.sin(t * 9 + i * math.pi))
					local ang = math.rad(-20 - tick * 25 + slam * 50)
					s.CFrame = S.face(top + side * ((i - 1.5) * 1.6), dir) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -0.9)
				end
			end
			return true
		end, 7)

		S.say(kit, "UN, DUE... UN DUE TRE QUATTRO!", c, 1.1)

		local function bump()
			hitAt = G.now()
			if kit.Parent then
				S.anim(0.2, function(a)
					if kit.Parent then
						S.place(kit, home * CFrame.new(0, math.sin(a * math.pi) * 0.6, 0))
					end
				end)
			end
		end

		-- tre colpi di grancassa sul nemico
		for i = 1, #BEATS do
			G.after(BEATS[i] - 0.6, function()
				if not (S.alive(rec) and kit.Parent) then
					return
				end
				local t = G.nearestEnemy(u.team, base, 40)
				local tp = t and S.ground(G.pos(t)) or S.ground(base + dir * (6 + i * 3))
				S.warn(tp, 5, 0.6, fxc)
				G.after(0.6, function()
					if not (S.alive(rec) and kit.Parent) then
						return
					end
					bump()
					S.show("label", S.cf(kit).Position + UP * (h + 2.5), { tx = (i == 3) and "BUM BUM!" or "BUM!", c = c, size = 0.8 })
					S.show("ring", base + UP * 0.5, { c = fxc, r = 4 })
					S.fx("quake", { pos = tp, r = 7 })
					S.fx("pulse", { pos = tp, r = 5, c = fxc })
					S.hit(u, tp, 5, 5 * k, { knock = 18, up = 20, fx = item.fx, bag = rec })
				end, "grancassa")
			end, "battuta")
		end

		-- finale: i piatti volano e si chiudono sul nemico
		S.seq({
			{ 3.6, function()
				if not (S.alive(rec) and kit.Parent) then
					return
				end
				local t = G.nearestEnemy(u.team, base, 40)
				local tp = t and S.ground(G.pos(t)) or S.ground(base + dir * 12)
				S.say(kit, "PIATTI!", BRASS, 0.8)
				S.warn(tp, 3.5, 0.9, BRASS)
				local meet = tp + UP * 2.5
				local fwd = G.flatDir(base, tp)
				local sd = Vector3.new(-fwd.Z, 0, fwd.X)
				local dist = math.max(4, (tp - base).Magnitude)
				for j = 1, 2 do
					local sign = (j == 1) and 1 or -1
					local disc = S.part({ size = Vector3.new(0.15, 2.6, 2.6), shape = "Cylinder", color = BRASS, mat = "Metal", life = 2.5 })
					local from = base + UP * (h + 0.5) + sd * sign * 1.5
					S.anim(0.9, function(a)
						if not disc.Parent then
							return
						end
						-- curva larga di lato, poi dentro sul nemico
						local p = from:Lerp(meet, a) + sd * sign * math.sin(a * math.pi) * dist * 0.45
						local spin = a * 25
						if a < 0.85 then
							disc.CFrame = CFrame.new(p) * CFrame.Angles(0, spin, math.pi / 2)
						else
							-- negli ultimi istanti si raddrizzano per chiudersi come due piatti
							disc.CFrame = CFrame.lookAt(p, p + sd) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end, function()
						if disc.Parent then
							S.fly(disc, disc.Position, S.ground(tp + sd * sign * 2) + UP * 0.1, 0.4, 1.5, function()
								S.fade(disc, 0.4)
							end, 1)
						end
					end)
				end
				-- CRASH: i piatti si chiudono nel punto avvisato
				G.after(0.9, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", meet + UP * 2, { tx = "CRASH!", c = BRASS })
					S.show("ring", meet, { c = BRASS, r = 5 })
					S.show("sparkle", meet, { c = BRASS, n = 10 })
					S.flash(meet, BRASS, 5)
					S.hit(u, tp, 3.5, 9 * k, { knock = 30, stun = 0.6, fx = item.fx, bag = rec })
				end, "piatti")
			end },
		})

		G.after(5.4, function()
			if kit.Parent then
				S.fade(kit, 0.6)
			end
		end, "batteria via")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.2
			rec.expires = G.now() + 6.2
			run(rec, spot, dir)
		end,
		onEnd = function(rec)
			if rec.kit and rec.kit.Parent then
				S.remove(rec.kit)
			end
		end,
	}
end
