-- PREVEGGENZA (stella T, buff): vedi i colpi prima che arrivino e per poco ti sfiorano appena, come sempre.
-- In piu' sopra il nemico si apre un fumetto: "ANTEPRIMA!". Dentro c'e' un mini-film: una pallina a righe
-- rotola addosso a un omino piccolo piccolo. "...TRA POCO!": la riga per terra mostra il percorso, e poi
-- succede davvero, uguale: una palla gigante a righe rotola sul nemico, "COME PREVISTO!". Il fumetto mostra
-- un'ultima scena, la pallina che torna indietro... e la palla torna indietro davvero: "LO SAPEVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 80, 220)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function foresee(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or PURPLE
		local cB = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P - side * 14, P + side * 14
		local Bc = P + UP * 10
		local L = 4
		local bubble = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = WHITE, life = L, cf = CFrame.lookAt(Bc, Bc - d) * CFrame.Angles(0, math.pi / 2, 0) })
		local tail1 = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = WHITE, life = L, cf = CFrame.new(P + UP * 6) })
		local tail2 = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WHITE, life = L, cf = CFrame.new(P + UP * 4.8) })
		local front = Bc - d * 0.4
		local man = S.part({ size = Vector3.new(0.5, 1.2, 0.3), color = Color3.fromRGB(60, 60, 70), life = L, cf = CFrame.new(front - UP * 1.6) })
		local mhead = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(60, 60, 70), life = L, cf = CFrame.new(front - UP * 0.7) })
		local mini = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cB, life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = cB, life = L, transp = 1 })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 6.15, 6.15), color = cA, life = L, transp = 1 })
		local strip = S.part({ size = Vector3.new(0.12, 0.1, 28), color = c, neon = true, transp = 1, life = L, cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + side) })
		-- mp: pallina del film (-1..1); bp: palla vera (0 = in A, 1 = in B); roll: rotazione
		local st = { mp = -1, bp = 0, roll = 0, real = false }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			mini.CFrame = CFrame.new(front + side * (st.mp * 2.6) - UP * 1.75)
			local pos = A:Lerp(B, st.bp) + UP * 3
			ball.CFrame = CFrame.lookAt(pos, pos + side) * CFrame.Angles(-st.roll, 0, 0)
			band.CFrame = ball.CFrame * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		-- un passaggio: la palla va da a0 ad a1 (0..1) spazzando la strada
		local function roll(a0, a1, dmg, opts)
			local seen, last = {}, A:Lerp(B, a0) + UP * 3
			opts.fx = item.fx
			opts.bag = bag
			S.anim(0.6, function(a)
				st.bp = a0 + (a1 - a0) * a
				st.roll = st.roll + (a1 - a0) * 0.5
				local now = A:Lerp(B, st.bp) + UP * 3
				S.sweep(u, last, now, 3.4, dmg * k, opts, seen)
				last = now
			end)
		end
		local function film(m0, m1)
			strip.Transparency = 0.45
			S.anim(0.6, function(a)
				st.mp = m0 + (m1 - m0) * a
			end)
		end
		S.show("label", Bc + UP * 4.5, { tx = "ANTEPRIMA!", c = c, size = 1 })
		S.seq({
			{ 0.25, function()
				film(-1, 1)
				S.warn(P, 3.6, 1.05, c)
			end },
			{ 0.9, function()
				S.say(Bc + UP * 3, "...TRA POCO!", cA, 0.6)
			end },
			{ 1.2, function()
				ball.Transparency = 0
				band.Transparency = 0
				S.fx("poof", { c = cB, pos = A + UP * 3, r = 3 })
			end },
			{ 1.3, function()
				if u.alive then
					roll(0, 1, 7, { knock = 18, up = 6, stun = 0.4 })
				end
			end },
			{ 1.95, function()
				strip.Transparency = 1
				S.show("label", P + UP * 7, { tx = "COME PREVISTO!", c = cB, size = 1.1 })
			end },
			{ 2.1, function()
				film(1, -1)
				S.warn(P, 3.6, 0.8, c)
			end },
			{ 2.9, function()
				if u.alive then
					roll(1, 0, 5, { knock = 14 })
				end
			end },
			{ 3.5, function()
				S.say(Bc + UP * 3, "LO SAPEVO!", cA, 0.6)
				local all = { bubble, tail1, tail2, man, mhead, mini, ball, band, strip }
				for i = 1, #all do
					S.fade(all[i], 0.4)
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
			G.after(0.15, function()
				foresee(ps, item)
			end, "preveggenza")
		end,
	}
end
