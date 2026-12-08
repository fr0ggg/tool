-- LAVA (stella A): il terreno si spacca davanti a te e brilla d'arancione (cinematica). Un fiume
-- di lava avanza a serpentina verso il nemico piu' vicino (cerchio d'avviso davanti alla testa);
-- chi ci finisce sopra brucia e saltella "AHI AHI!". Poi la lava si raffredda: diventa roccia
-- scura e alcuni pezzi si alzano come un muro, che dopo un po' sprofonda.
return function(G, S)
	local ORANGE = Color3.fromRGB(255, 120, 20)
	local RED = Color3.fromRGB(220, 50, 10)
	local ROCK = Color3.fromRGB(58, 50, 48)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		t.fire = true
		return t
	end

	-- durata dell'idea (le idee custom vivono fino a rec.expires); kp resta solo come segnaposto locale
	local function keeper(rec, pos, secs)
		local p = S.part({ size = Vector3.new(0.2, 0.2, 0.2), pos = pos, transp = 1, life = secs + 2 })
		local own = S.owner(rec)
		local kp = {
			alive = true, root = p, pos = pos, height = 1, radius = 1, isBuild = true, untargetable = true,
			status = {}, buffs = {}, mods = { speed = 1, power = 1, armor = 0, jump = 1 },
			team = own and own.team, color = Color3.new(1, 1, 1), hp = 1, maxHp = 1,
		}
		rec.life = secs
		rec.expires = G.now() + secs
		return kp
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local fx = fxOf(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local hot = G.fxColor(item.fx, ORANGE)
		local hold = keeper(rec, spot, 10)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		rec.lava = {}

		-- 1) il terreno si spacca: tre crepe che si allungano e brillano
		S.fx("uproot", { pos = spot, r = 5 * sz })
		S.shake(spot, 1.2)
		local cracks = {}
		for i = 1, 3 do
			local a = (i / 3) * math.pi * 2 + 0.4
			local d = Vector3.new(math.cos(a), 0, math.sin(a))
			cracks[i] = { p = S.part({ size = Vector3.new(0.6, 0.3, 0.2), color = hot, neon = true, life = 3 }), d = d }
		end
		S.anim(0.6, function(a)
			for i = 1, #cracks do
				local cr = cracks[i]
				if cr.p.Parent then
					local len = 7 * sz * S.ease.out(a)
					local mid = spot + cr.d * (len / 2) + UP * 0.1
					cr.p.Size = Vector3.new(0.6, 0.3, math.max(0.2, len))
					cr.p.CFrame = CFrame.lookAt(mid, mid + cr.d)
				end
			end
		end)
		S.say(spot + UP * 2, "CRACK!", hot, 0.9)
		S.cine(u, {
			title = "FIUME DI LAVA!",
			c = Color3.fromRGB(255, 170, 70),
			shots = {
				{ from = spot - dir * 7 + side * 3 + UP * 2.5, at = spot, t = 1.0, fov = 60 },
				{ from = spot + side * 16 + UP * 14 - dir * 4, to = spot + dir * 18 + side * 16 + UP * 14, at = spot + dir * 16, t = 1.1, fov = 65 },
			},
		})

		-- 2) il fiume: la testa avanza a serpentina e lascia pezzi di lava
		local head = S.part({ size = Vector3.new(3, 3, 3) * sz, shape = "Ball", color = hot, neon = true, life = 7 })
		local hpos = spot + UP * 0.6
		local move = dir
		local laid = 0
		local warnAt = 0
		local tickAt = 0
		local cd = {}
		local said = {}
		local flowEnd = 5.2
		local speed = 10 * (item.speedMul or 1)
		S.seq({
			{ 0.9, function()
				if S.alive(rec) then
					S.say(head, "BLUB BLUB!", hot, 1)
				end
			end },
		})
		S.loop(function(dt, t)
			if not S.alive(rec) then
				return false
			end
			-- la testa si muove solo dopo l'apertura del terreno
			local flowing = t >= 0.9 and t < flowEnd
			if flowing and head.Parent then
				local e = u.alive and G.nearestEnemy(u.team, hpos, 60)
				local want = e and G.flatDir(hpos, G.pos(e)) or move
				move = (move + (want - move) * math.min(1, dt * 2.5))
				move = Vector3.new(move.X, 0, move.Z)
				if move.Magnitude < 0.05 then
					move = dir
				end
				move = move.Unit
				local wig = Vector3.new(-move.Z, 0, move.X) * math.sin(t * 4.5) * 0.9
				local step = (move + wig) * speed * dt
				local np = S.ground(hpos + step) + UP * 0.6
				laid = laid + step.Magnitude
				hpos = np
				local pulse = 1 + 0.15 * math.sin(t * 14)
				head.Size = Vector3.new(3, 2.4, 3) * sz * pulse
				head.CFrame = CFrame.new(hpos)
				-- un pezzo di fiume ogni 2,4 studs
				if laid >= 2.4 and #rec.lava < 18 then
					laid = 0
					local g = S.ground(hpos)
					local seg = S.part({
						size = Vector3.new(4.4 * sz, 0.4, 3.2),
						cf = CFrame.lookAt(g + UP * 0.2, g + UP * 0.2 + move),
						color = (#rec.lava % 2 == 0) and hot or RED, neon = true, life = 9.5,
					})
					rec.lava[#rec.lava + 1] = { p = seg, pos = g }
				end
				-- avviso davanti alla testa: dove arrivera' fra 0,6 s
				if t >= warnAt then
					warnAt = t + 0.5
					S.warn(S.ground(hpos + move * 6), 3.5 * sz, 0.6, hot)
				end
			elseif t >= flowEnd and head.Parent then
				S.fx("poof", { pos = hpos, r = 3, c = Color3.fromRGB(90, 80, 80) })
				head:Destroy()
			end
			-- chi sta sulla lava calda brucia e saltella
			if t < flowEnd + 0.3 and t >= tickAt then
				tickAt = t + 0.2
				local spots = {}
				for i = 1, #rec.lava do
					spots[#spots + 1] = rec.lava[i].pos
				end
				if head.Parent then
					spots[#spots + 1] = hpos
				end
				for i = 1, #spots do
					local list = G.targets(u.team, spots[i], 2.6 * sz)
					for j = 1, #list do
						local o = list[j].u
						if t >= (cd[o] or 0) then
							cd[o] = t + 0.6
							S.hit(u, G.pos(o), 0.5, 3 * k, { fx = fx, knock = 0, bag = rec })
							G.knock(o, UP * 38 + G.flatDir(spots[i], G.pos(o)) * 12)
							if t >= (said[o] or 0) then
								said[o] = t + 1.4
								S.say(G.pos(o) + UP * 2, "AHI AHI!", Color3.fromRGB(255, 220, 150), 0.8)
							end
						end
					end
				end
			end
			return t < flowEnd + 0.4
		end, 8)

		-- 3) la lava si raffredda: roccia scura, e un pezzo su tre si alza come muro
		S.seq({
			{ flowEnd + 0.4, function()
				if not S.alive(rec) then
					return
				end
				local mid = rec.lava[math.max(1, math.floor(#rec.lava / 2))]
				if mid then
					S.fx("cloud", { c = Color3.fromRGB(170, 170, 170), pos = mid.pos + UP * 2, r = 8, time = 1.5 })
					S.say(mid.pos + UP * 3, "SSSSS...", Color3.fromRGB(220, 220, 220), 1.2)
				end
				for i = 1, #rec.lava do
					local seg = rec.lava[i]
					local p = seg.p
					if p.Parent then
						p.Material = Enum.Material.Slate
						p.Color = ROCK
						if i % 3 == 0 then
							local base = p.CFrame
							p.CanCollide = true
							p.CanQuery = true
							S.anim(0.5, function(a)
								if p.Parent then
									local hgt = 0.4 + 4.6 * S.ease.back(a)
									p.Size = Vector3.new(4.4 * sz, hgt, 2.4)
									p.CFrame = base + UP * (hgt / 2 - 0.2)
								end
							end)
						end
					end
				end
				S.shake(mid and mid.pos or spot, 1)
			end },
			{ flowEnd + 3.4, function()
				for i = 1, #rec.lava do
					local p = rec.lava[i].p
					if p.Parent then
						p.CanCollide = false
						S.fade(p, 0.8)
					end
				end
			end },
			{ flowEnd + 4.3, function()
				hold.alive = false
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			for _, seg in ipairs(rec.lava or {}) do
				if seg.p.Parent then
					seg.p.CanCollide = false
					S.fade(seg.p, 0.4)
				end
			end
		end,
	}
end
