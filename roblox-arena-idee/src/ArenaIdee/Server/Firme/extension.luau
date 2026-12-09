-- EXTENSION (stella S, melee): la frustata di capelli finti lunghissimi resta. Al primo colpo e poi ogni tre,
-- sopra il nemico si aggancia a mezz'aria una MOLLETTA gigante e ne scende una treccia lunghissima che si
-- intreccia da sola, con un fiocco in fondo: "INTRECCIO...". La treccia si tira indietro e oscilla come il
-- batacchio di una campana: passa su di lui, "DIN!", torna indietro, "DON!" (ogni volta il cerchio avvisa).
-- Per finire gira in tondo come una giostrina sopra la sua testa e il fiocco spazza tutto attorno: "DAN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAIR = Color3.fromRGB(240, 195, 70)
	local HAIR2 = Color3.fromRGB(230, 140, 50)
	local BOW = Color3.fromRGB(250, 110, 170)
	local CLIP = Color3.fromRGB(200, 120, 230)
	local N = 5
	local LEN = 9.5

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.braidT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or HAIR
		local cB = item.colors[2] or HAIR2
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = P + UP * 11.5
		local L = 3.4
		local clip = S.part({ size = Vector3.new(3, 0.8, 1.2), color = CLIP, mat = "SmoothPlastic", life = L, cf = CFrame.new(O) })
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ size = Vector3.new(1.2, 0.9, LEN / N + 0.5), color = (i % 2 == 0) and cB or cA, mat = "Fabric", transp = 1, life = L })
		end
		local loopL = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BOW, life = L })
		local loopR = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BOW, life = L })
		-- th = oscillazione (piano di lato), cone = apertura del giro in tondo, phi = angolo del giro, shown = treccia fatta
		local st = { th = 0, cone = 0, phi = 0, spin = 0, shown = 0 }
		S.loop(function(dt, t)
			if not clip.Parent then
				return false
			end
			st.phi = st.phi + st.spin * dt
			local tip
			if st.cone > 0 then
				local flat = side * math.cos(st.phi) + d * math.sin(st.phi)
				tip = O + flat * math.sin(st.cone) * LEN - UP * math.cos(st.cone) * LEN
			else
				tip = O + side * math.sin(st.th) * LEN - UP * math.cos(st.th) * LEN
			end
			st.tip = tip
			local dirL = (tip - O).Unit
			for i = 1, N do
				local ctr = O:Lerp(tip, (i - 0.5) / N)
				seg[i].CFrame = CFrame.lookAt(ctr, ctr + dirL) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.6 or -0.6)
				seg[i].Transparency = (i <= st.shown) and 0 or 1
			end
			local bowCF = CFrame.lookAt(tip, tip + d)
			loopL.CFrame = bowCF * CFrame.new(-0.8, 0, 0)
			loopR.CFrame = bowCF * CFrame.new(0.8, 0, 0)
			return u.alive
		end, L)
		S.say(clip, "INTRECCIO...", cA, 0.7)
		S.anim(0.5, function(a)
			st.shown = math.floor(a * N + 0.99)
		end)
		S.anim(0.6, function(a)
			st.th = 1.15 * S.ease.inOut(a)
		end)
		local function swing(t0, from, to, tx)
			G.after(t0 - 0.6, function()
				if u.alive then
					S.warn(P, 3.2, 0.6, c)
				end
			end, "extension avviso")
			G.after(t0 - 0.35, function()
				S.anim(0.7, function(a)
					st.th = from + (to - from) * S.ease.inOut(a)
				end)
			end, "extension oscilla")
			G.after(t0, function()
				if u.alive and w.item == item then
					S.show("label", P + UP * 5, { tx = tx, c = BOW, size = 1 })
					S.hit(u, P, 3.2, 4 * k, { knock = 16, slow = 1, fx = item.fx, bag = bag })
				end
			end, "extension colpo")
		end
		swing(1.25, 1.15, -1.15, "DIN!")
		swing(1.95, -1.15, 1.15, "DON!")
		S.seq({
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.warn(P, 5.5, 0.75, cB)
				S.say(clip, "GIRO DI TRECCIA!", BOW, 0.6)
				st.th = 0
				st.phi = 0
				st.cone = 1.1
				S.anim(0.7, function(a)
					st.spin = 14 * a
					st.cone = 1.1 - 0.6 * a
				end)
			end },
			{ 3.05, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "DAN!", c = BOW, size = 1.3 })
				S.show("ring", P + UP, { c = cA, r = 6 })
				S.hit(u, P, 5.5, 6 * k, { knock = 24, up = 6, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 3.15, function()
				S.fade(clip, 0.2)
				S.fade(loopL, 0.2)
				S.fade(loopR, 0.2)
				for i = 1, N do
					S.fade(seg[i], 0.2)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.braidT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
