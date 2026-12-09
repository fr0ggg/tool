-- CIRRO (stella K, move): ti attacchi alla nuvoletta sottile e plani lontano come sempre. In piu' sopra il
-- nemico, altissimi, si stendono i cirri a ciuffo e da loro pendono tre lunghe CODE DI CAVALLO bianche
-- che ondeggiano piano ("CODE DI CAVALLO!"). La prima si carica e "SWISH!", lo frusta di lato; la seconda
-- torna dall'altra parte; la terza si riempie di cristalli di ghiaccio azzurri, si irrigidisce come un
-- ghiacciolo e cala dritta: "CRISTALLI!", e lui resta gelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 252, 255)
	local ICE = Color3.fromRGB(150, 220, 255)
	local NSEG = 5
	local SEG = 2.3
	local HIGH = 13

	local function tails(ps, item)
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
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or ICE
		local cI = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- i cirri: tre strisce sottili in alto
		local wisps = {}
		for i = 1, 3 do
			wisps[i] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c1, transp = 0.45, life = 3.6, cf = CFrame.lookAt(P + UP * (HIGH + 0.4 * i) + d * ((i - 2) * 1.6), P + UP * (HIGH + 0.4 * i) + d * ((i - 2) * 1.6) + side) })
		end
		-- tre code fatte di segmenti: ang = oscillazione di lato, g = lunghezza (0..1)
		local T = {}
		for i = 1, 3 do
			local segs = {}
			for j = 1, NSEG do
				segs[j] = S.part({ size = Vector3.new(0.5 - j * 0.05, 0.5 - j * 0.05, SEG), color = c1, transp = 0.25, life = 3.6 })
			end
			T[i] = { segs = segs, ang = 0, stiff = 0, drop = 0, anchor = P + UP * HIGH + d * ((i - 2) * 1.6), tip = P }
		end
		local st = { g = 0 }
		S.loop(function(dt, t)
			if not T[1].segs[1].Parent then
				return false
			end
			for i = 1, 3 do
				local w = wisps[i]
				if w.Parent then
					local len = 1 + 13 * st.g
					w.Size = Vector3.new(0.3, 0.3, len)
				end
				local tl = T[i]
				local pos = tl.anchor - UP * tl.drop
				for j = 1, NSEG do
					local f = 0.4 + 0.6 * j / NSEG
					local curl = (1 - tl.stiff) * math.sin(t * 2.2 + i * 1.7 + j * 0.6) * 0.12
					local ang = tl.ang * (tl.stiff + (1 - tl.stiff) * f) + curl
					local v = -UP * math.cos(ang) + side * math.sin(ang)
					local L = SEG * st.g
					local mid = pos + v * (L / 2)
					local sg = tl.segs[j]
					if sg.Parent then
						sg.Size = Vector3.new(sg.Size.X, sg.Size.Y, math.max(0.1, L))
						sg.CFrame = CFrame.lookAt(mid, mid + v)
					end
					pos = pos + v * L
				end
				tl.tip = pos
			end
			return true
		end, 3.6)
		S.anim(0.5, function(a)
			st.g = S.ease.out(a)
		end)
		S.say(P + UP * (HIGH + 2), "CODE DI CAVALLO!", c1, 0.9)
		S.show("sparkle", P + UP * HIGH, { c = c1, n = 6 })
		-- una frustata: la coda si carica da un lato e passa dall'altro, colpendo con la punta
		local function lash(i, from, to, dmg, tx)
			local tl = T[i]
			S.anim(0.4, function(a)
				tl.ang = from * S.ease.out(a)
			end, function()
				local seen, prev = {}, tl.tip
				S.say(tl.tip, tx, c1, 0.5)
				S.anim(0.3, function(a)
					tl.ang = from + (to - from) * a
					if u.alive then
						S.sweep(u, prev, tl.tip, 2.4, dmg, { knock = 24, fx = item.fx, bag = bag }, seen)
					end
					prev = tl.tip
				end, function()
					S.anim(0.4, function(a)
						tl.ang = to * (1 - a)
					end)
				end)
			end)
		end
		S.warn(P, 4.5, 1.25, c1)
		S.seq({
			{ 0.85, function()
				lash(1, -1.25, 1.25, 5 * k, "SWISH!")
			end },
			{ 1.3, function()
				if u.alive then
					S.warn(P, 4.5, 0.7, c1)
				end
			end },
			{ 1.6, function()
				lash(3, 1.25, -1.25, 5 * k, "SWOSH!")
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				local tl = T[2]
				for j = 1, NSEG do
					tl.segs[j].Color = cI
					tl.segs[j].Material = Enum.Material.Ice
					tl.segs[j].Transparency = 0.05
				end
				S.say(tl.anchor, "BRRR...", cI, 0.6)
				S.anim(0.3, function(a)
					tl.stiff = a
				end)
				S.warn(P, 3.5, 0.65, cI)
			end },
			{ 2.55, function()
				local tl = T[2]
				S.anim(0.18, function(a)
					tl.drop = 2.2 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CRISTALLI!", c = cI, size = 1.2 })
					S.show("sparkle", P + UP * 2, { c = cI, n = 10 })
					S.fx("spikes", { c = cI, pos = P, r = 3 })
					S.hit(u, P, 3.5, 6 * k, { knock = 6, freeze = 1, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.1, function()
				for i = 1, 3 do
					S.fade(wisps[i], 0.4)
					for j = 1, NSEG do
						S.fade(T[i].segs[j], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				tails(ps, item)
			end, "cirro")
		end,
	}
end
