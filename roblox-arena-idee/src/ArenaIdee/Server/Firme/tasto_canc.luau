-- TASTO CANC (stella O, beam): il raggio che cancella resta. Al primo raggio e poi ogni quattro, per terra
-- compare una riga di testo: cinque tasselli bianchi in fila, e il nemico sta in piedi sull'ultimo. In testa
-- alla riga lampeggia il CURSORE nero. "CANC! CANC! CANC!": il cursore non si muove, cancella il tassello
-- davanti a se' e tutta la riga scivola verso di lui, nemico compreso. Quando tocca al tassello del nemico
-- (il cerchio e' l'avviso): "CANC!", sparisce anche lui dalla riga e vola via stordito: "TESTO CANCELLATO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local INK = Color3.fromRGB(25, 25, 30)
	local RED = Color3.fromRGB(230, 50, 60)
	local GAP = 2.4

	local function erase(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or WHITE
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = d:Cross(UP).Unit
		local L = 3.6
		-- il cursore sta a sinistra del primo tassello; il nemico e' sul quinto
		local C = P - s * (4 * GAP + 1.5)
		local st = { shift = 0, gone = 0 }
		local tiles, marks = {}, {}
		for i = 1, 5 do
			tiles[i] = S.part({ size = Vector3.new(2, 0.4, 2), color = (i == 5) and c or cT, life = L })
			marks[i] = S.part({ size = Vector3.new(0.5, 0.45, 1.3), color = INK, life = L })
		end
		local cur = S.part({ size = Vector3.new(0.4, 5, 0.4), color = INK, neon = false, life = L })
		local function tilePos(i)
			return P - s * ((5 - i) * GAP + st.shift) + UP * 0.2
		end
		S.loop(function(dt, t)
			if not cur.Parent then
				return false
			end
			cur.CFrame = CFrame.new(C + UP * 2.5)
			cur.Transparency = (math.floor(t * 4) % 2 == 0) and 0 or 0.85
			for i = st.gone + 1, 5 do
				local cf = S.face(tilePos(i), d)
				tiles[i].CFrame = cf
				marks[i].CFrame = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, (i % 2 == 0) and 0.5 or -0.3, 0)
			end
			return true
		end, L)
		S.say(u.model, "CANC!", c, 0.6)
		S.say(C + UP * 6, "SELEZIONE: TU", INK, 0.8)
		S.warn(P, 3, 0.9, c)
		-- cancella il tassello numero i (1..4): la riga scivola di un posto verso il cursore
		local function del(i)
			if not (u.alive and tiles[i].Parent) then
				return
			end
			st.gone = i
			S.show("props", tiles[i].Position + UP, { c = cT, n = 5, mode = "cube" })
			S.show("label", C + UP * 6, { tx = "CANC!", c = c, size = 0.7 + i * 0.1 })
			S.remove(tiles[i], 0)
			S.remove(marks[i], 0)
			local from = st.shift
			S.anim(0.18, function(a)
				st.shift = from + GAP * S.ease.out(a)
			end, function()
				-- il nemico viene trascinato verso il cursore (spinta da dietro)
				local here = tilePos(5)
				S.hit(u, here + s * 1.2, 3.4, 1.5 * k, { knock = 7, fx = item.fx, bag = bag })
				if i < 4 then
					S.warn(here - s * GAP, 3, 0.55, c)
				end
			end)
		end
		S.seq({
			{ 0.9, function() del(1) end },
			{ 1.3, function() del(2) end },
			{ 1.7, function() del(3) end },
			{ 2.1, function()
				del(4)
				S.warn(C + s * 1.5, 3.2, 0.6, c)
				S.say(C + UP * 7, "E ORA TU...", INK, 0.6)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				local here = tilePos(5)
				S.fx("poof", { c = cT, pos = here + UP, r = 3 })
				S.show("glyphs", here + UP * 2, { tx = "abc", c = INK, n = 8, mode = "burst" })
				S.remove(tiles[5], 0)
				S.remove(marks[5], 0)
				st.gone = 5
				S.hit(u, here, 3.2, 9 * k, { knock = 18, up = 10, stun = 0.8, fx = item.fx, bag = bag })
				S.show("label", here + UP * 7, { tx = "TESTO CANCELLATO", c = c, size = 1.2 })
			end },
			{ 3.2, function()
				S.fade(cur, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cancT or 0) then
				return
			end
			w.cancT = G.now() + 3.4
			erase(ps, item)
		end,
	}
end
