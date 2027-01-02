-- CALEIDOSCOPIO (stella I, aura): i mille colori che confondono restano. In piu' accanto al nemico cade
-- UNA scheggia di vetro colorato... e "CLIC!" il caleidoscopio la moltiplica: sei schegge in cerchio, poi
-- "CLIC!" dodici, tutte specchiate e di colori che cambiano. Il disegno gira sempre piu' veloce e si
-- chiude verso il centro come un fiore che si stringe (e chi ci passa si taglia un po'). Al centro: "CLIC!",
-- esplosione di colori, e un anello di luce che si allarga lascia tutti confusi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local N = 12
	local B = math.rad(14)

	local function kaleido(ps, item)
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
		local gold = item.colors[2] or GOLD
		local P = S.ground(G.pos(e))
		local R0 = 7
		local shards = {}
		for j = 1, N do
			shards[j] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 2, 2.6), color = gold, neon = true, transp = 1, life = 3.6 })
		end
		local st = { phase = 1, rot = 0, r = R0, t = 0, seen = {} }
		S.say(u.model, "GUARDA DENTRO!", gold, 0.8)
		S.show("label", P + UP * 6, { tx = "CLIC!", c = gold, size = 0.8 })
		S.warn(P, R0 + 1, 1, gold)
		S.seq({
			{ 0.55, function()
				if u.alive then
					st.phase = 2
					S.show("label", P + UP * 6.5, { tx = "CLIC!", c = gold, size = 1 })
				end
			end },
			{ 1.0, function()
				if u.alive then
					st.phase = 3
					S.show("label", P + UP * 7, { tx = "CLIC!", c = gold, size = 1.2 })
				end
			end },
			{ 1.45, function()
				if u.alive then
					S.warn(P, 3.5, 0.8, gold)
				end
			end },
		})
		S.loop(function(dt, t)
			if not u.alive then
				return false
			end
			st.rot = st.rot + dt * (1 + t * 2)
			local prevR = st.r
			if t > 1.25 then
				st.r = R0 - (R0 - 0.6) * math.min(1, ((t - 1.25) / 1) ^ 2)
			end
			for j = 1, N do
				local s = math.floor((j - 1) / 2)
				local m = (j - 1) % 2
				local visible = (m == 0 and (st.phase >= 2 or s == 0)) or (m == 1 and st.phase >= 3)
				local ang = s * math.pi / 3 + ((m == 0) and B or -B) + ((m == 0) and st.rot or -st.rot)
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				local p = P + out * st.r + UP * (1.6 + 0.4 * math.sin(t * 6 + j))
				local sh = shards[j]
				if sh.Parent then
					sh.Transparency = visible and 0.1 or 1
					sh.Color = Color3.fromHSV((s / 6 + m * 0.08 + t * 0.6) % 1, 0.8, 1)
					sh.CFrame = CFrame.lookAt(p, p + out) * CFrame.Angles(0, 0, (m == 0) and 0 or math.pi)
				end
				-- mentre si chiudono le schegge tagliano chi ci passa in mezzo
				if visible and st.r < prevR and st.r > 1.5 then
					S.sweep(u, P + out * prevR + UP, P + out * st.r + UP, 1, 1.5 * k, { knock = 0, fx = item.fx, bag = bag }, st.seen)
				end
			end
			if t >= 2.25 then
				S.show("label", P + UP * 6, { tx = "CLIC!", c = gold, size = 1.5 })
				S.show("confetti", P + UP * 3, { c = gold, c2 = item.colors[1] or Color3.fromRGB(255, 80, 160), n = 20 })
				S.show("ring", P + UP * 0.3, { c = gold, r = 8, dur = 0.6 })
				S.fx("nova", { c = Color3.fromHSV((t * 0.6) % 1, 0.7, 1), pos = P + UP * 2, r = 4 })
				local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 8, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
					S.show("glyphs", list[i].u, { tx = "?!", c = gold, n = 4, mode = "orbit", dur = 1.2 })
				end
				for j = 1, N do
					local sh = shards[j]
					if sh.Parent then
						local out = G.flatDir(P, sh.Position)
						S.fly(sh, sh.Position, sh.Position + out * 9 + UP * 2, 0.5, 3, function()
							S.remove(sh)
						end, 2)
					end
				end
				return false
			end
			return true
		end, 3)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			kaleido(ps, item)
		end,
	}
end
