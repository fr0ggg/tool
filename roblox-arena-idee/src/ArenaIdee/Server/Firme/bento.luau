-- BENTO (stella S, buff): il pranzo al sacco che cura te e gli alleati vicini resta. In piu' sotto il nemico
-- si apre un VASSOIO DEL PRANZO gigante a nove scomparti, con riso, frittatina, broccoli e pomodorini:
-- "PRANZO IN ORDINE!". Ma gli scomparti si mettono a scorrere come le tessere di un gioco del quindici,
-- "CLAC! CLAC!": a ogni mossa la fila dove sta lui scivola e se lo porta dietro (il cerchio avvisa). All'ultima
-- mossa la fila parte di scatto e lo sbalza fuori dal vassoio: "SERVITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local BLACK = Color3.fromRGB(30, 25, 25)
	local FOOD = {
		{ Color3.fromRGB(250, 250, 245), "Ball" },
		{ Color3.fromRGB(250, 215, 80), "Block" },
		{ Color3.fromRGB(70, 160, 60), "Ball" },
		{ Color3.fromRGB(230, 60, 50), "Ball" },
	}
	local TS = 3

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local tiles = {}
		local n = 0
		for gx = -1, 1 do
			for gz = -1, 1 do
				n = n + 1
				local t = { gx = gx, gz = gz }
				t.p = S.part({ size = Vector3.new(TS - 0.25, 0.4, TS - 0.25), color = (n % 2 == 0) and cR or cB, life = L })
				if not (gx == 0 and gz == 0) then
					local fd = FOOD[(n % 4) + 1]
					t.f = S.part({ shape = fd[2], size = Vector3.new(1.2, 1, 1.2), color = fd[1], life = L })
				end
				tiles[#tiles + 1] = t
			end
		end
		local rim = S.part({ size = Vector3.new(TS * 3 + 1, 0.3, TS * 3 + 1), color = cB, life = L })
		local st = { grow = 0 }
		local function where(gx, gz)
			return P + side * (gx * TS) + d * (gz * TS)
		end
		S.loop(function(dt, t)
			if not rim.Parent then
				return false
			end
			local g = st.grow
			rim.CFrame = CFrame.fromMatrix(P + UP * 0.1, side, UP)
			rim.Size = Vector3.new((TS * 3 + 1) * g + 0.1, 0.3, (TS * 3 + 1) * g + 0.1)
			for i = 1, #tiles do
				local tl = tiles[i]
				local q = P:Lerp(where(tl.gx, tl.gz), g) + UP * 0.35
				tl.p.CFrame = CFrame.fromMatrix(q, side, UP)
				if tl.f then
					tl.f.CFrame = CFrame.new(q + UP * 0.7) * CFrame.Angles(0, t * 2 + i, 0)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(P + UP * 5, "PRANZO IN ORDINE!", cR, 0.7)
		-- una mossa: la fila (o colonna) dove sta Q scorre di una casella
		local function slide(Q, alongSide, sg, dmg, big)
			local rel = Q - P
			local gx = math.clamp(math.floor(rel:Dot(side) / TS + 0.5), -1, 1)
			local gz = math.clamp(math.floor(rel:Dot(d) / TS + 0.5), -1, 1)
			local moving = {}
			for i = 1, #tiles do
				local tl = tiles[i]
				if (alongSide and tl.gz == gz) or (not alongSide and tl.gx == gx) then
					moving[#moving + 1] = { tl, alongSide and tl.gx or tl.gz }
				end
			end
			S.anim(big and 0.12 or 0.2, function(a)
				for j = 1, #moving do
					local tl, g0 = moving[j][1], moving[j][2]
					local g = g0 + sg * a * (big and 2 or 1)
					if alongSide then
						tl.gx = g
					else
						tl.gz = g
					end
				end
			end, function()
				-- le tessere uscite dal vassoio rientrano dall'altra parte
				for j = 1, #moving do
					local tl = moving[j][1]
					local function wrap(v)
						v = math.floor(v + 0.5)
						while v > 1 do
							v = v - 3
						end
						while v < -1 do
							v = v + 3
						end
						return v
					end
					tl.gx = wrap(tl.gx)
					tl.gz = wrap(tl.gz)
				end
			end)
			if not u.alive then
				return
			end
			local push = (alongSide and side or d) * sg
			S.show("label", Q + UP * 5, { tx = big and "SERVITO!" or "CLAC!", c = cR, size = big and 1.4 or 1 })
			S.hit(u, Q - push * 1.2, 3, dmg * k, { knock = big and 30 or 12, up = big and 14 or 2, stun = big and 0.5 or 0.3, fx = item.fx, bag = bag })
		end
		local lock = {}
		local function aim(i, t)
			lock[i] = S.ground(e.alive and G.pos(e) or P)
			S.warn(lock[i], 3, t, c)
		end
		aim(1, 0.6)
		S.seq({
			{ 0.6, function()
				slide(lock[1], true, -1, 3)
			end },
			{ 0.75, function()
				aim(2, 0.55)
			end },
			{ 1.3, function()
				slide(lock[2], false, 1, 3)
			end },
			{ 1.45, function()
				aim(3, 0.6)
				S.say(P + UP * 6, "ULTIMA MOSSA...", cR, 0.5)
			end },
			{ 2.05, function()
				slide(lock[3], true, 1, 8, true)
				S.show("confetti", lock[3] + UP * 3, { c = cR, c2 = Color3.fromRGB(250, 215, 80), n = 12 })
			end },
			{ 2.55, function()
				for i = 1, #tiles do
					S.fade(tiles[i].p, 0.35)
					if tiles[i].f then
						S.fade(tiles[i].f, 0.35)
					end
				end
				S.fade(rim, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "bento")
		end,
	}
end
