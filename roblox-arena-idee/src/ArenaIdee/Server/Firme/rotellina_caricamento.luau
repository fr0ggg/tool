-- ROTELLINA DI CARICAMENTO (stella O, trap): le due rotelline a terra che bloccano chi ci passa restano.
-- In piu' accanto a te si alza una rotellina GIGANTE, in piedi come una ruota, e parte rotolando verso il
-- nemico con gli otto pallini che si rincorrono. Arrivata gli si sdraia attorno (il cerchio e' l'avviso)
-- e gira sempre piu' veloce: "ATTENDERE...". Poi si inceppa di colpo, "BLOCCATO!": i pallini gli crollano
-- addosso tutti insieme e lui resta li' fermo a caricare. La rotellina chiede: "RIPROVARE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 190, 255)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local N = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cA = item.colors[1] or CYAN
			local cB = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cA)
			local R = 4 * sz
			local L = 4
			local dots = {}
			for i = 1, N do
				dots[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = (i % 2 == 0) and cB or cA, neon = true, life = L })
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- tilt: 0 in piedi come una ruota, 1 sdraiata; fall: i pallini crollano verso il centro
			local st = { pos = S.ground(G.pos(u)) + side * 4, d = dir, tilt = 0, ang = 0, spd = 3, fall = 0 }
			S.loop(function(dt, t)
				if not dots[1].Parent then
					return false
				end
				st.ang = st.ang + dt * st.spd
				local sd = Vector3.new(-st.d.Z, 0, st.d.X)
				local axB = UP:Lerp(sd, st.tilt)
				axB = axB.Magnitude > 0.01 and axB.Unit or UP
				local h = (R + 0.8) * (1 - st.tilt) + 0.8 * st.tilt + 2.5 * math.sin(math.pi * st.fall)
				local center = st.pos + UP * h
				local rr = R * (1 - st.fall)
				for i = 1, N do
					local a = st.ang + i * 2 * math.pi / N
					dots[i].CFrame = CFrame.new(center + (st.d * math.cos(a) + axB * math.sin(a)) * rr)
					dots[i].Transparency = (N - i) / N * 0.75
				end
				return S.alive(rec)
			end, L)
			S.say(st.pos + UP * (2 * R + 2), "UN ATTIMO...", cA, 0.8)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = st.pos
				local d = G.flatDir(A, P)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				st.spd = -9
				S.anim(0.8, function(a)
					st.pos = A:Lerp(P, a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, R, 1.2, c)
					S.show("label", P + UP * 6, { tx = "ATTENDERE...", c = cA, size = 1 })
					S.anim(0.3, function(a)
						st.tilt = S.ease.out(a)
					end)
					S.anim(0.9, function(a)
						st.spd = 6 + 26 * a
					end, function()
						st.spd = 0
						S.show("label", P + UP * 7, { tx = "BLOCCATO!", c = Color3.fromRGB(255, 80, 80), size = 1.2 })
						S.show("glitch", P + UP * 2, { c = cA, dur = 0.4 })
					end)
					S.seq({
						{ 1.0, function()
							S.anim(0.2, function(a)
								st.fall = a
							end)
						end },
						{ 1.2, function()
							st.fall = 1
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("pulse", { c = c, pos = P, r = R })
							local _, list = S.hit(u, P, R, 9 * k, { knock = 4, stun = 1.1, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "slow", 2)
							end
						end },
						{ 1.6, function()
							S.say(P + UP * 5, "RIPROVARE?", cB, 0.9)
						end },
						{ 2.4, function()
							for i = 1, N do
								if dots[i].Parent then
									S.fade(dots[i], 0.4)
								end
							end
						end },
					})
				end)
			end, "rotellina")
		end,
	}
end
