-- SIEPE A FORMA DI ANIMALE (stella N, summon): l'elefante di siepe potata cammina e incassa i colpi come
-- sempre. Ogni tanto pero' pesta la zampa, "FOGLIE, CRESCETE!", e una fila di siepe gli cresce davanti fino
-- al nemico. Li' attorno a lui spunta in un lampo un cerchio di siepi alte (cerchio d'avviso):
-- "LABIRINTO!", resta incastrato e confuso tra i rami. Poi l'elefante barrisce e le siepi gli crollano
-- addosso tutte insieme, "FRUSC!"... e quando la polvere di foglie si posa, al loro posto sbocciano fiori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 140, 55)
	local DARK = Color3.fromRGB(35, 95, 40)
	local FLOWER = Color3.fromRGB(255, 120, 190)
	local NR = 8

	local function maze(me, t, rec)
		if rec.siepeBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.siepeBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[1] or LEAF
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cL)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		local dist = (P - M).Magnitude
		local L = 3.4
		S.hold(me, 2.4)
		S.pose(me.model, "LegFL", CFrame.Angles(-0.8, 0, 0), 0.2)
		G.after(0.25, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "LegFL", CFrame.new(), 0.1)
			end
		end, "siepe zampa")
		S.say(me.model, "FOGLIE, CRESCETE!", cL, 0.8)
		S.fx("thud", { pos = M + d * 2, r = 3 })
		-- la fila di siepe che corre verso il nemico
		for i = 1, 4 do
			local Q = M + d * (2 + math.max(2, dist - 7) * i / 4)
			G.after(0.08 * i, function()
				local b = S.part({ size = Vector3.new(1.6, 0.2, 1.6), color = (i % 2 == 0) and cD or cL, mat = "Grass", life = 2.6 })
				S.anim(0.25, function(a)
					if b.Parent then
						local h = 2.2 * S.ease.back(a)
						b.Size = Vector3.new(1.6, math.max(0.2, h), 1.6)
						b.CFrame = CFrame.lookAt(Q + UP * h / 2, Q + UP * h / 2 + d)
					end
				end)
				S.fade(b, 2.5)
			end, "siepe fila")
		end
		S.warn(P, 4.5, 0.9, c)
		local ring = {}
		local st = { h = 0, tilt = 0 }
		for i = 1, NR do
			ring[i] = S.part({ size = Vector3.new(2.6, 0.2, 1.4), color = (i % 2 == 0) and cD or cL, mat = "Grass", life = L })
		end
		S.loop(function()
			if not ring[1].Parent then
				return false
			end
			for i = 1, NR do
				local a = i / NR * math.pi * 2
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local h = math.max(0.2, st.h)
				ring[i].Size = Vector3.new(2.6, h, 1.4)
				ring[i].CFrame = CFrame.lookAt(P + out * 3.6, P) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.new(0, h / 2, 0)
			end
			return S.alive(rec)
		end, L)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.2, function(a)
					st.h = 5.5 * S.ease.back(a)
				end)
				S.show("label", P + UP * 8, { tx = "LABIRINTO!", c = cL, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "?", c = cL, n = 6, mode = "orbit", r = 2 })
				local _, list = S.hit(me, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.5)
					S.status(list[j].u, "glue", 1)
				end
				S.warn(P, 4.5, 0.8, c)
			end },
			{ 1.45, function()
				S.say(me.model, "PRRRUUU!", cL, 0.5)
			end },
			{ 1.7, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.2, function(a)
					st.tilt = 1.4 * a * a
				end)
				S.show("label", P + UP * 6, { tx = "FRUSC!", c = cD, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = cD, n = 16, size = 0.5 })
				S.fx("thud", { pos = P, r = 4.5 })
				S.hit(me, P, 4.5, 9 * k, { knock = 14, up = 10, stun = 0.6, fx = item.fx, bag = rec })
			end },
			{ 2.2, function()
				S.show("glyphs", P + UP, { tx = "✿", c = FLOWER, n = 10, mode = "burst", r = 3 })
				for i = 1, NR do
					S.fade(ring[i], 0.8)
				end
			end },
			{ 2.6, function()
				rec.siepeBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return maze(me, t, rec)
				end,
			}
		end,
	}
end
