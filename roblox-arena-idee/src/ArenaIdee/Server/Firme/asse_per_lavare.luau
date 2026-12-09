-- ASSE PER LAVARE (stella N, melee): la strofinata a tempo di musica resta. Al primo colpo e poi ogni tre
-- accanto a te si alza un'ASSE PER LAVARE gigante e un ditale d'argento ci suona sopra come su uno strumento:
-- "TICCHE!", "TACCHE!", "TA-DAN!". A ogni colpo di ditale dalle righe dell'asse parte un'onda ondulata che
-- corre per terra sulla corsia accesa fino al nemico, a ritmo, fra le note. L'ultima, la piu' grossa, lo
-- fa saltare in aria a tempo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local TIN = Color3.fromRGB(205, 210, 220)
	local NOTE = Color3.fromRGB(255, 220, 90)

	local function jam(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.boardBusy = G.now() + 2.8
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cT = item.colors[2] or TIN
		local c = G.fxColor(item.fx, NOTE)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Bp = O + side * 3 + d * 1.5
		local F = CFrame.lookAt(Bp + UP * 3, Bp + UP * 3 + d)
		local L = 2.9
		local board = S.part({ size = Vector3.new(3, 5, 0.4), color = cW, mat = "Wood", life = L, cf = F * CFrame.new(0, -6, 0) })
		local ribs = {}
		for i = 1, 4 do
			ribs[i] = S.part({ size = Vector3.new(2.4, 0.3, 0.3), color = cT, mat = "Metal", life = L })
		end
		local thimble = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cT, mat = "Metal", life = L })
		local st = { rise = 0, th = 1 }
		S.loop(function()
			if not board.Parent then
				return false
			end
			local cf = F * CFrame.new(0, -6 * (1 - st.rise), 0)
			board.CFrame = cf
			for i = 1, 4 do
				ribs[i].CFrame = cf * CFrame.new(0, 1.8 - (i - 1) * 1, -0.3)
			end
			thimble.CFrame = cf * CFrame.new(0.6, -1.8 + 3.6 * st.th, -0.7)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		local A = Bp + d * 1.5
		local B = P + d * 3
		local len = (B - A).Magnitude
		S.part({ size = Vector3.new(4, 0.1, len), color = c, neon = true, transp = 0.55, life = 0.6, cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
		S.warn(P, 3.5, 1.9, c)
		S.say(board, "UN, DUE, TRE!", cW, 0.6)
		local beats = { { "TICCHE!", 3, false }, { "TACCHE!", 3, false }, { "TA-DAN!", 7, true } }
		for b = 1, 3 do
			G.after(0.4 + (b - 1) * 0.5, function()
				if not (u.alive and board.Parent) then
					return
				end
				local big = beats[b][3]
				S.anim(0.15, function(a)
					st.th = 1 - a
				end, function()
					st.th = 1
				end)
				S.show("label", Bp + UP * 7, { tx = beats[b][1], c = cT, size = big and 1.3 or 0.9 })
				S.show("glyphs", Bp + UP * 5, { tx = big and "♪♫♪" or "♪", c = c, n = big and 6 or 3 })
				local wave = S.part({ size = Vector3.new(big and 5 or 4, big and 1.2 or 0.7, 0.8), color = cT, mat = "Metal", life = 0.6 })
				local seen = {}
				local last = A + UP * 0.5
				S.anim(0.3, function(a)
					local p = A:Lerp(B, a) + UP * (0.5 + math.abs(math.sin(a * math.pi * 4)) * 0.8)
					if wave.Parent then
						wave.CFrame = CFrame.lookAt(p, p + d)
					end
					S.sweep(u, last, p, big and 2.6 or 2.1, beats[b][2] * k, { knock = big and 20 or 4, up = big and 14 or nil, fx = item.fx, bag = w }, seen)
					last = p
				end, function()
					S.fade(wave, 0.15)
					if big then
						S.show("glyphs", P + UP * 4, { tx = "♫", c = c, n = 8, mode = "burst" })
					end
				end)
			end, "asse battuta")
		end
		G.after(2.1, function()
			S.anim(0.4, function(a)
				st.rise = 1 - a
			end, function()
				S.fade(board, 0.2)
				for i = 1, 4 do
					S.fade(ribs[i], 0.2)
				end
				S.fade(thimble, 0.2)
			end)
		end, "asse via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.boardBusy or 0) then
				return
			end
			jam(ps, item, w)
		end,
	}
end
