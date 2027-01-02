-- BILANCIA (stella I, force): la forza che appesantisce resta. Al primo colpo e poi ogni terzo, accanto al
-- nemico spunta una BILANCIA A DUE PIATTI gigante e un piatto gli scivola sotto i piedi (l'avviso). Sull'altro
-- piatto cadono i pesi: "1 KG", "10 KG"... e al "100 KG!" il giogo scatta e lo catapulta in aria come una
-- piuma. Quando ricade, "PESANTISSIMO!": atterra col peso di un elefante e resta lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(215, 175, 70)
	local IRON = Color3.fromRGB(60, 60, 70)

	local function weigh(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cB = item.colors[1] or Color3.fromRGB(240, 240, 240)
		local cR = item.colors[2] or Color3.fromRGB(210, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 5 * sz
		local C = P + side * L
		local Hp = 6 * sz
		local post = S.part({ size = Vector3.new(0.8, Hp, 0.8), cf = CFrame.new(C + UP * Hp / 2), color = cB, mat = "Metal", life = 3.4 })
		local beam = S.part({ size = Vector3.new(0.5, 0.5, L * 2), color = BRASS, mat = "Metal", life = 3.4 })
		local pans, ropes = {}, {}
		for i = 1, 2 do
			pans[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.2 * sz, 4.2 * sz), color = (i == 1) and BRASS or cR, mat = "Metal", life = 3.4 })
			ropes[i] = S.part({ size = Vector3.new(0.15, 1, 0.15), color = IRON, life = 3.4 })
		end
		local st = { th = 0 }
		S.loop(function(dt, t)
			if not beam.Parent then
				return false
			end
			local Cp = C + UP * Hp
			local E = { Cp - side * L * math.cos(st.th) + UP * L * math.sin(st.th), Cp + side * L * math.cos(st.th) - UP * L * math.sin(st.th) }
			beam.CFrame = CFrame.lookAt((E[1] + E[2]) / 2, E[2])
			for i = 1, 2 do
				local pp = E[i] - UP * (Hp - 0.4)
				pans[i].CFrame = CFrame.new(pp) * CFrame.Angles(0, 0, math.pi / 2)
				ropes[i].Size = Vector3.new(0.15, Hp - 0.4, 0.15)
				ropes[i].CFrame = CFrame.new((E[i] + pp) / 2)
			end
			return true
		end, 3.4)
		S.warn(P, 2.6 * sz, 0.9, c)
		S.say(post, "PESIAMO!", cB, 0.7)
		local function tip(to, t)
			local from = st.th
			S.anim(t, function(a)
				st.th = from + (to - from) * S.ease.back(a)
			end)
		end
		local function drop(txt, size, at)
			local Q = C + side * L
			local wgt = S.part({ size = Vector3.new(size, size, size), color = IRON, mat = "Metal", life = 3 })
			S.fly(wgt, Q + UP * 14, Q + UP * (0.8 + size / 2), 0.3, 0)
			S.say(Q + UP * 4, txt, BRASS, 0.6)
			S.remove(wgt, 3.3 - at)
			return wgt
		end
		local wts = {}
		S.seq({
			{ 0.6, function()
				wts[1] = drop("1 KG", 0.8, 0.6)
			end },
			{ 0.9, function()
				tip(0.12, 0.3)
				if u.alive then
					S.hit(u, P, 2.6 * sz, 2 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = w })
				end
			end },
			{ 1.0, function()
				wts[2] = drop("10 KG", 1.3, 1.0)
			end },
			{ 1.3, function()
				tip(0.25, 0.3)
				if u.alive then
					S.hit(u, P, 2.6 * sz, 3 * k, { knock = 0, fx = item.fx, bag = w })
				end
			end },
			{ 1.4, function()
				wts[3] = drop("100 KG!", 2.2, 1.4)
			end },
			-- il giogo scatta: catapulta
			{ 1.7, function()
				tip(0.95, 0.15)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PESO PIUMA!", c = cB, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "~", c = cB, n = 6 })
				S.hit(u, P, 2.8 * sz, 8 * k, { knock = 10, up = 60, fx = item.fx, bag = w })
				S.warn(P, 3.6 * sz, 0.9, c)
			end },
			-- ricade pesantissimo
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PESANTISSIMO!", c = IRON, size = 1.2 })
				S.show("shake", P, { r = 18, size = 0.7 })
				S.fx("crater", { pos = P, r = 3 })
				S.hit(u, P, 3.6 * sz, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
			end },
			{ 2.9, function()
				S.fade(beam, 0.4)
				S.fade(post, 0.4)
				for i = 1, 2 do
					S.fade(pans[i], 0.4)
					S.fade(ropes[i], 0.4)
				end
				for i = 1, 3 do
					if wts[i] and wts[i].Parent then
						S.fade(wts[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			weigh(ps, item, w)
		end,
	}
end
