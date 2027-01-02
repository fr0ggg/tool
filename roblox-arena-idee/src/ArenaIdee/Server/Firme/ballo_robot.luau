-- BALLO DEL ROBOT (stella R, aura): le mosse a scatti che ti fanno scivolare via e mandano in tilt gli altri
-- restano. In piu' da terra spuntano CINQUE ROBOTTINI in fila, da te fino al nemico, e fanno l'ONDA
-- ROBOTICA: le braccia si alzano a scatti una dopo l'altra, "BIP-BIP-BIP-BIP-BIP!", e l'onda corre lungo
-- la fila fino all'ultimo, che gliela stampa addosso (il cerchio e' l'avviso). La seconda onda e' piu'
-- veloce; poi "TUTTI INSIEME... E STOP!": tutti si bloccano in posa e il nemico resta impalato in tilt.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local N = 5

	local function wave(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, GREEN)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(6, (P - U).Magnitude)
		local L = 3.4
		local bots = {}
		for j = 1, N do
			local base = S.ground(U + d * (2 + (dist - 3.5) * (j - 1) / (N - 1)) + side * 1.6)
			local b = { pos = base, f = S.face(base, -side) }
			b.body = S.part({ size = Vector3.new(1.2, 1.4, 0.8), color = cS, mat = "Metal", life = L })
			b.head = S.part({ size = Vector3.new(0.9, 0.8, 0.8), color = cS, mat = "Metal", life = L })
			b.armL = S.part({ size = Vector3.new(0.3, 1.3, 0.3), color = c, neon = true, life = L })
			b.armR = S.part({ size = Vector3.new(0.3, 1.3, 0.3), color = c, neon = true, life = L })
			bots[j] = b
		end
		local st = { rise = 0, wave = -1, hop = 0, all = 0, frozen = false }
		S.loop(function(dt, t)
			if not bots[1].body.Parent then
				return false
			end
			for j = 1, N do
				local b = bots[j]
				local x = st.wave - j
				local up = math.max(0, 1 - math.abs(x))
				up = math.max(up, st.all)
				if not st.frozen then
					up = math.floor(up * 4 + 0.5) / 4
				end
				local f = b.f * CFrame.new(0, -2.2 * (1 - st.rise) + st.hop * math.abs(math.sin(t * 8 + j)), 0)
				b.body.CFrame = f * CFrame.new(0, 0.7, 0)
				b.head.CFrame = f * CFrame.new(0, 1.85, 0) * CFrame.Angles(0, (st.frozen and 0.6 or 0), 0)
				b.armL.CFrame = f * CFrame.new(-0.75, 1.3, 0) * CFrame.Angles(0, 0, -up * 2.6) * CFrame.new(0, -0.6, 0)
				b.armR.CFrame = f * CFrame.new(0.75, 1.3, 0) * CFrame.Angles(0, 0, up * 2.6) * CFrame.new(0, -0.6, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(bots[1].head, "BIP! ONDA ROBOTICA!", c, 0.8)
		S.warn(P, 3.5, 0.8, c)
		local function run(t0, dur, dmg, tx)
			G.after(t0, function()
				if not (u.alive and bots[1].body.Parent) then
					return
				end
				S.anim(dur, function(a)
					st.wave = -0.5 + (N + 0.5) * a
				end, function()
					st.wave = -1
					if u.alive then
						S.show("label", P + UP * 5, { tx = tx, c = c, size = 0.9 })
						S.hit(u, P, 3.5, dmg * k, { knock = 12, fx = item.fx, bag = bag })
					end
				end)
				S.show("label", bots[1].pos + UP * 4, { tx = "BIP-BIP-BIP-BIP-BIP!", c = cS, size = 0.7 })
			end, "ballo robot onda")
		end
		run(0.3, 0.6, 3, "CLONK!")
		run(1.0, 0.4, 3, "CLONK-CLONK!")
		S.seq({
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 0.75, cS)
				S.say(bots[N].head, "TUTTI INSIEME...", c, 0.7)
				st.hop = 0.8
				S.anim(0.6, function(a)
					st.all = math.floor(a * 6) % 2
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				st.hop = 0
				st.all = 1
				st.frozen = true
				S.show("label", P + UP * 7, { tx = "...E STOP!", c = c, size = 1.3 })
				S.show("glitch", P + UP * 2, { c = c, c2 = cS, dur = 0.8 })
				local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 6, stun = 0.9, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.4, 1, u)
				end
			end },
			{ 2.9, function()
				S.say(bots[1].head, "BIP. FINE DEL BALLO.", cS, 0.5)
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wave(ps, item)
		end,
	}
end
