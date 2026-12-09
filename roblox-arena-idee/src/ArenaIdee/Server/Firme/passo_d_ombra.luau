-- PASSO D'OMBRA (stella G, movimento): sparisci e riappari piu' in la' come sempre. Ma lungo la strada
-- restano tre ECHI D'OMBRA, sagome nere di te che sfarfallano. Sotto il nemico si accende un cerchio
-- viola, gli echi si girano tutti verso di lui ("...") e scattano uno dopo l'altro da tre lati diversi
-- attraversandolo; alla fine si fondono sopra di lui in uno scoppio scuro: "OMBRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADOW = Color3.fromRGB(25, 15, 40)
	local VIOLET = Color3.fromRGB(150, 70, 255)

	local function echoes(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local me = S.ground(G.pos(u))
		local spots = { me - d * 7 + side * 5, me - d * 13, me - d * 7 - side * 5 }
		local list = {}
		for i = 1, 3 do
			local p = S.ground(spots[i])
			list[i] = {
				pos = p,
				body = S.part({ size = Vector3.new(1.8, 3.2, 1), color = SHADOW, transp = 1, life = 3.2 }),
				head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SHADOW, transp = 1, life = 3.2 }),
				face = d,
			}
		end
		local vis = 0
		S.loop(function(dt, t)
			if not list[1].body.Parent then
				return false
			end
			for i = 1, 3 do
				local ec = list[i]
				local cf = S.face(ec.pos + UP * 2.6, ec.face)
				ec.body.CFrame = cf
				ec.head.CFrame = cf * CFrame.new(0, 2.3, 0)
				local tr = 1 - vis * (0.65 + 0.2 * math.sin(t * 30 + i))
				ec.body.Transparency = tr
				ec.head.Transparency = tr
			end
			return t < 3.2
		end, 3.3)
		S.anim(0.3, function(a)
			vis = a
		end)
		local e = S.enemy(u, 60)
		if not e then
			S.seq({ { 1, function()
				S.anim(0.4, function(a)
					vis = 1 - a
				end)
			end } })
			return
		end
		local P
		S.seq({
			{ 0.3, function()
				P = S.ground(G.pos(e))
				S.warn(P, 4.5, 1.6, c)
				for i = 1, 3 do
					list[i].face = G.flatDir(list[i].pos, P)
					S.say(list[i].head, "...", c, 0.6)
				end
			end },
		})
		-- gli scatti, uno per eco
		for i = 1, 3 do
			G.after(0.9 + (i - 1) * 0.25, function()
				local ec = list[i]
				if not (u.alive and P and ec.body.Parent) then
					return
				end
				local from = ec.pos
				local dir = G.flatDir(from, P)
				local to = P + dir * 5
				local seen, prev = {}, from + UP * 2.6
				S.fx("blink", { c = c, from = from + UP * 2, to = to + UP * 2 })
				S.anim(0.25, function(a)
					ec.pos = from:Lerp(to, a)
					local now = ec.pos + UP * 2.6
					if u.alive then
						S.sweep(u, prev, now, 2.5, 4 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					end
					prev = now
				end, function()
					ec.pos = S.ground(P + dir * 2)
					ec.face = -dir
				end)
			end, "eco d'ombra")
		end
		S.seq({
			{ 1.9, function()
				if not (u.alive and P) then
					return
				end
				S.fx("nova", { c = c, pos = P + UP * 2, r = 5 })
				S.show("smoke", P + UP * 2, { c = SHADOW, n = 6 })
				S.show("label", P + UP * 6, { tx = "OMBRA!", c = c, size = 1.3 })
				S.hit(u, P, 4.5, 6 * k, { knock = 25, up = 15, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					vis = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			echoes(ps, item)
		end,
	}
end
