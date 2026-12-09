-- MUTA (stella P, transform): diventi acqua e scivoli via come una foca, come sempre. Ma la MUTA VUOTA resta
-- in piedi da sola! Saluta con le maniche flosce, "CIAO!", e cammina ciondolando fino al nemico. Lo stringe
-- in un "ABBRACCIO GOMMOSO!" (il cerchio e' l'avviso) che lo lascia appiccicato, poi si riempie d'acqua,
-- "GLU GLU GLU...", e si gonfia, si gonfia... finche' scoppia come un gavettone: "SPLOSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 32, 40)
	local BLUE = Color3.fromRGB(40, 110, 220)
	local WATER = Color3.fromRGB(90, 190, 245)

	local function suit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or BLACK
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, WATER)
		local L = 3.1
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local function mk(sz, col)
			return S.part({ size = sz, color = col, mat = "Fabric", life = L })
		end
		local torso = mk(Vector3.new(2, 2.4, 1.1), cA)
		local zip = S.part({ size = Vector3.new(0.2, 2.2, 0.1), color = cB, neon = true, life = L })
		local armL, armR = mk(Vector3.new(0.5, 2.6, 0.5), cB), mk(Vector3.new(0.5, 2.6, 0.5), cB)
		local legL, legR = mk(Vector3.new(0.7, 2.4, 0.7), cA), mk(Vector3.new(0.7, 2.4, 0.7), cA)
		local collar = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cB, life = L })
		local st = { pos = O + d * 2.5, walk = 0, hug = 0, fill = 0, wave = 1 }
		S.loop(function(dt, t)
			if not torso.Parent then
				return false
			end
			local s = 1 + st.fill * 0.9
			local wob = math.sin(t * 16) * 0.06 * st.fill
			local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, 2.4 * s, 0) * CFrame.Angles(0, 0, wob)
			torso.Size = Vector3.new(2, 2.4, 1.1) * s
			torso.CFrame = base
			zip.CFrame = base * CFrame.new(0, 0, 0.6 * s)
			collar.CFrame = base * CFrame.new(0, 1.3 * s, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local sw = math.sin(t * 10) * 0.6 * st.walk
			legL.CFrame = base * CFrame.new(-0.5 * s, -2.2 * s, 0) * CFrame.Angles(sw, 0, 0)
			legR.CFrame = base * CFrame.new(0.5 * s, -2.2 * s, 0) * CFrame.Angles(-sw, 0, 0)
			-- le maniche flosce: salutano, poi si chiudono nell'abbraccio
			local flop = math.sin(t * 7) * 0.5 * st.wave
			local open = 1.4 * (1 - st.hug)
			armL.CFrame = base * CFrame.new(-1.3 * s, 0.6 * s, -st.hug * 1.2) * CFrame.Angles(-st.hug * 1.5, 0, -open - flop) * CFrame.new(0, -1, 0)
			armR.CFrame = base * CFrame.new(1.3 * s, 0.6 * s, -st.hug * 1.2) * CFrame.Angles(-st.hug * 1.5, 0, open + flop) * CFrame.new(0, -1, 0)
			if st.fill > 0 then
				torso.Color = cA:Lerp(WATER, st.fill * 0.7)
			end
			return true
		end, L)
		S.say(torso, "CIAO!", cB, 0.6)
		S.warn(P, 3.4, 1.2, c)
		local from = st.pos
		local to = P - d * 1.6
		st.walk = 1
		S.anim(0.95, function(a)
			st.pos = from:Lerp(to, a) + UP * math.abs(math.sin(a * math.pi * 4)) * 0.3
		end, function()
			st.walk = 0
		end)
		S.seq({
			{ 1.0, function()
				st.wave = 0
				S.anim(0.2, function(a)
					st.hug = a
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ABBRACCIO GOMMOSO!", c = cB, size = 0.9 })
				local _, list = S.hit(u, P, 3.4, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.3, 1, u)
				end
				S.say(torso, "GLU GLU GLU...", WATER, 0.9)
				S.warn(P, 4, 1.15, c)
				S.anim(1.1, function(a)
					st.fill = a
				end)
			end },
			{ 2.35, function()
				S.remove(torso)
				S.remove(zip)
				S.remove(collar)
				S.fade(armL, 0.15)
				S.fade(armR, 0.15)
				S.fade(legL, 0.15)
				S.fade(legR, 0.15)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPLOSH!", c = WATER, size = 1.4 })
				S.show("props", P + UP * 3, { mode = "ball", c = WATER, n = 12, size = 0.45 })
				S.fx("pop", { c = WATER, pos = P + UP * 3, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 20, up = 6, slow = 1.5, fx = item.fx, bag = bag })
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
				suit(ps, item)
			end, "muta")
		end,
	}
end
