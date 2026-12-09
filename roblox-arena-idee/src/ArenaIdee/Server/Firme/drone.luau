-- DRONE (stella C, creatura): ronza e spara come sempre. Ogni tanto dice "BERSAGLIO ACQUISITO..." e si
-- porta sopra il nemico: un raggio rosso lo scansiona e per terra compare un MIRINO quadrato che lo
-- insegue e si stringe ("bip... bip... bip"). Quando si chiude diventa rosso fisso (l'avviso), lo
-- sportello sotto la pancia si apre e cadono tre bombette in fila sul mirino: "TOC TOC BUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local GREEN = Color3.fromRGB(80, 255, 120)
	local DARK = Color3.fromRGB(45, 45, 50)

	-- mirino: 4 sbarrette + puntino, ritorna una funzione per piazzarlo
	local function reticle(life)
		local bars = {}
		for i = 1, 4 do
			bars[i] = S.part({ size = Vector3.new(0.3, 0.1, 1), color = GREEN, neon = true, transp = 0.2, life = life })
		end
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = GREEN, neon = true, life = life })
		bars[5] = dot
		local function put(pos, r, col)
			for i = 1, 4 do
				local a = (i - 1) * math.pi / 2
				local b = bars[i]
				if b.Parent then
					b.Size = Vector3.new(0.3, 0.1, r * 1.2)
					b.CFrame = CFrame.new(pos + UP * 0.15) * CFrame.Angles(0, a, 0) * CFrame.new(r, 0, 0)
					if col then
						b.Color = col
					end
				end
			end
			if dot.Parent then
				dot.CFrame = CFrame.new(pos + UP * 0.3)
				if col then
					dot.Color = col
				end
			end
		end
		return put, bars
	end

	local function strike(me, t, rec)
		if not (S.alive(rec) and t and t.alive and me.alive and me.model) then
			return false
		end
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		S.hold(me, 3.2)
		S.say(me.model, "BERSAGLIO ACQUISITO...", GREEN, 1)
		local start, h0 = me.pos, me.hover or 0
		local put, bars = reticle(3.2)
		local P = S.ground(G.pos(t))
		local nextBip = 0
		-- 1) si porta sopra il nemico e lo insegue col mirino che si stringe
		S.loop(function(dt, tt)
			if not (me.alive and S.alive(rec)) then
				for i = 1, #bars do
					S.remove(bars[i])
				end
				return false
			end
			if tt < 1.5 then
				if t.alive then
					P = S.ground(G.pos(t))
				end
				local a = S.ease.out(math.min(1, tt / 0.8))
				if start then
					me.pos = S.ground(start:Lerp(P, a))
				end
				me.hover = h0 + (9 - h0) * a
				put(P, 4 - 2.5 * (tt / 1.5))
				if tt >= nextBip then
					nextBip = tt + 0.4
					S.say(P + UP * 2, "bip", GREEN, 0.25)
					S.show("beamto", P, { from = G.pos(me), c = RED })
				end
				return true
			end
			-- 2) agganciato: il mirino resta fermo e rosso
			put(P, 1.5, c)
			return tt < 2.6
		end, 3)
		S.seq({
			{ 1.5, function()
				if me.alive and me.model then
					S.say(me.model, "MIRINO CHIUSO!", RED, 0.7)
					S.warn(P, 4, 0.9, c)
					S.show("count", P + UP * 3, { n = 3, tx = "!", c = RED })
				end
			end },
			-- 3) lo sportello si apre e cadono tre bombette in fila
			{ 1.8, function()
				if not (me.alive and me.model and S.alive(rec)) then
					return
				end
				local hatch = S.lid(me.model, { size = Vector3.new(1, 0.15, 1), pos = Vector3.new(0, 0, 0), color = DARK, axis = "x" })
				hatch:open(0.25, -100)
				G.after(1, function()
					hatch:close(0.2)
				end, "sportello drone")
				local d = G.flatDir(G.pos(me), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(1, 0, 0)
				end
				for i = 1, 3 do
					G.after((i - 1) * 0.18, function()
						if not (me.alive and S.alive(rec) and u and u.alive) then
							return
						end
						local L = P + d * (i - 2) * 1.6
						local from = G.pos(me) - UP * 0.5
						local bomb = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = DARK, life = 1.5 })
						S.fly(bomb, from, L + UP * 0.3, 0.4, 0, function()
							S.remove(bomb)
							if S.alive(rec) and u.alive then
								S.boom(u, L + UP * 1.5, 2.6, 5 * k, { fx = item.fx, knock = 25, c = c, bag = rec })
								S.say(L + UP * 2, (i == 3) and "BUM!" or "TOC", (i == 3) and RED or Color3.new(1, 1, 1), 0.5)
							end
						end)
					end, "bombette drone")
				end
			end },
			{ 3.2, function()
				for i = 1, #bars do
					S.remove(bars[i])
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 40,
				pause = 3.3,
				fn = function(me, t)
					return strike(me, t, rec)
				end,
			}
		end,
	}
end
