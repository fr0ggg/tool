-- LAVATRICE IMPAZZITA (stella N, summon): la lavatrice che salta per l'arena e travolge resta. Ma si
-- porta dietro la SPINA attaccata alla presa! Ogni tanto corre a saltelli in tondo attorno al nemico
-- (il cerchio e' l'avviso) e il filo elettrico gli si avvolge intorno: "TIRA!", il lazo si stringe e lo
-- strizza. Poi la spina salta via dalla presa, "PLOP!", e il filo si srotola facendolo girare come una
-- trottola. La lavatrice, rimasta senza corrente, si affloscia: "...CICLO FINITO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORD = Color3.fromRGB(40, 40, 45)
	local SPARK = Color3.fromRGB(255, 230, 90)
	local N = 8

	local function seg(p, a, b)
		local L = (b - a).Magnitude
		if not p.Parent then
			return
		end
		if L < 0.05 then
			p.Transparency = 1
			return
		end
		p.Transparency = 0
		p.Size = Vector3.new(0.3, 0.3, L)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function lasso(me, t, rec)
		if rec.cordBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.cordBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(240, 240, 240))
		local A = S.ground(G.pos(me))
		local C = S.ground(G.pos(t))
		local R = 6
		local a0 = math.atan2(A.Z - C.Z, A.X - C.X)
		local function cp(i, sc)
			local a = a0 + (i - 1) * 2 * math.pi / N
			return C + Vector3.new(math.cos(a), 0, math.sin(a)) * R * sc + UP * 0.4
		end
		local L = 3.6
		S.hold(me, L)
		local socket = S.part({ size = Vector3.new(1.4, 1.4, 0.4), color = Color3.fromRGB(235, 235, 235), life = L, cf = CFrame.new(A + UP * 0.7) })
		local plug = S.part({ size = Vector3.new(0.8, 0.8, 0.8), color = CORD, life = L, cf = CFrame.new(A + UP * 0.7) })
		local cords = {}
		for i = 1, N + 2 do
			cords[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = CORD, mat = "SmoothPlastic", life = L, transp = 1 })
		end
		local st = { n = 0, sc = 1, plug = A + UP * 0.7, on = true }
		S.loop(function()
			if not (st.on and cords[1].Parent) then
				return false
			end
			local pts = { st.plug }
			for i = 1, st.n do
				pts[#pts + 1] = cp(i, st.sc)
			end
			pts[#pts + 1] = (me.alive and G.pos(me) or A) + UP * 0.4
			for i = 1, #cords do
				if i < #pts then
					seg(cords[i], pts[i], pts[i + 1])
				else
					cords[i].Transparency = 1
				end
			end
			if plug.Parent then
				plug.CFrame = CFrame.new(st.plug)
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "CENTRIFUGAAA!", c, 0.8)
		S.warn(C, R, 1.9, c)
		-- giro a saltelli attorno al nemico
		local path = { A }
		for i = 1, N + 1 do
			path[#path + 1] = cp(i, 1)
		end
		local step = 1.3 / #path
		for i = 2, #path do
			G.after(0.2 + (i - 2) * step, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from, to = path[i - 1], path[i]
				local d = G.flatDir(from, to)
				if d.Magnitude > 0.01 then
					me.facing = d
				end
				S.anim(step, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
					end
				end, function()
					st.n = i - 1
					if i % 3 == 0 then
						S.show("label", to + UP * 4, { tx = "TUNC!", c = c, size = 0.7 })
					end
				end)
			end, "lavatrice giro")
		end
		S.seq({
			{ 1.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(me.model, "TIRA!", c, 0.6)
				S.anim(0.35, function(a)
					st.sc = 1 - 0.8 * a
				end, function()
					S.show("label", C + UP * 5, { tx = "STRIZZ!", c = c, size = 1.1 })
					S.hit(me, C, R, 6 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = rec })
					S.warn(C, 4, 0.65, SPARK)
				end)
			end },
			{ 2.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", A + UP * 4, { tx = "PLOP!", c = SPARK, size = 1 })
				S.show("sparkle", A + UP, { c = SPARK, n = 10 })
				local p0 = st.plug
				S.anim(0.35, function(a)
					st.plug = p0:Lerp(C + UP * 2, a) + UP * (4 * a * (1 - a) * 4)
					st.sc = 0.2 + 0.8 * a
					st.n = math.max(0, math.floor(N * (1 - a)))
				end, function()
					S.show("props", C + UP * 2, { mode = "cyl", c = CORD, c2 = c, n = 8, size = 0.4 })
					local _, got = S.hit(me, C, 4, 7 * k, { knock = 18, up = 14, fx = item.fx, bag = rec })
					for i = 1, #got do
						S.status(got[i].u, "confuse", 1.5, 1, me)
					end
				end)
			end },
			{ 3.0, function()
				st.on = false
				for i = 1, #cords do
					S.fade(cords[i], 0.3)
				end
				S.fade(plug, 0.3)
				S.fade(socket, 0.3)
				if me.model and me.model.Parent then
					S.say(me.model, "...CICLO FINITO.", Color3.fromRGB(160, 160, 170), 0.8)
				end
			end },
			{ 3.7, function()
				rec.cordBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 0.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return lasso(me, t, rec)
				end,
			}
		end,
	}
end
