-- MAIS CANDITO (stella R, shoot): le raffiche di caramelle a punta che incollano i piedi restano. Al primo
-- colpo e poi ogni sei, attorno al nemico piovono tre MAIS CANDITI giganti che si piantano di punta per
-- terra, "TUC! TUC! TUC!". Poi si piegano verso di lui uno alla volta, "TOC!", finche' le teste appiccicose
-- si toccano sopra di lui come una TENDA DI CARAMELLA (il cerchio e' l'avviso): "INCOLLATO!", e lui resta
-- coi piedi attaccati. Alla fine la tenda si stacca di scatto e i tre mais schizzano via in briciole dolci.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local WHITE = Color3.fromRGB(252, 250, 240)
	local R = 3
	-- strati del mais dalla punta (bianca, stretta) alla base (gialla, larga): colore, diametro, centro, lunghezza
	local LAYERS = { { 3, 0.8, 0.6, 1.2 }, { 2, 1.6, 2.0, 1.6 }, { 1, 2.3, 3.6, 1.7 } }

	local function tent(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.tendaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or YELLOW, item.colors[2] or ORANGE, item.colors[3] or WHITE }
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local a0 = math.random() * math.pi * 2
		local L = 2.6
		local corns = {}
		for i = 1, 3 do
			local a = a0 + (i - 1) * math.pi * 2 / 3
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local cn = { spot = S.ground(P + out * R), inw = -out, lean = 0, drop = 14, parts = {} }
			for j = 1, 3 do
				local ly = LAYERS[j]
				cn.parts[j] = S.part({ shape = "Cylinder", size = Vector3.new(ly[4], ly[2], ly[2]), color = cols[ly[1]], life = L })
			end
			corns[i] = cn
		end
		-- lean: 0 = dritto, 1 = piegato fin sopra il nemico (le basi si toccano al centro)
		local full = math.asin(math.min(1, R / 4.4))
		S.loop(function()
			if not (corns[1].parts[1].Parent and u.alive) then
				return false
			end
			for i = 1, 3 do
				local cn = corns[i]
				local phi = full * cn.lean
				local ax = UP * math.cos(phi) + cn.inw * math.sin(phi)
				local tip = cn.spot + UP * cn.drop
				for j = 1, 3 do
					local ly = LAYERS[j]
					local p = tip + ax * ly[3]
					cn.parts[j].CFrame = CFrame.lookAt(p, p + cn.inw) * CFrame.Angles(-phi, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			return true
		end, L)
		-- piovono di punta
		for i = 1, 3 do
			G.after((i - 1) * 0.1, function()
				local cn = corns[i]
				S.anim(0.25, function(a)
					cn.drop = 14 * (1 - a) * (1 - a)
				end, function()
					S.show("label", cn.spot + UP * 6, { tx = "TUC!", c = cols[2], size = 0.7 })
					S.fx("pop", { c = cols[1], pos = cn.spot, r = 1.2 })
				end)
			end, "mais pianta")
		end
		S.warn(P, R + 0.3, 1.2, c)
		-- si piegano uno alla volta
		for i = 1, 3 do
			G.after(0.45 + (i - 1) * 0.25, function()
				local cn = corns[i]
				S.anim(0.22, function(a)
					cn.lean = S.ease.back(a)
				end)
				S.show("label", P + UP * (6 + i * 0.6), { tx = "TOC!", c = cols[i], size = 0.8 })
			end, "mais piega")
		end
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "INCOLLATO!", c = cols[2], size = 1.2 })
				S.show("sparkle", P + UP * 5, { c = cols[1], n = 8 })
				local _, list = S.hit(u, P, R + 0.3, 5 * k, { knock = 2, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.2, 1, u)
				end
				S.warn(P, R + 1.5, 0.6, c)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STACCA!", c = cols[1], size = 1.3 })
				S.show("props", P + UP * 3, { c = cols[1], c2 = cols[2], n = 12, mode = "wedge" })
				S.hit(u, P, R + 1.5, 6 * k, { knock = 16, up = 7, fx = item.fx, bag = bag })
				for i = 1, 3 do
					local cn = corns[i]
					local from = cn.spot
					S.anim(0.4, function(a)
						cn.spot = from - cn.inw * (6 * a)
						cn.drop = 4 * math.sin(a * math.pi)
						cn.lean = 1 - 2 * a
					end)
					for j = 1, 3 do
						S.fade(cn.parts[j], 0.45)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.tendaT or 0) then
				return
			end
			tent(ps, item, w)
		end,
	}
end
