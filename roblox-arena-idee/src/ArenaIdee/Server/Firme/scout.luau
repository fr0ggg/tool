-- SCOUT (stella T, summon): la squadriglia di scout arriva e lega i nemici con i nodi, come sempre. In piu'
-- ogni tanto il capo squadriglia alza la tavoletta dei nodi: "NODO A OTTO!". Per terra una lunga corda si
-- stende da sola disegnando un grande 8, con il nemico dentro un occhiello (il cerchio e' l'avviso). Gli
-- scout afferrano i capi: "UNO, DUE... TIRA!", l'8 si stringe e lo lega stretto stretto. Poi accanto a lui
-- spunta l'asta col gagliardetto verde, la corda ci corre su e "OH ISSA!": il nemico viene tirato su in aria
-- come all'alzabandiera, mentre il capo controlla soddisfatto: "BEL NODO, RAGAZZI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(205, 175, 115)
	local BOARD = Color3.fromRGB(150, 100, 55)
	local PENNANT = Color3.fromRGB(60, 150, 70)
	local NR = 14
	local LOB = 4.2

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			p.CFrame = CFrame.new(a)
			return
		end
		p.Size = Vector3.new(w, w, v.Magnitude)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function knot(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.scoutBusy or 0) then
			return false
		end
		rec.scoutBusy = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or Color3.fromRGB(50, 90, 50)
		local c = G.fxColor(item.fx, PENNANT)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- l'8 e' centrato di lato: l'occhiello destro abbraccia il nemico
		local C = P - side * LOB * 0.7
		local L = 3.3
		S.hold(me, 2.6)
		local board = S.part({ size = Vector3.new(2.2, 1.6, 0.2), color = BOARD, mat = "Wood", life = 2.4 })
		local seg = {}
		for i = 1, NR do
			seg[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = ROPE, mat = "Fabric", transp = 1, life = L })
		end
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.45, 0.45), color = Color3.fromRGB(230, 230, 230), mat = "Metal", transp = 1, life = L })
		local flag = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1.4, 2.4), color = PENNANT, mat = "Fabric", transp = 1, life = L })
		local POLE = S.ground(P + d * 2.2)
		-- draw = quanto 8 e' disegnato, tight = stretta (0..1), pole = altezza dell'asta, lift = corda sull'asta
		local st = { draw = 0, tight = 0, pole = 0, lift = 0 }
		local function pt(i, tm)
			local a = (i - 1) / NR * math.pi * 2
			local p = C + side * (LOB * math.cos(a)) + d * (LOB * 0.9 * math.sin(a) * math.cos(a)) + UP * 0.25
			return p:Lerp(P + UP * (0.6 + 0.3 * math.sin(a * 3 + tm * 8)), st.tight * ((math.cos(a) > 0.2) and 1 or 0.55))
		end
		S.loop(function(dt, tm)
			if not seg[1].Parent then
				return false
			end
			if board.Parent and me.alive then
				board.CFrame = CFrame.new(me.pos + UP * 6) * CFrame.Angles(0, math.atan2(-d.X, -d.Z), 0)
			end
			for i = 1, NR do
				local on = (i / NR) <= st.draw
				seg[i].Transparency = on and 0 or 1
				if on then
					if st.lift > 0 then
						local top = POLE + UP * (1 + 7 * st.lift)
						local a = P + UP * (0.6 + 6 * st.lift)
						rod(seg[i], a:Lerp(top, (i - 1) / NR), a:Lerp(top, i / NR), 0.3)
					else
						rod(seg[i], pt(i, tm), pt((i % NR) + 1, tm), 0.3)
					end
				end
			end
			if st.pole > 0 then
				local h = 9 * st.pole
				pole.Transparency = 0
				pole.Size = Vector3.new(h, 0.45, 0.45)
				pole.CFrame = CFrame.new(POLE + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				flag.Transparency = 0
				local fy = 1.2 + 7 * st.lift
				flag.CFrame = CFrame.new(POLE + UP * math.min(h, fy) + side * 1.3) * CFrame.Angles(0, math.atan2(side.X, side.Z), math.sin(tm * 9) * 0.15) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return S.alive(rec)
		end, L)
		S.say(board, "NODO A OTTO!", cS, 0.8)
		S.anim(0.55, function(a)
			st.draw = a
		end)
		S.warn(P, 3, 1.05, c)
		-- gli altri scout corrono ad afferrare i capi della corda
		local n = 0
		for i = 1, #rec.units do
			local cu = rec.units[i]
			if cu ~= me and cu.alive and n < 2 then
				n = n + 1
				local spotC = S.ground(C + side * ((n == 1) and -(LOB + 1.5) or 0) - d * ((n == 2) and (LOB + 0.5) or 0))
				S.hold(cu, 2.6)
				local from = cu.pos
				S.anim(0.4, function(e)
					if cu.alive then
						cu.pos = from:Lerp(spotC, e)
						cu.facing = G.flatDir(spotC, P)
					end
				end)
			end
		end
		S.seq({
			{ 0.7, function()
				S.say(C + UP * 5, "UNO, DUE... TIRA!", cS, 0.6)
			end },
			{ 0.85, function()
				S.anim(0.25, function(a)
					st.tight = S.ease.out(a)
				end)
			end },
			{ 1.05, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRETTO STRETTO!", c = ROPE, size = 0.9 })
				local _, list = S.hit(me, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.1, 1, me)
				end
			end },
			{ 1.2, function()
				S.anim(0.35, function(a)
					st.pole = S.ease.back(a)
				end)
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.95, function()
				S.anim(0.4, function(a)
					st.lift = S.ease.out(a)
				end)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "OH ISSA!", c = PENNANT, size = 1.3 })
				S.show("ring", POLE + UP, { c = PENNANT, r = 5 })
				S.hit(me, P, 3.5, 8 * k, { knock = 6, up = 30, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				if me.alive then
					S.say(me.model, "BEL NODO, RAGAZZI!", cS, 0.8)
				end
			end },
			{ 2.8, function()
				for i = 1, NR do
					S.fade(seg[i], 0.3)
				end
				S.fade(pole, 0.3)
				S.fade(flag, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 2.6,
				fn = function(me, t)
					return knot(me, t, rec)
				end,
			}
		end,
	}
end
