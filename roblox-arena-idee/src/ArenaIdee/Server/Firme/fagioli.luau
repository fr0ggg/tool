-- FAGIOLI (stella J, move): decolli col barattolo di fagioli come sempre. In piu' il barattolo ti scappa
-- di mano, fa una capriola in aria e atterra in piedi davanti al nemico: "TUNK!". Il coperchio salta via,
-- il barattolo si piega piano verso di lui (la corsia rossa per terra e' l'avviso) e poi "SPLOSH!": un'ONDATA
-- di fagioli al sugo corre sul prato e lo travolge, lasciandolo tutto appiccicoso e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(195, 200, 210)
	local SAUCE = Color3.fromRGB(205, 70, 40)
	local BEAN = Color3.fromRGB(150, 85, 45)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)

	local function ondata(ps, item)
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
		local cS = G.fxColor(item.fx, item.colors[2] or SAUCE)
		local cB = item.colors[1] or BEAN
		local start = G.pos(u) + UP * 3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = P - d * 7
		local L = 3.4
		local can = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 2.6, 2.6), color = TIN, mat = "Metal", life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2.7, 2.7), color = cS, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.5, 2.5), color = TIN, mat = "Metal", life = L })
		local st = { pos = start, tilt = 0, lid = 0, roll = 0 }
		S.loop(function(dt, t)
			if not can.Parent then
				return false
			end
			-- base del barattolo in st.pos: si piega in avanti sul bordo davanti
			local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.roll, 0, 0)
				* CFrame.new(0, 0, -1.3) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.new(0, 0, 1.3)
			can.CFrame = base * CFrame.new(0, 1.6, 0) * Z90
			band.CFrame = base * CFrame.new(0, 1.6, 0) * Z90
			lid.CFrame = base * CFrame.new(0, 3.25, 1.25) * CFrame.Angles(st.lid, 0, 0) * CFrame.new(0, 0, -1.25) * Z90
			return true
		end, L)
		S.say(u.model, "OPS! IL BARATTOLO!", cB, 0.8)
		-- capriola in aria fino davanti al nemico
		S.anim(0.5, function(a)
			st.pos = start:Lerp(A, a) + UP * (8 * 4 * a * (1 - a))
			st.roll = a * math.pi * 4
		end, function()
			st.roll = 0
			st.pos = A
			S.fx("thud", { pos = A, r = 2 })
			S.show("label", A + UP * 5, { tx = "TUNK!", c = TIN, size = 0.8 })
		end)
		local wave = {}
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.lid = 2.3 * S.ease.out(a)
				end)
				S.say(lid, "STAP!", TIN, 0.5)
				-- corsia d'avviso e cerchio sul nemico
				local len = 13
				S.part({ size = Vector3.new(6, 0.06, len), cf = S.face(A + d * (len / 2) + UP * 0.08, d), color = cS, neon = true, transp = 0.6, life = 0.85 })
				S.warn(P, 3.5, 0.85, cS)
				S.anim(0.8, function(a)
					st.tilt = 1.25 * a + math.sin(a * 40) * 0.04
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", A + UP * 6, { tx = "SPLOSH!", c = cS, size = 1.3 })
				local front = S.part({ size = Vector3.new(6, 1.4, 2.6), color = cS, mat = "Glass", transp = 0.15, life = 1.2 })
				wave[1] = front
				for i = 1, 5 do
					wave[i + 1] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cB, life = 1.2 })
				end
				local seen = {}
				local A2, B2 = A + d * 1.5, A + d * 13
				local prev = A2 + UP * 1.5
				S.anim(0.6, function(a)
					local p = A2:Lerp(B2, S.ease.out(a))
					local h = 1 - a * 0.5
					front.Size = Vector3.new(6, 1.4 * h, 2.6)
					front.CFrame = S.face(p + UP * 0.7 * h, d)
					local right = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 5 do
						local b = wave[i + 1]
						b.CFrame = CFrame.new(p + right * ((i - 3) * 1.2) + UP * (1.5 * h + math.abs(math.sin(a * 12 + i)) * 0.8))
					end
					if u.alive then
						local cur = p + UP * 1.5
						S.sweep(u, prev, cur, 3, 10 * k, { knock = 22, slow = 2, fx = item.fx, bag = bag }, seen)
						prev = cur
					end
				end, function()
					for i = 1, #wave do
						S.fade(wave[i], 0.4)
					end
					S.show("glyphs", B2 + UP * 2, { tx = "o", c = cB, n = 6 })
				end)
				S.anim(0.3, function(a)
					st.tilt = 1.25 + 0.35 * a
				end)
			end },
			{ 2.6, function()
				S.fade(can, 0.5)
				S.fade(band, 0.5)
				S.fade(lid, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ondata(ps, item)
		end,
	}
end
