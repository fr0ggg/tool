-- YODEL (stella K, aura): il richiamo che spinge via tutti resta. In piu' ai due lati del nemico spuntano da
-- terra DUE MONTAGNE con la cima innevata. Il tuo "IU-LA-IIII!" parte come un anello di suono, sbatte sulla
-- prima montagna e rimbalza sull'altra, avanti e indietro, sempre piu' piccolo: "LA-IIII...", "...IIII",
-- "...iii". A ogni passaggio l'eco spinge il nemico verso l'altra montagna, come una pallina. Alla fine le
-- due montagne rispondono insieme: "IU-HUUU!", due anelli si scontrano su di lui e lo lanciano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(110, 140, 95)
	local SNOW = Color3.fromRGB(250, 250, 255)
	local RED = Color3.fromRGB(220, 50, 50)
	local MH, HZ = 8, 3.2

	local function ringCF(p, v)
		return CFrame.lookAt(p, p + v) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function call(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or ROCK
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local A = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (A + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = { P + side * 7.5, P - side * 7.5 }
		local life = 3.2
		local mt = {}
		for i = 1, 2 do
			local o = { y = -MH, at = M[i], face = (i == 1) and -side or side, bits = {} }
			local capZ = HZ * 2.2 / MH
			local specs = {
				{ Vector3.new(4, MH, HZ), CFrame.new(0, MH / 2, -HZ / 2), cR },
				{ Vector3.new(4, MH, HZ), CFrame.new(0, MH / 2, HZ / 2) * CFrame.Angles(0, math.pi, 0), cR },
				{ Vector3.new(4.1, 2.2, capZ), CFrame.new(0, MH - 1.1, -capZ / 2), SNOW },
				{ Vector3.new(4.1, 2.2, capZ), CFrame.new(0, MH - 1.1, capZ / 2) * CFrame.Angles(0, math.pi, 0), SNOW },
			}
			for j = 1, 4 do
				o.bits[j] = { p = S.part({ shape = "Wedge", size = specs[j][1], color = specs[j][3], mat = (j < 3) and "Grass" or "Snow", life = life }), off = specs[j][2] }
			end
			mt[i] = o
		end
		S.loop(function(dt, t)
			if not mt[1].bits[1].p.Parent then
				return false
			end
			for i = 1, 2 do
				local o = mt[i]
				local base = CFrame.lookAt(o.at + UP * o.y, o.at + UP * o.y + o.face)
				for j = 1, 4 do
					o.bits[j].p.CFrame = base * o.bits[j].off
				end
			end
			return t < life - 0.1
		end, life)
		for i = 1, 2 do
			S.anim(0.35, function(a)
				mt[i].y = -MH * (1 - S.ease.out(a))
			end)
		end
		local lane = S.part({ size = Vector3.new(15, 0.1, 3), cf = S.face(P + UP * 0.1, d), color = c, neon = true, transp = 0.6, life = 1.4 })
		S.warn(P, 4, 1.6, c)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = SNOW, neon = true, transp = 0.35, life = life })
		local function fly(a, b, t, size, dmg, done)
			local seen = {}
			local prev = a
			local v = G.flatDir(a, b)
			S.anim(t, function(x)
				local p = a:Lerp(b, x)
				if ring.Parent then
					ring.Size = Vector3.new(0.3, size, size)
					ring.CFrame = ringCF(p, v)
				end
				if dmg > 0 and u.alive then
					S.sweep(u, prev, p, size / 2, dmg, { knock = 18, fx = item.fx, bag = bag }, seen)
				end
				prev = p
			end, done)
		end
		local H = UP * 2.5
		local words = { "LA-IIII...", "...IIII", "...iii" }
		S.say(u.model, "IU-LA-IIII!", c, 0.7)
		S.seq({
			{ 0.2, function() fly(A + UP * 3, M[1] + H, 0.4, 4.5, 0) end },
			{ 0.6, function()
				S.show("label", M[1] + UP * (MH + 2), { tx = words[1], c = SNOW, size = 1 })
				fly(M[1] + H, M[2] + H, 0.4, 4, 3 * k)
			end },
			{ 1.0, function()
				S.show("label", M[2] + UP * (MH + 2), { tx = words[2], c = SNOW, size = 0.8 })
				fly(M[2] + H, M[1] + H, 0.35, 3.4, 2.5 * k)
			end },
			{ 1.35, function()
				S.show("label", M[1] + UP * (MH + 2), { tx = words[3], c = SNOW, size = 0.6 })
				fly(M[1] + H, M[2] + H, 0.3, 2.8, 2 * k, function()
					S.fade(ring, 0.2)
				end)
				S.fade(lane, 0.3)
			end },
			{ 1.75, function()
				S.warn(P, 4, 0.75, Color3.fromRGB(255, 70, 60))
				for i = 1, 2 do
					S.show("bubble", M[i] + UP * (MH + 1), { tx = "IU-HUUU!", c = c })
				end
			end },
			{ 2.2, function()
				for i = 1, 2 do
					local r2 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = SNOW, neon = true, transp = 0.3, life = 0.8 })
					local from, to = M[i] + H, P + H
					local v = G.flatDir(from, to)
					S.anim(0.3, function(x)
						if r2.Parent then
							r2.CFrame = ringCF(from:Lerp(to, x), v)
						end
					end, function()
						S.fade(r2, 0.15)
					end)
				end
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "IU-HUUU!", c = c, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = SNOW, n = 6, r = 3 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 7 * k, { knock = 6, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				for i = 1, 2 do
					S.anim(0.4, function(a)
						mt[i].y = -MH * a
					end)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				call(ps, item)
			end, "yodel")
		end,
	}
end
