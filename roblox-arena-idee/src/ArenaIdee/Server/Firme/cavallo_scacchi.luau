-- CAVALLO DEGLI SCACCHI (stella O, summon): il cavallo salta a L e atterra in testa ai nemici, come sempre.
-- In piu' ogni tanto disegna la sua STELLA: attorno al nemico si accendono le otto caselle dove un cavallo
-- puo' saltare. Lui ci rimbalza sopra a L, "TOC! TOC! TOC! TOC!", e ogni casella toccata tira un raggio fino
-- alla casella di mezzo. Stella chiusa: la casella di mezzo diventa rossa (l'avviso) e "HIIII!", il cavallo
-- ci piomba sopra a zoccoli uniti e fa saltare in aria chi c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local Q = 2.6
	-- le otto mosse del cavallo, in giro
	local L = { { 1, 2 }, { 2, 1 }, { 2, -1 }, { 1, -2 }, { -1, -2 }, { -2, -1 }, { -2, 1 }, { -1, 2 } }

	local function star(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[2] or Color3.fromRGB(240, 240, 235)
		local cB = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local function sq(o)
			return S.ground(P + side * (o[1] * Q) + d * (o[2] * Q))
		end
		local tiles = {}
		for i = 1, 8 do
			tiles[i] = S.part({ size = Vector3.new(Q - 0.2, 0.2, Q - 0.2), cf = S.face(sq(L[i]) + UP * 0.1, d), color = (i % 2 == 0) and cB or cW, life = 3 })
		end
		local mid = S.part({ size = Vector3.new(Q - 0.2, 0.25, Q - 0.2), cf = S.face(P + UP * 0.12, d), color = cW, life = 3 })
		S.say(me.model, "A ELLE!", cW, 0.6)
		local hops = { 8, 2, 4, 6 }
		local function hop(to, time, high, done)
			local from = me.pos
			me.facing = G.flatDir(from, to)
			S.anim(time, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(from:Lerp(to, a))
				me.hover = high * 4 * a * (1 - a)
			end, function()
				me.hover = 0
				if done then
					done()
				end
			end)
		end
		for n = 1, 4 do
			G.after(0.15 + (n - 1) * 0.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local i = hops[n]
				hop(sq(L[i]), 0.3, 4, function()
					if not tiles[i].Parent then
						return
					end
					tiles[i].Material = Enum.Material.Neon
					tiles[i].Color = c
					S.show("label", sq(L[i]) + UP * 3, { tx = "TOC!", c = c, size = 0.6 })
					S.fx("line", { c = c, from = sq(L[i]) + UP * 0.4, to = P + UP * 0.4, w = 0.4 })
					S.fx("thud", { pos = sq(L[i]), r = 1.2 })
				end)
			end, "cavallo salto")
		end
		-- stella chiusa: la casella di mezzo diventa rossa
		G.after(1.6, function()
			if not (mid.Parent and S.alive(rec)) then
				return
			end
			mid.Material = Enum.Material.Neon
			mid.Color = RED
			S.warn(P, Q * 1.4, 0.7, RED)
			S.say(me.model, "HIIII!", RED, 0.7)
		end, "cavallo avviso")
		G.after(2.0, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			hop(P, 0.3, 7, function()
				if not S.alive(rec) then
					return
				end
				S.fx("quake", { pos = P, r = Q * 2 })
				S.show("ring", P + UP * 0.5, { c = c, r = Q * 2.5 })
				S.show("label", P + UP * 5, { tx = "SCACCO!", c = RED, size = 1.2 })
				S.hit(me, P, Q * 1.4, 9 * k, { knock = 20, up = 18, stun = 0.4, fx = item.fx, bag = rec })
				for i = 1, 8 do
					S.fade(tiles[i], 0.5)
				end
				S.fade(mid, 0.5)
			end)
		end, "cavallo schianto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				fn = function(me, t)
					return star(me, t, rec)
				end,
			}
		end,
	}
end
