-- TRAPEZIO (stella I, move): ti aggrappi e voli dall'altra parte come sempre. Ma i trapezi del circo
-- restano a dondolare da soli! Sopra il nemico compaiono DUE TRAPEZI VUOTI, uno a destra e uno a
-- sinistra, tirati indietro come altalene. "OOOH...": la riga a terra si accende, poi si lanciano uno
-- contro l'altro e si scontrano proprio dove c'e' lui, "CLONG!". Tornano indietro, prendono piu' slancio
-- e al secondo scontro "TA-DAAN!": il nemico vola in aria tra i coriandoli, stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local ROPE = Color3.fromRGB(235, 225, 200)

	local function swing(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or RED, item.colors[2] or GOLD }
		local c = G.fxColor(item.fx, cols[2])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 10
		local pivot = P + UP * (L + 2.2)
		local sw = {}
		for i = 1, 2 do
			sw[i] = {
				s = (i == 1) and 1 or -1,
				bar = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.4, 0.4), color = cols[i], mat = "Metal", life = 3.6 }),
				r1 = S.part({ size = Vector3.new(0.12, L, 0.12), color = ROPE, mat = "Fabric", life = 3.6 }),
				r2 = S.part({ size = Vector3.new(0.12, L, 0.12), color = ROPE, mat = "Fabric", life = 3.6 }),
			}
		end
		local st = { th = 1.3, drop = 0 }
		S.loop(function(dt, t)
			if not sw[1].bar.Parent then
				return false
			end
			for i = 1, 2 do
				local q = sw[i]
				local th = st.th * q.s
				local down = (side * math.sin(th) - UP * math.cos(th))
				local B = pivot + down * L - UP * st.drop
				local up = -down
				local barCf = CFrame.lookAt(B, B + d, up) * CFrame.Angles(0, math.pi / 2, 0)
				q.bar.CFrame = barCf * CFrame.Angles(st.drop * 3 * q.s, 0, 0)
				for j = 1, 2 do
					local off = d * ((j == 1) and 1.4 or -1.4)
					local top, bot = pivot + off, B + off
					local rope = (j == 1) and q.r1 or q.r2
					if st.drop <= 0 then
						rope.CFrame = CFrame.lookAt((top + bot) / 2, bot) * CFrame.Angles(math.pi / 2, 0, 0)
					end
				end
			end
			return t < 3.5
		end, 3.6)
		local function rush(from, time, done)
			S.anim(time, function(a)
				st.th = from * math.cos(a * math.pi / 2)
			end, done)
		end
		local function back(to, time)
			S.anim(time, function(a)
				st.th = to * math.sin(a * math.pi / 2)
			end)
		end
		local function lane(time)
			S.part({ size = Vector3.new(1.4, 0.1, 2 * L * math.sin(1.3)), cf = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + side), color = c, neon = true, transp = 0.45, life = time })
			S.warn(P, 4, time, c)
		end
		S.say(pivot - UP * 3, "OOOH...", cols[2], 0.9)
		lane(0.9)
		S.seq({
			{ 0.9, function()
				rush(1.3, 0.35)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLONG!", c = c, size = 1.1 })
				S.fx("pop", { c = cols[2], pos = P + UP * 2, r = 2.5 })
				S.hit(u, P, 4, 5 * k, { knock = 4, fx = item.fx, bag = bag })
				back(1.5, 0.45)
				lane(0.9)
			end },
			{ 1.7, function()
				S.say(pivot - UP * 3, "AAAH...", cols[1], 0.6)
			end },
			{ 1.8, function()
				rush(1.5, 0.35)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TA-DAAN!", c = c, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[2], n = 18 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 9 * k, { knock = 10, up = 34, stun = 1, fx = item.fx, bag = bag })
				-- le corde si sganciano: i trapezi cadono girando
				S.anim(0.6, function(a)
					st.drop = a * a * 8
				end)
				for i = 1, 2 do
					S.fade(sw[i].r1, 0.3)
					S.fade(sw[i].r2, 0.3)
				end
			end },
			{ 2.9, function()
				for i = 1, 2 do
					S.fade(sw[i].bar, 0.4)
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
			swing(ps, item)
		end,
	}
end
