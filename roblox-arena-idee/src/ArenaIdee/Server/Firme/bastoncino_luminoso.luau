-- BASTONCINO LUMINOSO (stella M, throw): i lanci di bastoncini che abbagliano restano. Al primo lancio e poi
-- ogni quarto un bastoncino si ferma a mezz'aria sopra il nemico ("CRAC! SHAKE SHAKE!") e, girando come una
-- penna di luce, DISEGNA nel cielo un grande cuore luminoso, tratto dopo tratto (il cerchio e' l'avviso).
-- Finito il disegno, "CUORE DI LUCE!": il cuore si ribalta e gli cade addosso di piatto con un lampo che
-- confonde; poi pulsa ancora una volta, "LAMPO!", e si sbriciola in scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 255, 120)
	local PINK = Color3.fromRGB(255, 90, 200)
	local N = 12

	local function heartPt(t)
		local s = math.sin(t)
		local x = 16 * s * s * s
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		return x / 16 * 3, y / 16 * 3
	end

	local function paint(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not e then
			return
		end
		w.glowT = G.now() + 3
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local st = { C = P + UP * 6, tilt = 0, drawn = 0, glow = 0 }
		local function pt(i)
			local x, y = heartPt((i / N) * 2 * math.pi)
			local ax = UP * math.cos(st.tilt) - d * math.sin(st.tilt)
			return st.C + side * x + ax * y
		end
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = (i % 2 == 0) and cP or cG, neon = true, transp = 1, life = L })
		end
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = cG, neon = true, life = L })
		S.loop(function(dt, t)
			if not stick.Parent then
				return false
			end
			for i = 1, N do
				local s = segs[i]
				if s.Parent and i <= st.drawn then
					local a, b = pt(i - 1), pt(i)
					s.Transparency = 0.1
					s.Size = Vector3.new(0.35 + st.glow, 0.35 + st.glow, (b - a).Magnitude + 0.2)
					s.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			local tip = pt(math.min(N, st.drawn))
			stick.CFrame = CFrame.new(tip) * CFrame.Angles(t * 12, 0, math.pi / 2)
			return true
		end, L)
		S.say(st.C + UP * 3, "CRAC! SHAKE SHAKE!", cG, 0.6)
		S.warn(P, 3.6, 1.35, c)
		S.anim(0.9, function(a)
			st.drawn = math.floor(a * N + 0.5)
		end, function()
			st.drawn = N
			S.fade(stick, 0.2)
			S.say(st.C + UP * 4, "CUORE DI LUCE!", cP, 0.7)
			S.anim(0.4, function(a)
				st.tilt = (math.pi / 2) * a * a
				st.C = (P + UP * 6):Lerp(P + UP * 0.4 + d * 1.4, a * a)
			end, function()
				if not u.alive then
					return
				end
				S.show("flash", P, { c = cP, r = 10 })
				S.fx("nova", { c = c, pos = P, r = 4 })
				local _, list = S.hit(u, P, 3.6, 7 * k, { knock = 12, up = 6, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.warn(P, 4, 0.6, cP)
			end)
		end)
		G.after(1.95, function()
			if not u.alive then
				return
			end
			S.anim(0.2, function(a)
				st.glow = 0.5 * math.sin(a * math.pi)
			end)
			S.show("label", P + UP * 5, { tx = "LAMPO!", c = cG, size = 1.1 })
			S.hit(u, P, 4, 3 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = w })
			S.show("sparkle", P + UP, { c = cG, n = 10 })
			for i = 1, N do
				S.fade(segs[i], 0.5)
			end
		end, "bastoncino lampo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.glowT or 0) then
				return
			end
			paint(ps, item, w)
		end,
	}
end
