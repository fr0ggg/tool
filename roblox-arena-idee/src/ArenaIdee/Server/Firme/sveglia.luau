-- SVEGLIA (stella D, bomba): la sveglia cade davanti a te e va a saltelli verso il nemico piu' vicino.
-- Prima di ogni saltello le due campanelle vibrano sempre piu' forte ("trin..." -> "TRRRIIIN!!"): un
-- anello di suono (avviso a terra) fa tappare le orecchie e saltellare chi c'e' dentro. Al terzo trillo
-- la sveglia salta altissima e ricade sul nemico (cerchio d'avviso): onda che stordisce, "SVEGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELL = Color3.fromRGB(255, 215, 90)
	local TEXTS = { "trin...", "TRIIIN!", "TRRRIIIN!!" }

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(230, 50, 50))
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local R = math.clamp((item.p and item.p.radius) or 13, 8, 16) * sz
		local h = 2.4 * sz
		local clock = S.model(item, { height = h })
		local pos = S.ground(spot)
		local shake, lift = 0, 0
		local parts = {}
		for i = 1, 2 do
			parts[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = BELL, mat = "Metal", life = 7 })
		end
		parts[3] = S.part({ size = Vector3.new(0.25, 0.9, 0.25) * sz, color = Color3.fromRGB(60, 60, 60), mat = "Metal", life = 7 })
		-- la sveglia trema e le campanelle sbattono contro il martelletto
		S.loop(function(dt, t)
			if not (S.alive(rec) and clock.Parent) then
				S.remove(clock)
				for i = 1, 3 do
					S.remove(parts[i])
				end
				return false
			end
			local wob = math.sin(t * 55) * shake
			local cf = CFrame.new(pos + UP * lift) * CFrame.Angles(0, 0, wob * 0.3)
			S.place(clock, cf)
			local top = cf * CFrame.new(0, h + 0.35 * sz, 0)
			parts[1].CFrame = top * CFrame.new(-0.6 * sz, wob * 0.6, 0)
			parts[2].CFrame = top * CFrame.new(0.6 * sz, -wob * 0.6, 0)
			parts[3].CFrame = top * CFrame.Angles(0, 0, math.sin(t * 70) * shake * 3)
			return true
		end, 8)

		-- tre trilli, ognuno piu' forte e piu' largo, con un saltello verso il nemico
		for i = 1, 3 do
			local t0 = 0.3 + (i - 1) * 1.1
			local r = R * (0.3 + i * 0.15)
			S.seq({
				{ t0, function()
					if not S.alive(rec) then
						return
					end
					shake = 0.12 * i
					S.warn(pos, r, 0.6, BELL)
					S.say(clock, TEXTS[i], BELL, 0.6)
				end },
				{ t0 + 0.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("ring", pos, { c = BELL, r = r })
					local _, list = S.hit(u, pos, r, 3 * k, { knock = 8, fx = item.fx, bag = rec })
					for j = 1, #list do
						G.knock(list[j].u, UP * (18 + i * 6))
						S.show("glyphs", list[j].u, { tx = "!!", c = BELL, mode = "spin", dur = 0.8 })
						if i == 3 then
							S.status(list[j].u, "confuse", 1, 1, u)
						end
					end
					shake = 0.03
					-- saltello verso il nemico
					local e = S.enemy(u, 40)
					local to = e and G.flatDir(pos, G.pos(e)) or dir
					local from = pos
					local dest = S.ground(pos + to * 3.5)
					S.anim(0.35, function(a)
						pos = from:Lerp(dest, a)
						lift = math.sin(a * math.pi) * 2
					end)
				end },
			})
		end

		-- finale: salta in alto e ricade sul nemico
		S.seq({
			{ 3.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local land = S.ground(e and G.pos(e) or (pos + dir * 6))
				local rr = R * 0.55
				local from = pos
				shake = 0.25
				S.warn(land, rr, 0.8, c)
				S.say(clock, "SVEGLIAAA!", c, 0.8)
				S.anim(0.8, function(a)
					pos = from:Lerp(land, a)
					lift = math.sin(a * math.pi) * 14
				end, function()
					lift = 0
					shake = 0
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.boom(u, land + UP, rr, 12 * k, { knock = 40, stun = 1.2, fx = item.fx, c = c, bag = rec })
					S.shake(land, 1.5)
					S.show("label", land + UP * 4, { tx = "SVEGLIA!", c = BELL })
					S.fade(clock, 0.6)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot or S.front(u, 6), dir or S.dir(u))
		end,
	}
end
