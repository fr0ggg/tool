-- SCOREGGIA (stella B): sopra la tua testa spunta un trombone che suona "PRRRROOOOT!" e la spinta
-- ti fa saltare in aria, lasciando un anello di fumo verde. Tre nuvolette puzzolenti partono piano
-- verso i nemici (prima chiare, poi verdi = pericolose): chi ci finisce dentro diventa verde,
-- tossisce "COF COF!" e scappa. Alla fine schiocchi le dita: una scintilla vola sulle nuvole
-- (cerchi arancioni) e scoppiano a catena in un BOOM puzzolente che lancia tutti in aria.
-- Se la scoreggia e' "di fuoco", o se una nuvola tocca un nemico che brucia, il BOOM arriva prima.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STINK = Color3.fromRGB(140, 200, 60)
	local PALE = Color3.fromRGB(210, 230, 170)
	local SPARK = Color3.fromRGB(255, 150, 40)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STINK)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local R = 3.4 * math.sqrt(sz)
		local p0 = G.pos(u)
		local g0 = S.ground(p0)

		-- 1) trombone e salto a propulsione
		local horn = S.prop("instrument", "trombone", { Color3.fromRGB(230, 190, 60) }, 2.2)
		S.place(horn, CFrame.new(p0 + UP * 4))
		S.anim(0.8, function(a)
			if horn.Parent then
				local q = G.pos(u) + UP * (4 + a)
				S.place(horn, S.face(q, dir) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.25))
			end
		end, function()
			if horn.Parent then
				S.fx("poof", { pos = S.cf(horn).Position, r = 1.5, c = PALE })
				S.remove(horn)
			end
		end)
		S.say(u.model, "PRRRROOOOT!", c, 1.4)
		G.motion(u, "impulse", UP * 45 + dir * 6)
		S.show("smoke", g0, { c = c, n = 10 })
		local ring = {}
		for i = 1, 6 do
			local ang = i / 6 * math.pi * 2
			ring[i] = S.part({ size = Vector3.new(1.6, 1.6, 1.6), shape = "Ball", color = c, transp = 0.4, pos = g0 + UP, life = 1.2 })
			S.fly(ring[i], g0 + UP, g0 + UP * 0.8 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 5, 0.6, 0.5, function()
				S.fade(ring[i], 0.5)
			end)
		end

		-- 2) tre nuvolette che inseguono i nemici
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local clouds = {}
		for i = 1, 3 do
			local cl = { pos = g0 + UP * 1.5 + side * ((i - 2) * 2), balls = {}, seen = {}, toxic = false, gone = false }
			for j = 1, 3 do
				cl.balls[j] = S.part({ size = Vector3.new(R * 1.2, R * 1.0, R * 1.2), shape = "Ball", color = PALE, transp = 0.45, life = 8 })
			end
			clouds[i] = cl
		end
		local coughed = {} -- tosse: al massimo una volta al secondo a testa (anche con piu' nuvole)
		local exploded = false
		local function ignite(early)
			if exploded then
				return
			end
			exploded = true
			if u.alive and u.model then
				S.say(u.model, early and "OH NO, FUOCO!" or "SCHIOCC!", SPARK, 1)
			end
			for i = 1, #clouds do
				local cl = clouds[i]
				if not cl.gone then
					S.warn(S.ground(cl.pos), R + 1.5, 0.8, SPARK)
				end
			end
			local spark = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = SPARK, neon = true, pos = G.pos(u) + UP * 2, life = 1 })
			S.fly(spark, G.pos(u) + UP * 2, clouds[2].pos, 0.6, 3, function()
				S.remove(spark)
			end)
			for i = 1, #clouds do
				S.seq({
					{ 0.8 + (i - 1) * 0.2, function()
						local cl = clouds[i]
						for j = 1, #cl.balls do
							S.remove(cl.balls[j])
						end
						if cl.gone or not S.alive(rec) then
							cl.gone = true
							return
						end
						cl.gone = true
						local at = cl.pos
						S.fx("blast", { pos = at, r = R + 1.5, c = SPARK })
						S.show("smoke", at, { c = c, n = 8 })
						local list = G.targets(u.team, at, R + 1.5)
						S.boom(u, at, R + 1.5, 7 * k, { knock = 20, c = c, fx = item.fx, bag = rec })
						for j = 1, #list do
							G.knock(list[j].u, UP * 60 + G.flatDir(at, G.pos(list[j].u)) * 15)
						end
						S.show("label", at + UP * 3, { tx = "BOOM!", c = c })
					end },
				})
			end
		end

		S.loop(function(dt, tt)
			if not S.alive(rec) then
				for i = 1, #clouds do
					for j = 1, #clouds[i].balls do
						S.remove(clouds[i].balls[j])
					end
				end
				return false
			end
			local any = false
			for i = 1, #clouds do
				local cl = clouds[i]
				if not cl.gone then
					any = true
					-- diventa verde (pericolosa) dopo 0,6 s
					if not cl.toxic and tt >= 0.6 then
						cl.toxic = true
						for j = 1, #cl.balls do
							cl.balls[j].Color = c
						end
					end
					-- insegue piano il nemico piu' vicino (finche' non scoppia)
					if not exploded then
						local e = G.nearestEnemy(u.team, cl.pos, 30)
						local goal = e and G.pos(e) or (cl.pos + dir * 3)
						local d = Vector3.new(goal.X - cl.pos.X, 0, goal.Z - cl.pos.Z)
						if d.Magnitude > 0.5 then
							cl.pos = cl.pos + d.Unit * math.min(d.Magnitude, 8 * (item.speedMul or 1) * dt)
						end
						cl.pos = Vector3.new(cl.pos.X, S.ground(cl.pos).Y + 1.5, cl.pos.Z)
					end
					for j = 1, #cl.balls do
						local b = cl.balls[j]
						if b.Parent then
							local ang = tt * 1.5 + j * 2.1 + i
							b.CFrame = CFrame.new(cl.pos + Vector3.new(math.cos(ang), math.sin(tt * 3 + j) * 0.3, math.sin(ang)) * (R * 0.35))
						end
					end
					-- chi e' dentro tossisce e scappa (al massimo una volta al secondo)
					if cl.toxic and not exploded then
						local list = G.targets(u.team, cl.pos, R)
						local now = G.now()
						for j = 1, #list do
							local o = list[j].u
							if not coughed[o] or now - coughed[o] > 1 then
								coughed[o] = now
								S.hitOne(u, o, 1.5 * k, { knock = 0, fx = item.fx, bag = rec })
								S.status(o, "slow", 1.2, 0.5, u)
								S.show("tint", o, { c = c, dur = 1 })
								G.knock(o, G.flatDir(cl.pos, G.pos(o)) * 30 + UP * 5)
								S.say(G.pos(o) + UP * 3, "COF COF!", c, 0.7)
								if G.has(o, "burn") or (o.element == "fire") then
									ignite(true)
								end
							end
						end
					end
				end
			end
			-- 3) la scintilla: col fuoco prima, se no alla fine
			if not exploded and tt >= ((item.fx and item.fx.fire) and 3 or 5) then
				ignite(false)
			end
			return any
		end, 8)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7.5
			rec.expires = G.now() + 7.5
			local u = S.owner(rec)
			run(rec, dir or S.dir(u))
		end,
	}
end
