-- FULMINE (stella A): il cielo si oscura sopra il nemico e le nuvole lampeggiano (cinematica).
-- Cadono 5 fulmini che saltano a catena da un nemico all'altro: ogni salto si vede prima
-- (scintilla dalla botta di prima + cerchio a terra). L'ultimo e' enorme e lascia un cratere
-- elettrico che fulmina chi ci entra, poi il cielo si schiarisce.
return function(G, S)
	local YEL = Color3.fromRGB(255, 240, 90)
	local DARK = Color3.fromRGB(45, 45, 62)
	local UP = Vector3.new(0, 1, 0)

	-- effetti del modificatore senza quelli che rimbalzano da soli (fuori dal tetto dei danni)
	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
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
		local c = G.fxColor(item.fx, YEL)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local nBolts = math.clamp(4 + math.floor(item.count or 1), 5, 8)
		local e = S.enemy(u, 60)
		local center = e and S.ground(G.pos(e)) or S.ground(spot + dir * 12)
		local hold = keeper(rec, center, 1.3 + nBolts * 0.75 + 4.2)
		local skyH = 24

		-- 1) le nuvole scure arrivano e seguono il punto dove cadra' il prossimo fulmine
		local clouds = {}
		for i = 1, 5 do
			local a = (i / 5) * math.pi * 2
			local off = Vector3.new(math.cos(a) * 6 * sz, (i % 2) * 1.5, math.sin(a) * 6 * sz)
			if i == 5 then
				off = Vector3.new(0, 2, 0)
			end
			clouds[i] = { p = S.part({ size = Vector3.new(10, 6.5, 10) * sz, shape = "Ball", color = DARK, transp = 1, life = 12 }), off = off }
		end
		local state = { focus = center, cloud = center + UP * skyH, flash = 0, crater = nil, done = false }
		S.say(center + UP * (skyH - 3), "BRRROOOM...", Color3.fromRGB(200, 200, 255), 1.4)
		S.fx("cloud", { c = DARK, pos = center + UP * skyH, r = 12 * sz, time = 3 + nBolts * 0.75 })

		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.cine(u, {
			title = "TEMPESTA!",
			c = YEL,
			shots = {
				{ from = G.pos(u) - dir * 5 + UP * 2, at = center + UP * skyH, t = 1.0, fov = 70 },
				{ from = center + side * 22 + UP * 6, at = center + UP * 5, t = 1.1, fov = 60 },
			},
		})

		-- ciclo delle nuvole (e del cratere alla fine)
		local craterTick = 0
		S.loop(function(dt, t)
			if not S.alive(rec) or state.done then
				for i = 1, #clouds do
					if clouds[i].p.Parent then
						S.fade(clouds[i].p, 0.6)
					end
				end
				if state.crater and state.crater.Parent then
					S.fade(state.crater, 0.4)
				end
				return false
			end
			state.cloud = state.cloud:Lerp(state.focus + UP * skyH, math.min(1, dt * 3))
			state.flash = math.max(0, state.flash - dt)
			local fade = math.min(1, t / 1.0)
			for i = 1, #clouds do
				local cl = clouds[i]
				local wob = Vector3.new(math.sin(t * 1.3 + i) * 0.8, math.sin(t * 2 + i) * 0.4, math.cos(t * 1.1 + i) * 0.8)
				cl.p.CFrame = CFrame.new(state.cloud + cl.off + wob)
				cl.p.Transparency = 1 - 0.85 * fade
				if state.flash > 0 and math.floor(t * 20) % 2 == 0 then
					cl.p.Color = Color3.fromRGB(220, 220, 255)
				else
					cl.p.Color = DARK
				end
			end
			-- cratere elettrico: attivo dopo 0,5 s, fulmina chi c'e' dentro ogni 0,5 s
			local cr = state.crater
			if cr and cr.Parent then
				cr.Transparency = 0.25 + 0.3 * math.abs(math.sin(t * 9))
				if t >= state.craterLive and t >= craterTick then
					craterTick = t + 0.5
					local n = S.hit(u, state.craterPos, 6 * sz, 3 * k, { fx = fx, stun = 0.3, knock = 10, bag = rec })
					if n > 0 then
						S.say(state.craterPos + UP * 2, "ZZZT!", c, 0.5)
					end
					local a = math.random() * math.pi * 2
					S.fx("bolt", { c = c, from = state.craterPos + Vector3.new(math.cos(a), 0.3, math.sin(a)) * 5 * sz, to = state.craterPos + UP * 0.3 })
				end
				if t >= state.craterEnd then
					state.done = true
				end
			end
			return true
		end, 14)

		-- 2) i fulmini a catena
		local prev = nil
		local lastT = nil
		local steps = {}
		for i = 1, nBolts do
			local last = i == nBolts
			local at = 1.3 + (i - 1) * 0.75
			steps[#steps + 1] = { at, function()
				if not S.alive(rec) then
					return
				end
				-- prossimo bersaglio: un nemico diverso dall'ultimo vicino al punto di prima
				local from = prev or center
				local list = G.targets(u.team, from, 30)
				local pick = nil
				for j = 1, #list do
					if list[j].u ~= lastT then
						pick = list[j].u
						break
					end
				end
				pick = pick or (list[1] and list[1].u)
				if not pick and u.alive then
					-- nessuno vicino al salto di prima: il nemico piu' vicino a chi ha creato la tempesta
					pick = S.enemy(u, 50)
				end
				local point
				if pick then
					point = S.ground(G.pos(pick))
				else
					local a = math.random() * math.pi * 2
					local base = u.alive and S.front(u, 14) or center
					point = S.ground(base + Vector3.new(math.cos(a), 0, math.sin(a)) * 5)
				end
				lastT = pick
				local r = (last and 7 or 4.5) * sz
				local warnT = last and 0.9 or 0.6
				state.focus = point
				state.flash = warnT
				S.warn(point, r, warnT, c)
				if prev then
					-- la scintilla che salta: si vede da dove arriva il prossimo
					S.fx("line", { c = c, from = prev + UP * 1.5, to = point + UP * 1.5, w = 0.3 })
				end
				if last then
					S.say(point + UP * 3, "OCCHIO AL CIELO!", YEL, 0.9)
				end
				G.after(warnT, function()
					if not S.alive(rec) then
						return
					end
					S.fx("bolt", { big = last, c = c, from = state.cloud, to = point })
					S.flash(point, c, r + 2)
					S.hit(u, point, r, (last and 12 or 6) * k, { fx = fx, stun = last and 0.8 or 0.4, knock = last and 45 or 15, bag = rec })
					S.say(point + UP * 2, last and "KA-BOOOM!" or "ZAP!", YEL, 0.7)
					if last then
						S.shake(point, 2)
						S.fx("crater", { pos = point, r = 6 * sz })
						local disc = S.part({
							size = Vector3.new(0.3, 12 * sz, 12 * sz),
							cf = CFrame.new(point + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2),
							shape = "Cylinder", color = c, neon = true, transp = 0.4, life = 5,
						})
						S.warn(point, 6 * sz, 0.5, c)
						-- tempi del cratere misurati sul ciclo delle nuvole
						state.craterPos = point
						state.craterLive = (at + warnT) + 0.5
						state.craterEnd = (at + warnT) + 3.3
						state.crater = disc
					end
				end, "fulmine")
				prev = point
			end }
		end
		S.seq(steps)

		-- 3) il cielo si schiarisce: fine dell'idea
		S.seq({
			{ 1.3 + nBolts * 0.75 + 3.6, function()
				state.done = true
				hold.alive = false
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			run(rec, spot or S.front(u, 12), dir or S.dir(u))
		end,
	}
end
