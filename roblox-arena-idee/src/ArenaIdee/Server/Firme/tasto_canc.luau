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
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = d:Cross(UP).Unit
		local L = 3.6
		-- i tasselli vanno dal primo (lontano) al quinto (sotto il nemico)
		local function tilePos(i)
			return P - s * ((5 - i) * GAP) + UP * 0.2
		end
		local st = { cur = tilePos(1) - s * 1.4 }
		local tiles = {}
		for i = 1, 5 do
			local cf = S.face(tilePos(i), d)
			tiles[i] = {
				S.part({ size = Vector3.new(2, 0.4, 2), color = (i == 5) and c or cT, cf = cf, life = L }),
				S.part({ size = Vector3.new(0.5, 0.45, 1.3), color = INK, cf = cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, (i % 2 == 0) and 0.5 or -0.3, 0), life = L }),
			}
		end
		local cur = S.part({ size = Vector3.new(0.4, 5, 0.4), color = INK, life = L })
		S.loop(function(dt, t)
			if not cur.Parent then
				return false
			end
			cur.CFrame = CFrame.new(st.cur + UP * 2.5)
			cur.Transparency = (math.floor(t * 4) % 2 == 0) and 0 or 0.85
			return true
		end, L)
		S.say(u.model, "CANC!", c, 0.6)
		S.say(st.cur + UP * 6, "SELEZIONE: TU", INK, 0.8)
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
			local from = st.cur
			S.anim(0.15, function(a)
				st.cur = from:Lerp(here + s * 1, S.ease.out(a))
			end)
		end
		S.seq({
			{ 0.8, function() del(1) end },
			{ 1.15, function() del(2) end },
			{ 1.45, function()
				S.warn(tilePos(4), 3.4, 0.65, c)
				S.warn(P, 3.2, 1.3, c)
			end },
			{ 1.5, function() del(3) end },
			{ 2.1, function()
				del(4)
				if u.alive then
					S.hit(u, tilePos(4), 3.4, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				end
				S.say(P + UP * 7, "E ORA TU...", INK, 0.6)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.fx("poof", { c = cT, pos = P + UP, r = 3 })
				S.show("glyphs", P + UP * 2, { tx = "abc", c = INK, n = 8, mode = "burst" })
				del(5)
				S.hit(u, P, 3.4, 11 * k, { knock = 18, up = 10, stun = 0.8, fx = item.fx, bag = bag })
				S.show("label", P + UP * 7, { tx = "TESTO CANCELLATO", c = c, size = 1.2 })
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
