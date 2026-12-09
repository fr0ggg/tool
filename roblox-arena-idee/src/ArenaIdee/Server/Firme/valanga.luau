-- VALANGA (stella C): alle spalle del nemico piu' vicino la terra si gonfia e spunta una montagna
-- innevata che trema ("RRRUMBLE..."). Una fila di cerchi azzurri segna la discesa; poi dalla cima si
-- stacca un muro di neve con tre palle che rotolano davanti e corre giu' verso di te. Chi viene travolto
-- resta SEPOLTO fino al collo in un mucchio di neve (bloccato); poi il mucchio scoppia in fiocchi e la
-- montagna sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(160, 215, 255)
	local ROCK = Color3.fromRGB(120, 125, 135)

	-- il nemico resta sepolto con la testa fuori
	local function bury(u, t, k, c, bag)
		local p = S.ground(G.pos(t))
		local mound = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), cf = CFrame.new(p), color = SNOW, mat = "Snow", life = 2.4 })
		S.anim(0.3, function(a)
			if mound.Parent then
				mound.Size = Vector3.new(5, 4, 5) * (0.4 + 0.6 * a)
				mound.CFrame = CFrame.new(p + UP * (0.4 * a))
			end
		end)
		S.status(t, "glue", 1.8, 1, u)
		S.show("label", t, { tx = "SEPOLTO!", c = c })
		S.seq({
			{ 1.8, function()
				S.remove(mound)
				S.fx("poof", { pos = p + UP, r = 3, c = SNOW })
				S.show("props", p + UP, { c = SNOW, n = 8, mode = "ball" })
				if t.alive and u.alive then
					S.hit(u, p, 2.5, 4 * k, { knock = 35, up = 20, fx = { ice = true }, bag = bag })
				end
			end },
		})
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local e = S.enemy(u, 45)
		local target = e and S.ground(G.pos(e)) or S.ground(spot + dir * 8)
		local fall = e and G.flatDir(G.pos(u), G.pos(e)) or dir
		local top = S.ground(target + fall * 13 * sz)
		local stop = S.ground(target - fall * 9)
		local side = Vector3.new(-fall.Z, 0, fall.X)

		-- 1) la montagna spunta da terra (pendio verso il nemico)
		local mW, mH, mD = 14 * sz, 10 * sz, 10 * sz
		local hill = S.part({ shape = "Wedge", size = Vector3.new(mW, mH, mD), color = SNOW, mat = "Snow", life = 7 })
		local cliff = S.part({ size = Vector3.new(mW * 0.6, mH * 0.5, 2), color = ROCK, mat = "Slate", life = 7 })
		local hillCf = S.face(top + fall * (mD * 0.3), -fall)
		S.anim(0.8, function(a)
			local y = -mH / 2 + mH * S.ease.out(a)
			if hill.Parent then
				hill.CFrame = hillCf + UP * y + side * (math.sin(a * 40) * 0.3)
				cliff.CFrame = hillCf * CFrame.new(0, -mH * 0.25, mD / 2 + 0.5) + UP * y
			end
		end)
		S.fx("uproot", { pos = top, r = 6 })
		S.shake(top, 1.5)
		S.say(top + UP * (mH + 2), "RRRUMBLE...", c, 1.4)
		-- la strada della valanga si accende
		for i = 0, 4 do
			S.warn(top:Lerp(stop, i / 4), 4.5 * sz, 1.1, c)
		end

		-- 2) il muro di neve si stacca e scende
		S.seq({
			{ 1.1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", top + UP * (mH + 1), { tx = "VALANGA!", c = c })
				local wall = S.part({ size = Vector3.new(mW * 0.9, 4 * sz, 3), color = SNOW, mat = "Snow", life = 2 })
				local balls = {}
				for i = 1, 3 do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * sz, color = SNOW, mat = "Snow", life = 2 })
				end
				local seen = {}
				local from = top + UP * (mH * 0.5)
				local prev = from
				S.anim(1, function(a)
					local p = from:Lerp(stop + UP * 2 * sz, a)
					if wall.Parent then
						wall.CFrame = S.face(p, -fall) * CFrame.Angles(-a * 0.3, 0, 0)
					end
					for i = 1, 3 do
						if balls[i].Parent then
							local bp = p - fall * 2.2 + side * ((i - 2) * mW * 0.3)
							balls[i].CFrame = CFrame.new(bp) * CFrame.Angles(a * 25, 0, 0)
						end
					end
					if u.alive then
						local hits = S.sweep(u, prev, p, mW * 0.45, 12 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
						for j = 1, #hits do
							bury(u, hits[j], k, c, rec)
						end
					end
					prev = p
				end, function()
					S.remove(wall)
					for i = 1, 3 do
						S.remove(balls[i])
					end
					S.fx("poof", { pos = stop + UP, r = 6, c = SNOW })
					S.show("props", stop + UP * 2, { c = SNOW, n = 10, mode = "ball" })
				end)
			end },
			-- 3) la montagna sprofonda
			{ 3.6, function()
				local base = hill.Parent and hill.CFrame or hillCf
				local base2 = cliff.Parent and cliff.CFrame or hillCf
				S.anim(0.8, function(a)
					if hill.Parent then
						hill.CFrame = base - UP * (mH * a)
						cliff.CFrame = base2 - UP * (mH * a)
					end
				end, function()
					S.remove(hill)
					S.remove(cliff)
				end)
				S.fx("poof", { pos = top, r = 5, c = SNOW })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local u = S.owner(rec)
			spot = spot or S.front(u, 6)
			dir = dir or S.dir(u)
			-- prima trema la terra ai tuoi piedi, poi si sceglie il nemico
			S.fx("thud", { pos = S.ground(G.pos(u)), r = 4 })
			S.say(u.model, "SENTI CHE FREDDO?", ICE, 0.8)
			S.seq({
				{ 0.3, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir)
					end
				end },
			})
		end,
	}
end
