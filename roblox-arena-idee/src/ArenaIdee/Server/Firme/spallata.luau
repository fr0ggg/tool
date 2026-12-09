-- SPALLATA (stella T, melee): parti a testa bassa e sfondi chi ti trovi davanti, come sempre. Al primo colpo
-- e poi ogni tre, davanti al nemico si srotola uno STRISCIONE di carta tra due pali, come all'ingresso in
-- campo, e dietro di te arriva di corsa lo SPALLONE: una grossa spalla imbottita con due gambette e due
-- occhi decisi. Si scalda saltellando, "UNO! DUE!" (la corsia accesa e' l'avviso), poi "STRAAAP!": sfonda
-- la carta, travolge il nemico e i pezzi dello striscione volano via come coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 55, 55)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local PAPER = Color3.fromRGB(250, 240, 200)
	local DARK = Color3.fromRGB(35, 35, 40)

	local function charge(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.spT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Bn = P - d * 3
		local H0 = S.ground(G.pos(u) - d * 3)
		local H1 = P + d * 5
		local L = 2.8
		local poles, halves = {}, {}
		for i = 1, 2 do
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = cS, life = L })
			halves[i] = S.part({ size = Vector3.new(3.4, 4.2, 0.1), color = PAPER, mat = "Fabric", life = L })
		end
		local pad = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cR, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 4.1, 4.1), color = cS, life = L })
		local legs, eyes = {}, {}
		for i = 1, 2 do
			legs[i] = S.part({ size = Vector3.new(0.5, 1.8, 0.5), color = DARK, life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), life = L })
		end
		local lane = S.part({ size = Vector3.new(4, 0.1, (H1 - H0).Magnitude), color = c, neon = true, transp = 1, life = L, cf = CFrame.lookAt((H0 + H1) / 2 + UP * 0.08, (H0 + H1) / 2 + UP * 0.08 + d) })
		-- rise: striscione che sale; hp: posizione dello spallone; hop: saltelli; run: passo; torn: carta strappata
		local st = { rise = 0, hp = H0, hop = 0, run = 0, torn = 0 }
		S.loop(function(dt, t)
			if not pad.Parent then
				return false
			end
			local F = S.face(Bn + UP * (-6 + 6 * st.rise), d)
			for i = 1, 2 do
				local sx = (i == 1) and 1 or -1
				poles[i].CFrame = F * CFrame.new(3.6 * sx, 3, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local off = st.torn * 6
				halves[i].CFrame = F * CFrame.new((1.75 + off) * sx, 3.4 - st.torn * 2.5, -st.torn * 3) * CFrame.Angles(st.torn * 1.3, 0, sx * st.torn * 1.2)
			end
			local G0 = S.face(st.hp + UP * (3.2 + st.hop), d)
			pad.CFrame = G0
			band.CFrame = G0 * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(-0.6, 0, 0)
			for i = 1, 2 do
				local sx = (i == 1) and 1 or -1
				legs[i].CFrame = G0 * CFrame.new(0.9 * sx, -2, 0) * CFrame.Angles(math.sin(st.run + i * math.pi) * 0.9, 0, 0) * CFrame.new(0, -0.6, 0)
				eyes[i].CFrame = G0 * CFrame.new(0.7 * sx, 0.7, -1.75)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		local function hopOnce(word)
			S.say(pad, word, cR, 0.4)
			S.anim(0.3, function(a)
				st.hop = 1.2 * math.sin(a * math.pi)
				st.run = st.run + 0.4
			end)
		end
		S.seq({
			{ 0.3, function()
				lane.Transparency = 0.5
				S.warn(P, 3.8, 1.0, c)
				hopOnce("UNO!")
			end },
			{ 0.7, function()
				hopOnce("DUE!")
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				local seen, last, ripped = {}, st.hp, false
				S.anim(0.45, function(a)
					st.hp = H0:Lerp(H1, a)
					st.run = st.run + 1.2
					if not ripped and (st.hp - H0).Magnitude >= (Bn - H0).Magnitude - 2 then
						ripped = true
						S.show("label", Bn + UP * 7, { tx = "STRAAAP!", c = c, size = 1.4 })
						S.show("confetti", Bn + UP * 4, { c = PAPER, c2 = cR, n = 16 })
						S.anim(0.4, function(b)
							st.torn = S.ease.out(b)
						end)
					end
					S.sweep(u, last, st.hp, 3.3, 9 * k, { knock = 30, up = 8, stun = 0.4, fx = item.fx, bag = bag }, seen)
					last = st.hp
				end, function()
					lane.Transparency = 1
				end)
			end },
			{ 1.9, function()
				S.say(pad, "PERMESSO!", cR, 0.5)
				local all = { poles[1], poles[2], halves[1], halves[2], pad, band, legs[1], legs[2], eyes[1], eyes[2], lane }
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.spT or 0) then
				return
			end
			G.after(0.15, function()
				charge(ps, item, w)
			end, "spallata")
		end,
	}
end
