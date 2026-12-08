-- ARCOBALENO (stella B): un ponte arcobaleno si dipinge da solo davanti a te, pezzo dopo pezzo;
-- ci scivoli sopra fino in cima e ti tuffi giu' sul nemico lasciando una scia di palline colorate.
-- Chi tocca la scia o sta dove atterri cambia colore a caso e gira stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(255, 60, 60),
		Color3.fromRGB(255, 150, 40),
		Color3.fromRGB(255, 230, 50),
		Color3.fromRGB(80, 220, 90),
		Color3.fromRGB(60, 150, 255),
		Color3.fromRGB(90, 80, 220),
		Color3.fromRGB(190, 90, 230),
	}
	local NSEG = 12

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local landR = math.clamp(6 * math.sqrt(sz), 5, 10)
		S.say(u.model, "CHE COLORI!", RAINBOW[3], 1)
		S.show("sparkle", u, { c = RAINBOW[5] })
		rec.bits = {}
		rec.segs = {}
		local start, apex, land

		-- 1) il ponte si dipinge pezzo dopo pezzo
		S.seq({
			{ 0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local home = G.pos(u)
				local e = S.enemy(u, 40)
				land = e and S.ground(G.pos(e)) or S.ground(home + dir * 20)
				local fwd = G.flatDir(home, land)
				local d = math.clamp((Vector3.new(land.X, 0, land.Z) - Vector3.new(home.X, 0, home.Z)).Magnitude, 10, 35)
				start = S.ground(home)
				apex = start + fwd * (d * 0.45) + UP * 14
				S.warn(land, landR, 2.0, RAINBOW[1])
				S.show("rainbow", apex, { c = RAINBOW[4], dur = 2.5 })
				local function arc(a)
					return start:Lerp(apex, a) + UP * (math.sin(a * math.pi * 0.5) - a) * 6
				end
				for i = 1, NSEG do
					G.after(i * 0.05, function()
						if not S.alive(rec) then
							return
						end
						local p1, p2 = arc((i - 1) / NSEG), arc(i / NSEG)
						local seg = S.part({
							size = Vector3.new(3.2, 0.35, (p2 - p1).Magnitude + 0.3),
							cf = CFrame.lookAt((p1 + p2) / 2, p2),
							color = RAINBOW[((i - 1) % #RAINBOW) + 1],
							neon = true,
							transp = 0.15,
							life = 4,
						})
						rec.bits[#rec.bits + 1] = seg
						rec.segs[#rec.segs + 1] = seg
						S.fx("pop", { pos = (p1 + p2) / 2, r = 1.5, c = seg.Color })
					end, "arcobaleno ponte")
				end
				rec.arc = arc
			end },
			-- 2) scivolata fino in cima
			{ 0.95, function()
				if not (S.alive(rec) and u.alive and rec.arc) then
					return
				end
				S.say(u.model, "WIII!", RAINBOW[2], 0.8)
				local nextPush = 0
				S.anim(0.85, function(a)
					if not u.alive then
						return
					end
					if a >= nextPush then
						nextPush = a + 0.12
						local want = rec.arc(math.min(1, S.ease.inOut(a) + 0.12)) + UP * 3
						local v = (want - G.pos(u)) / 0.11
						if v.Magnitude > 120 then
							v = v.Unit * 120
						end
						G.motion(u, "dash", v, 0.13)
					end
				end)
			end },
			-- 3) tuffo con la scia colorata
			{ 1.8, function()
				if not (S.alive(rec) and apex and land) then
					return
				end
				S.say(apex, "TUFFOOO!", RAINBOW[6], 0.8)
				local trail = {}
				local nextBall, nextPush, idx = 0, 0, 0
				S.anim(0.5, function(a)
					local p = apex:Lerp(land + UP * 2, a * a)
					if a >= nextBall and idx < 7 then
						nextBall = a + 0.14
						idx = idx + 1
						local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), pos = p, color = RAINBOW[idx], neon = true, life = 3.2 })
						trail[#trail + 1] = { part = ball, pos = p, born = G.now() }
						rec.bits[#rec.bits + 1] = ball
					end
					if u.alive and a >= nextPush then
						nextPush = a + 0.2
						local want = apex:Lerp(land + UP * 3, math.min(1, (a + 0.2) * (a + 0.2)))
						local v = (want - G.pos(u)) / 0.1
						if v.Magnitude > 140 then
							v = v.Unit * 140
						end
						G.motion(u, "dash", v, 0.12)
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					-- atterraggio: colore a caso e trottola
					S.fx("nova", { pos = land, r = landR, c = RAINBOW[math.random(1, #RAINBOW)] })
					S.show("confetti", land, { c = RAINBOW[1], c2 = RAINBOW[5] })
					local _, list = S.hit(u, land + UP, landR, 12 * k, { fx = item.fx, knock = 35, bag = rec })
					for i = 1, #list do
						local t = list[i].u
						S.status(t, "confuse", 2.5, 1, u)
						S.show("tint", t, { c = RAINBOW[math.random(1, #RAINBOW)], dur = 2.5 })
						S.show("glyphs", t, { tx = "@", c = RAINBOW[math.random(1, #RAINBOW)], mode = "spin", dur = 2 })
					end
					S.show("label", land + UP * 6, { tx = "SPLASH DI COLORI!", c = RAINBOW[3] })
					if u.alive then
						G.motion(u, "impulse", UP * 25)
					end
				end)
				-- la scia: ogni pallina diventa pericolosa 0,5 s dopo essere apparsa
				local touched = {}
				S.loop(function()
					if not S.alive(rec) then
						return false
					end
					local any = false
					local now = G.now()
					for i = 1, #trail do
						local tb = trail[i]
						if tb.part.Parent then
							any = true
							if now - tb.born >= 0.5 then
								for _, h in ipairs(G.targets(u.team, tb.pos, 2.2)) do
									local t = h.u
									if not touched[t] then
										touched[t] = true
										S.hitOne(u, t, 4 * k, { fx = item.fx, knock = 15, bag = rec })
										S.status(t, "confuse", 2, 1, u)
										S.show("tint", t, { c = tb.part.Color, dur = 2 })
										if t.model then
											S.say(t.model, "GIRA GIRA!", tb.part.Color, 0.9)
										end
									end
								end
							end
						end
					end
					return any or #trail < 7
				end, 4)
			end },
			-- 4) il ponte sparisce dal basso verso l'alto
			{ 2.6, function()
				for i, p in ipairs(rec.segs) do
					if p.Parent then
						G.after(i * 0.03, function()
							if p.Parent then
								S.fade(p, 0.3)
							end
						end, "arcobaleno via")
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
		end,
	}
end
