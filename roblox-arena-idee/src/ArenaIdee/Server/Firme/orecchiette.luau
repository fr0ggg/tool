-- ORECCHIETTE (stella K, shoot): le orecchiette lanciate col pollice tre alla volta restano. Al primo colpo
-- e poi ogni tre, accanto al nemico spunta un'ORECCHIETTA gigante in piedi come un cornetto acustico: si
-- piega di qua e di la' per ascoltare ("EH? COME?") mentre sotto il nemico si accende il cerchio. Poi
-- ha capito male e risponde fortissimo: tre onde sonore "COSA?" "COSA??" "COSAAA?!" che lo sbalzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(245, 225, 170)
	local WAVE = Color3.fromRGB(150, 220, 255)

	local function ear(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PASTA
		local cI = item.colors[2] or Color3.fromRGB(220, 195, 140)
		local c = G.fxColor(item.fx, WAVE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local E = P + side * 7
		local toP = G.flatDir(E, P)
		local L = 2.9
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = cP, mat = "Sand", life = L })
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.4, 4.4), color = cI, mat = "Sand", life = L })
		local dent = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cI, mat = "Sand", life = L })
		local st = { y = -4, tilt = 0, puff = 1 }
		S.loop(function(dt, t)
			if not rim.Parent then
				return false
			end
			local base = CFrame.lookAt(E + UP * (3.4 + st.y), E + UP * (3.4 + st.y) + toP) * CFrame.Angles(0, 0, st.tilt)
			local face = base * CFrame.Angles(0, math.pi / 2, 0)
			rim.Size = Vector3.new(0.6, 6 * st.puff, 6 * st.puff)
			rim.CFrame = face
			cup.CFrame = face * CFrame.new(0.3, 0, 0)
			dent.CFrame = base * CFrame.new(0, 0, 0.6)
			return t < L - 0.05
		end, L)
		S.anim(0.3, function(a)
			st.y = -4 + 4 * S.ease.back(a)
		end)
		S.say(rim, "EH? COME?", cP, 0.9)
		S.warn(P, 4, 1.9, c)
		S.anim(0.8, function(a)
			st.tilt = math.sin(a * math.pi * 3) * 0.35
		end)
		local words = { "COSA?", "COSA??", "COSAAA?!" }
		local function wave(i)
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3), color = c, neon = true, transp = 0.3, life = 0.5 })
			local from = E + UP * 3.4
			S.anim(0.25, function(a)
				local r = 3 + a * (3 + i * 1.5)
				ring.Size = Vector3.new(0.2, r, r)
				ring.CFrame = CFrame.lookAt(from:Lerp(P + UP * 3, a), P + UP * 3 + toP) * CFrame.Angles(0, math.pi / 2, 0)
				ring.Transparency = 0.3 + 0.6 * a
			end, function()
				S.remove(ring)
				if not u.alive then
					return
				end
				S.show("label", P + UP * (5 + i), { tx = words[i], c = c, size = 0.9 + i * 0.2 })
				S.show("ring", P + UP * 2, { c = c, r = 3 + i })
				if i < 3 then
					S.hit(u, P, 4, 4 * k, { knock = 4, stun = 0.35, fx = item.fx, bag = w })
				else
					S.shake(P, 0.8)
					S.hit(u, P, 4.5, 7 * k, { knock = 28, up = 9, fx = item.fx, bag = w })
				end
			end)
			st.puff = 1.25
			S.anim(0.2, function(a)
				st.puff = 1.25 - 0.25 * a
			end)
		end
		S.seq({
			{ 0.85, function()
				wave(1)
			end },
			{ 1.2, function()
				wave(2)
			end },
			{ 1.55, function()
				wave(3)
			end },
			{ 2.1, function()
				S.say(rim, "AH, ECCO!", cP, 0.6)
				S.anim(0.6, function(a)
					st.y = -5 * a * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.earT or -10) < 3 then
				return
			end
			w.earT = G.now()
			G.after(0.15, function()
				ear(ps, item, w)
			end, "orecchiette")
		end,
	}
end
