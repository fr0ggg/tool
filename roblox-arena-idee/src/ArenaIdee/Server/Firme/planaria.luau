-- PLANARIA (stella S, summon): i due vermi piatti che mordicchiano restano. In piu' ogni tanto il primo fa
-- vedere il superpotere delle planarie vere: scivola davanti al nemico, si allunga, si stringe in mezzo da
-- sola e "PLOP!": sono due! A ognuna ricresce la testolina con gli occhietti storti, "RICRESCO!". Poi di nuovo,
-- "PLOP! PLOP!": sono quattro, e si mettono ai quattro angoli attorno al nemico (il cerchio e' l'avviso).
-- Una alla volta gli saltano addosso, "PIF! PAF! POF! PUF!", e alla fine tutte insieme: "TUTTE IN UNA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 105, 70)
	local BEIGE = Color3.fromRGB(225, 205, 165)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function show(rec, me, t)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BROWN
		local cL = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, cL)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		S.hold(me, 3.6)
		-- 4 planarie di pezzi: due dischi piatti + due occhietti (bianco e pupilla)
		local w = {}
		for i = 1, 4 do
			local q = { on = (i == 1), pos = M, f = d, len = 3, hop = 0 }
			q.front = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), color = cB, transp = 1, life = L })
			q.back = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = cL, transp = 1, life = L })
			q.eyes = {}
			for j = 1, 2 do
				q.eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = WHITE, transp = 1, life = L })
				q.eyes[j + 2] = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = BLACK, transp = 1, life = L })
			end
			w[i] = q
		end
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		S.loop(function(dt, tt)
			if not w[1].front.Parent then
				return false
			end
			for i = 1, 4 do
				local q = w[i]
				local tr = q.on and 0 or 1
				local s = Vector3.new(-q.f.Z, 0, q.f.X)
				local base = q.pos + UP * (0.25 + q.hop) + s * math.sin(tt * 6 + i) * 0.12
				local l = q.len
				local fp = base + q.f * l * 0.22
				local bp = base - q.f * l * 0.22
				q.front.Size = Vector3.new(0.35, l * 0.55, l * 0.55)
				q.back.Size = Vector3.new(0.3, l * 0.5, l * 0.5)
				q.front.CFrame = CFrame.new(fp) * flat
				q.back.CFrame = CFrame.new(bp) * flat
				q.front.Transparency = tr
				q.back.Transparency = tr
				for j = 1, 2 do
					local sj = (j == 1) and -1 or 1
					local ep = fp + q.f * l * 0.12 + s * sj * 0.28 + UP * 0.3
					q.eyes[j].CFrame = CFrame.new(ep)
					q.eyes[j + 2].CFrame = CFrame.new(ep + UP * 0.12 - s * sj * 0.1)
					q.eyes[j].Transparency = tr
					q.eyes[j + 2].Transparency = tr
				end
			end
			return me.alive and S.alive(rec)
		end, L)
		local function move(q, to, time, arc, done)
			local from = q.pos
			S.anim(time, function(a)
				q.pos = from:Lerp(to, a)
				q.hop = (arc or 0) * math.sin(a * math.pi)
			end, done)
		end
		local function grow(q, a0, a1, time)
			S.anim(time, function(a)
				q.len = a0 + (a1 - a0) * a
			end)
		end
		-- divide q in due: la nuova nasce dalla meta' di dietro
		local function split(q, n, offs)
			grow(q, q.len, 5, 0.2)
			G.after(0.25, function()
				local r = w[n]
				r.on = true
				r.f = q.f
				r.pos = q.pos - q.f * 1.2
				q.pos = q.pos + q.f * 1.2
				q.len = 2.3
				r.len = 2.3
				S.show("label", q.pos + UP * 3, { tx = "PLOP!", c = cL, size = 0.9 })
				move(q, q.pos + offs, 0.25)
				move(r, r.pos - offs, 0.25)
				grow(q, 2.3, 3, 0.35)
				grow(r, 2.3, 3, 0.35)
			end, "planaria plop")
		end
		local C = P - d * 4.5
		S.say(w[1].front, "CIAO! SONO PIATTA!", cL, 0.6)
		move(w[1], C, 0.4)
		local corner = {}
		for i = 1, 4 do
			local an = math.pi / 4 + (i - 1) * math.pi / 2
			corner[i] = P + (d * math.cos(an) + side * math.sin(an)) * 3.6
		end
		S.seq({
			{ 0.45, function()
				split(w[1], 2, side * 1.8)
			end },
			{ 0.85, function()
				S.say(w[1].front, "RICRESCO!", c, 0.5)
				S.show("sparkle", C + UP, { c = cL, n = 6 })
			end },
			{ 1.1, function()
				split(w[1], 3, d * 1.2)
				split(w[2], 4, d * 1.2)
			end },
			{ 1.45, function()
				S.warn(P, 3.2, 1.05, c)
				for i = 1, 4 do
					local q = w[i]
					local to = corner[i]
					move(q, to, 0.35, 1)
					q.f = G.flatDir(to, P)
				end
			end },
		})
		local words = { "PIF!", "PAF!", "POF!", "PUF!" }
		for i = 1, 4 do
			G.after(2.2 + (i - 1) * 0.22, function()
				local q = w[i]
				move(q, P, 0.12, 2, function()
					if me.alive and S.alive(rec) then
						S.show("label", P + UP * (4 + i * 0.5), { tx = words[i], c = cL, size = 0.8 })
						S.hit(me, P, 3.2, 3 * k, { knock = 2, fx = item.fx, bag = rec })
					end
					move(q, corner[i], 0.12, 1)
				end)
			end, "planaria salto")
		end
		G.after(2.75, function()
			S.warn(P, 3.5, 0.65, c)
			S.say(P + UP * 6, "TUTTE INSIEME...", cL, 0.6)
		end, "planaria avviso")
		G.after(3.4, function()
			for i = 1, 4 do
				move(w[i], P, 0.15, 3)
			end
			G.after(0.15, function()
				for i = 2, 4 do
					w[i].on = false
				end
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 6, { tx = "TUTTE IN UNA!", c = c, size = 1.2 })
					S.fx("poof", { c = cL, pos = P + UP, r = 3 })
					S.hit(me, P, 3.5, 5 * k, { knock = 10, up = 14, fx = item.fx, bag = rec })
				end
			end, "planaria unione")
		end, "planaria finale")
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				fn = function(me, t)
					return show(rec, me, t)
				end,
			}
		end,
	}
end
