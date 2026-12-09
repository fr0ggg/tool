-- SONETTO (stella K, shield): lo scudo che rimanda indietro i colpi resta. In piu' attorno a te si
-- scrivono, una dopo l'altra, QUATTORDICI righe di luce che ti girano intorno a spirale. Poi partono
-- verso il nemico nell'ordine giusto del sonetto (il cerchio e' l'avviso): "QUARTINA!" quattro righe,
-- "QUARTINA!" altre quattro, "TERZINA!" tre, e l'ultima "TERZINA!" lo manda in aria. "FINE!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 205, 80)
	local PAPER = Color3.fromRGB(255, 245, 225)
	local GROUPS = { { 1, 4, "QUARTINA!" }, { 5, 8, "QUARTINA!" }, { 9, 11, "TERZINA!" }, { 12, 14, "TERZINA!" } }
	local TIMES = { 1.05, 1.4, 1.75, 2.1 }

	local function compose(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local L = 3
		local bars = {}
		for i = 1, 14 do
			bars[i] = { p = S.part({ size = Vector3.new(2.4, 0.25, 0.15), color = (i % 2 == 0) and cG or PAPER, neon = true, transp = 1, life = L }), free = false }
		end
		local st = { written = 0 }
		S.loop(function(dt, t)
			if not (u.alive and u.root) then
				return false
			end
			local o = u.root.Position
			for i = 1, 14 do
				local b = bars[i]
				if not b.free and b.p.Parent then
					local a = t * 2.2 + i * math.pi * 2 / 7
					local q = o + Vector3.new(math.cos(a) * 3.4, -1.5 + i * 0.32, math.sin(a) * 3.4)
					b.p.CFrame = CFrame.lookAt(q, o + UP * (i * 0.32 - 1.5))
					b.p.Transparency = (i <= st.written) and 0.1 or 1
				end
			end
			return t < L
		end, L)
		S.say(u.model, "QUATTORDICI VERSI!", cG, 0.8)
		S.anim(0.6, function(a)
			st.written = math.floor(a * 14 + 0.5)
		end)
		G.after(0.4, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			S.warn(P, 3.5, 1.75, c)
			for g = 1, 4 do
				local grp = GROUPS[g]
				G.after(TIMES[g] - 0.4 - 0.25, function()
					-- le righe del gruppo partono e cadono a pettine sul nemico
					local n = grp[2] - grp[1] + 1
					for i = grp[1], grp[2] do
						local b = bars[i]
						if b.p.Parent then
							b.free = true
							local j = i - grp[1]
							local to = P + side * ((j - (n - 1) / 2) * 0.9) + UP * (0.6 + j * 0.25)
							S.fly(b.p, b.p.Position, to, 0.25, 4)
						end
					end
				end, "sonetto volo")
				G.after(TIMES[g] - 0.4, function()
					if not u.alive then
						return
					end
					local last = (g == 4)
					S.show("label", P + UP * (5 + g * 0.6), { tx = grp[3], c = cG, size = last and 1.2 or 0.8 })
					S.show("sparkle", P + UP * 1.5, { c = cG, n = 4 })
					S.hit(u, P, 3.5, (last and 6 or 3) * k, { knock = last and 12 or 3, up = last and 26 or 0, stun = last and 0.4 or nil, fx = item.fx, bag = bag })
					for i = grp[1], grp[2] do
						S.fade(bars[i].p, 0.35)
					end
				end, "sonetto colpo")
			end
			G.after(TIMES[4] - 0.1, function()
				S.say(P + UP * 2, "FINE!", cG, 0.9)
			end, "sonetto fine")
		end, "sonetto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			compose(ps, item)
		end,
	}
end
