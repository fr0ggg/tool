-- VAPORIZZATORE (stella S, shoot): gli spruzzi che fanno girare a vuoto restano. Al primo colpo e poi ogni
-- quattro ai piedi del nemico atterra un VASETTO con un germoglio, e accanto arriva il vaporizzatore gigante
-- che lo innaffia piano, puntato verso la terra: "HAI SETE?", "PSS! PSS!". Il germoglio beve felice e "CRESCI!":
-- in un attimo diventa una pianta enorme e la sua foglia piu' grande lo solleva in alto (il cerchio avvisa).
-- Ma l'acqua era troppa: "TROPPA ACQUA!", la pianta si scrolla come un cagnolino bagnato e gli tira addosso
-- una raffica di goccioline che lo fa girare confuso. Poi torna piccola nel vaso: "GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(150, 210, 255)
	local HEAD = Color3.fromRGB(245, 245, 250)
	local POT = Color3.fromRGB(200, 110, 70)
	local LEAF = Color3.fromRGB(80, 180, 80)
	local DROP = Color3.fromRGB(170, 225, 255)

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.mistT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or GLASS
		local cH = item.colors[2] or HEAD
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P - d * 2.2 - side * 1.8
		local Bp = Q - d * 2.5 + UP * 4.5
		local Bf = CFrame.lookAt(Bp, Bp + G.flatDir(Bp, Q)) * CFrame.Angles(-0.6, 0, 0)
		local L = 3.2
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.7, 1.7), color = cB, mat = "Glass", transp = 0.2, life = L })
		local head = S.part({ size = Vector3.new(1.1, 0.8, 1.8), color = cH, life = L })
		local trig = S.part({ size = Vector3.new(0.35, 1, 0.35), color = cH, life = L })
		local pot = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = POT, mat = "Slate", life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.45, 0.45), color = LEAF, life = L })
		local leaves = {}
		for i = 1, 4 do
			leaves[i] = S.part({ size = Vector3.new(0.2, 0.6, 0.9), color = LEAF, mat = "Grass", life = L })
		end
		-- by = arrivo del vaporizzatore, py = caduta del vaso, h = altezza della pianta, shake = scrollata, sq = grilletto
		local st = { by = 8, py = 10, h = 0.5, shake = 0, sq = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local bf = Bf + UP * st.by
			body.CFrame = bf * CFrame.Angles(0, 0, math.pi / 2)
			head.CFrame = bf * CFrame.new(0, 1.9, -0.2)
			trig.CFrame = bf * CFrame.new(0, 1.2, -1 + st.sq * 0.4) * CFrame.Angles(-0.3, 0, 0)
			local pb = Q + UP * (0.8 + st.py)
			pot.CFrame = CFrame.new(pb) * CFrame.Angles(0, 0, math.pi / 2)
			local h = st.h
			local sw = math.sin(t * 30) * 0.18 * st.shake
			local top = pb + UP * 0.8
			local tipP = top + (UP * h + side * sw * h):Unit() * h
			stem.Size = Vector3.new(h, 0.45 + h * 0.06, 0.45 + h * 0.06)
			stem.CFrame = CFrame.lookAt((top + tipP) / 2, tipP) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 4 do
				local a = i * math.pi / 2 + t * 0.6
				local s = 0.6 + h * 0.35
				local at = top:Lerp(tipP, 0.45 + i * 0.13)
				leaves[i].Size = Vector3.new(0.2, s * 0.5, s)
				leaves[i].CFrame = CFrame.new(at) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -s / 2) * CFrame.Angles(0.5 + sw * 3, 0, 0)
			end
			st.tip = tipP
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.py = 10 * (1 - a * a)
			st.by = 8 * (1 - S.ease.out(a))
		end, function()
			S.fx("thud", { pos = Q, r = 1.5 })
			S.say(body, "HAI SETE?", cB, 0.6)
		end)
		S.warn(P, 3, 0.85, c)
		local function puff(t0)
			G.after(t0, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.sq = math.sin(a * math.pi)
				end)
				S.show("label", Bp + UP * 2, { tx = "PSS!", c = cB, size = 0.7 })
				S.show("smoke", Q + UP * 2, { c = DROP, c2 = Color3.new(1, 1, 1), n = 5, r = 1 })
				local h0 = st.h
				S.anim(0.2, function(a)
					st.h = h0 + 0.5 * a
				end)
			end, "vaporizzatore pss")
		end
		puff(0.35)
		puff(0.65)
		S.seq({
			{ 1.0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRESCI!", c = LEAF, size = 1.1 })
				local h0 = st.h
				S.anim(0.25, function(a)
					st.h = h0 + (9 - h0) * S.ease.back(a)
				end)
				S.hit(u, P, 3, 4 * k, { knock = 4, up = 26, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				if u.alive then
					S.warn(P, 5.5, 0.8, DROP)
					S.say(st.tip or P + UP * 8, "TROPPA ACQUA!", cB, 0.7)
				end
			end },
			{ 1.8, function()
				S.anim(0.5, function(a)
					st.shake = a
				end)
			end },
			{ 2.3, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("props", (st.tip or P) - UP * 2, { c = DROP, c2 = cB, mode = "ball", n = 12, r = 5 })
				S.show("ring", P + UP, { c = DROP, r = 6 })
				local _, list = S.hit(u, P, 5.5, 6 * k, { knock = 22, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.5, function()
				S.anim(0.35, function(a)
					st.shake = 1 - a
					st.h = 9 - 8 * a
				end)
				S.say(pot, "GRAZIE!", LEAF, 0.5)
			end },
			{ 2.95, function()
				S.fade(body, 0.2)
				S.fade(head, 0.2)
				S.fade(trig, 0.2)
				S.fade(pot, 0.2)
				S.fade(stem, 0.2)
				for i = 1, 4 do
					S.fade(leaves[i], 0.2)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.mistT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
