-- TASTO CANC (stella O, beam): il raggio che cancella resta. Al primo raggio e poi ogni quattro, per terra
-- compare una riga di testo: cinque tasselli bianchi con le loro letterine nere, e il nemico sta in piedi
-- sull'ultimo, quello rosso. In fondo alla riga lampeggia il CURSORE nero: "CANC! CANC! CANC!", avanza a
-- scatti e cancella i tasselli uno alla volta (si sbriciolano in pixel). Quando arriva al tassello del
-- nemico (il cerchio e' l'avviso): "CANC!", sparisce anche lui dalla riga e vola via stordito: "TESTO CANCELLATO".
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
		local st = { P = S.ground(G.pos(e)), x = 1, locked = false }
		local d = G.flatDir(G.pos(u), st.P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = d:Cross(UP).Unit
		local L = 3
		-- i tasselli vanno dal primo (lontano) al quinto (sotto il nemico): la riga gli segue i piedi
		-- finche' non compare il cerchio d'avviso, poi resta ferma
		local function tilePos(i)
			return st.P - s * ((5 - i) * GAP) + UP * 0.2
		end
		local tiles = {}
		for i = 1, 5 do
			tiles[i] = {
				S.part({ size = Vector3.new(2, 0.4, 2), color = (i == 5) and c or cT, life = L }),
				S.part({ size = Vector3.new(0.5, 0.45, 1.3), color = INK, life = L }),
			}
		end
		local cur = S.part({ size = Vector3.new(0.4, 5, 0.4), color = INK, life = L })
		S.loop(function(dt, t)
			if not cur.Parent then
				return false
			end
			if not st.locked and e.alive then
				st.P = S.ground(G.pos(e))
			end
			for i = 1, 5 do
				if tiles[i][1].Parent then
					local cf = S.face(tilePos(i), d)
					tiles[i][1].CFrame = cf
					tiles[i][2].CFrame = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, (i % 2 == 0) and 0.5 or -0.3, 0)
				end
			end
			cur.CFrame = CFrame.new(st.P - s * ((5 - st.x) * GAP + 1.4) + UP * 2.5)
			cur.Transparency = (math.floor(t * 4) % 2 == 0) and 0 or 0.85
			return true
		end, L)
		S.say(u.model, "CANC!", c, 0.6)
		S.say(cur, "SELEZIONE: TU", INK, 0.8)
		-- cancella il tassello i: si sbriciola e il cursore scatta al posto suo
		local function del(i)
			if not (u.alive and tiles[i][1].Parent) then
				return
			end
			local here = tilePos(i)
			S.show("props", here + UP, { c = cT, n = 5, mode = "cube" })
			S.show("label", here + UP * 5, { tx = "CANC!", c = c, size = 0.7 + i * 0.1 })
			S.remove(tiles[i][1], 0)
			S.remove(tiles[i][2], 0)
			S.anim(0.15, function(a)
				st.x = i + S.ease.out(a)
			end)
		end
		local P = st.P
		S.seq({
			{ 0.5, function() del(1) end },
			{ 0.85, function() del(2) end },
			{ 1.2, function()
				st.locked = true
				P = st.P
				S.warn(tilePos(4), 3.4, 0.6, c)
				S.warn(P, 3.4, 0.85, c)
				del(3)
			end },
			{ 1.8, function()
				del(4)
				if u.alive then
					S.hit(u, tilePos(4), 3.4, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				end
				S.say(P + UP * 7, "E ORA TU...", INK, 0.6)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.fx("poof", { c = cT, pos = P + UP, r = 3 })
				S.show("glyphs", P + UP * 2, { tx = "abc", c = INK, n = 8, mode = "burst" })
				del(5)
				S.hit(u, P, 3.4, 11 * k, { knock = 18, up = 10, stun = 0.8, fx = item.fx, bag = bag })
				S.show("label", P + UP * 7, { tx = "TESTO CANCELLATO", c = c, size = 1.2 })
			end },
			{ 2.5, function()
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
