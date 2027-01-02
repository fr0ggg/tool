-- CHIAVE DINAMOMETRICA (stella Q, melee): le chiavate che sbalzano restano. Al primo colpo e poi ogni
-- quarto accanto al nemico spunta un BULLONE gigante e la chiave ci si incastra sopra: stringe a scatti,
-- "20... 40... 60... 80 Nm", con la barra della coppia che si riempie (il cerchio e' l'avviso). Arrivata
-- al massimo fa "CLIC!" e tutta la forza accumulata la fa girare di colpo: il manico spazza il nemico via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local RED = Color3.fromRGB(210, 45, 40)
	local BOLT = Color3.fromRGB(120, 125, 135)

	local function torque(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.coppiaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local B = P - d * 4
		local life = 2.9
		local bolt = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.4, 2.4), color = BOLT, mat = "Metal", life = life })
		local head = S.part({ shape = "Cylinder", size = Vector3.new(1, 2, 2), color = cS, mat = "Metal", life = life })
		local bar = S.part({ size = Vector3.new(0.7, 0.5, 7), color = cS, mat = "Metal", life = life })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.9, 0.9), color = cR, life = life })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = Color3.fromRGB(250, 250, 240), life = life })
		local needle = S.part({ size = Vector3.new(0.1, 0.12, 0.55), color = cR, neon = true, life = life })
		-- th = angolo del manico, y = quota (cala dall'alto), sink = quanto e' affondato il bullone, nd = lancetta
		local base = math.atan2(d.Z, d.X) + math.pi / 2
		local st = { th = base, y = 9, sink = 0, nd = 0 }
		S.loop(function()
			if not bar.Parent then
				return false
			end
			if not st.free then
				bolt.CFrame = CFrame.new(B + UP * (0.8 - st.sink)) * CFrame.Angles(0, st.th, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local C = B + UP * (1.6 - st.sink + st.y)
			local hd = Vector3.new(math.cos(st.th), 0, math.sin(st.th))
			head.CFrame = CFrame.new(C) * CFrame.Angles(0, 0, math.pi / 2)
			bar.CFrame = CFrame.lookAt(C + hd * 4.2, C + hd * 10)
			grip.CFrame = CFrame.lookAt(C + hd * 7.2, C + hd * 10) * CFrame.Angles(0, math.pi / 2, 0)
			dial.CFrame = CFrame.new(C + hd * 2.4 + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
			needle.CFrame = CFrame.lookAt(C + hd * 2.4 + UP * 0.52, C + hd * 2.4 + UP * 0.52 + hd) * CFrame.Angles(0, -1.2 + st.nd * 2.4, 0) * CFrame.new(0, 0, -0.25)
			return true
		end, life)
		S.say(u.model, "SERRAGGIO A REGOLA D'ARTE!", cS, 0.8)
		S.fx("thud", { pos = B, r = 1.5 })
		S.anim(0.3, function(a)
			st.y = 9 * (1 - S.ease.out(a))
		end)
		S.show("meter", B + UP * 3, { tx = "COPPIA", c = cR, c2 = cS, dur = 1.1 })
		S.warn(B, 8.5, 1.15, c)
		for n = 1, 4 do
			S.seq({ { 0.3 + n * 0.2, function()
				if not (u.alive and bar.Parent) then
					return
				end
				local th0 = st.th
				S.anim(0.1, function(a)
					st.th = th0 - 0.22 * a
					st.nd = (n - 1 + a) / 4
				end)
				st.sink = n * 0.15
				S.show("label", B + UP * (3 + n * 0.5), { tx = (n * 20) .. " Nm", c = cS, size = 0.55 + n * 0.08 })
			end } })
		end
		S.seq({
			{ 1.3, function()
				if not (u.alive and bar.Parent) then
					return
				end
				S.show("label", B + UP * 6, { tx = "CLIC!", c = cR, size = 1.4 })
				S.shake(B, 0.5)
				local th0 = st.th
				S.anim(0.3, function(a)
					st.th = th0 - math.pi * 2.25 * S.ease.out(a)
				end)
				S.hit(u, B, 8.5, 12 * k, { knock = 42, up = 12, stun = 0.5, fx = item.fx, bag = bag })
				S.show("ring", B + UP * 1, { c = c, c2 = cS, r = 8.5, n = 2 })
			end },
			{ 1.8, function()
				S.say(B + UP * 3, "STRAPPATO! PING!", cS, 0.6)
				st.free = true
				S.fly(bolt, bolt.Position, B + UP * 10 - d * 3, 0.5, 2, function()
					S.fx("pop", { c = cS, pos = bolt.Position, r = 1.5 })
					S.remove(bolt)
				end, 2)
			end },
			{ 2.3, function()
				S.fade(head, 0.4)
				S.fade(bar, 0.4)
				S.fade(grip, 0.4)
				S.fade(dial, 0.4)
				S.fade(needle, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.coppiaT or 0) then
				return
			end
			torque(ps, item, w)
		end,
	}
end
