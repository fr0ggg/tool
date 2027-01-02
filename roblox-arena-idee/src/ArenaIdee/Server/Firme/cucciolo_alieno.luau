-- CUCCIOLO ALIENO (stella L, summon): il cucciolo e' cosi' carino che i nemici attaccano solo lui, come
-- sempre. Ogni tanto pero' gli prende la FRENESIA DELLA CORSA: "IUUUH!", sfreccia attorno al nemico a
-- tutta velocita' lasciando una scia rosa luminosa che disegna un grande CUORE per terra (il cerchio e'
-- l'avviso). Quando il cuore si chiude si accende tutto: "CUORICINO!", scoppia in una pioggia di cuori che
-- fa saltare il nemico e lo lascia incantato. Il cucciolo scodinzola: "AMICI?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROSA = Color3.fromRGB(255, 110, 200)
	local CELESTE = Color3.fromRGB(140, 220, 255)

	-- un punto del cuore (x di lato, y in avanti), s da 0 a 1
	local function heart(s)
		local t = s * math.pi * 2
		local x = 16 * math.sin(t) ^ 3
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		return x * 0.32, y * 0.32
	end

	local function zoom(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[2] or ROSA
		local cC = item.colors[1] or CELESTE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(target))
		local fwd = G.flatDir(me.pos, P)
		if fwd.Magnitude < 0.1 then
			fwd = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local function at(s)
			local x, y = heart(s)
			return S.ground(P + side * x - fwd * (y - 1.5))
		end
		S.hold(me, 2.4)
		S.say(me.model, "IUUUH!", c, 0.6)
		S.show("glyphs", me.model, { tx = "!", c = c, n = 2 })
		S.warn(P, 4.5, 1.6, c)
		local start = me.pos
		local first = at(0)
		local trail = {}
		S.anim(0.2, function(a)
			if me.alive then
				me.pos = start:Lerp(first, a)
			end
		end, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local nextDrop = 0
			local prev = first
			S.anim(1.2, function(a)
				if not me.alive then
					return
				end
				local p = at(a)
				local dv = p - prev
				if dv.Magnitude > 0.05 then
					me.facing = Vector3.new(dv.X, 0, dv.Z).Unit
				end
				me.pos = p
				if a >= nextDrop and #trail < 16 then
					nextDrop = a + 1 / 16
					trail[#trail + 1] = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.3, 1.1), color = c, neon = true, transp = 0.2, life = 2.4, cf = CFrame.new(p + UP * 0.15) })
				end
				prev = p
			end)
		end)
		-- il cuore si chiude e scoppia
		G.after(1.45, function()
			if not S.alive(rec) then
				return
			end
			for i = 1, #trail do
				local tp = trail[i]
				if tp.Parent then
					tp.Size = Vector3.new(1.6, 0.5, 1.6)
					tp.Color = cR
				end
			end
			S.show("label", P + UP * 6, { tx = "CUORICINO!", c = cR, size = 1.3 })
		end, "cucciolo cuore")
		G.after(1.75, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("confetti", P + UP * 3, { c = cR, c2 = cC, n = 14 })
			S.show("glyphs", P + UP * 4, { tx = "<3", c = cR, n = 6 })
			S.fx("pulse", { c = cR, pos = P, r = 5 })
			local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 8, up = 20, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "charm", 1.2)
			end
			for i = 1, #trail do
				S.fade(trail[i], 0.4)
			end
		end, "cucciolo scoppio")
		G.after(2.1, function()
			if me.alive and me.model then
				S.say(me.model, "AMICI?", cC, 0.9)
				S.show("sparkle", me.model, { c = cR, n = 6 })
			end
		end, "cucciolo amici")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return zoom(me, t, rec)
				end,
			}
		end,
	}
end
