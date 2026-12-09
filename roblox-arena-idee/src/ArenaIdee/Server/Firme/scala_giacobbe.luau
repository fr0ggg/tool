-- SCALA DI GIACOBBE (stella O, beam): la scintilla che sale tra due antenne e parte dritta resta. In piu'
-- ai lati del nemico si piantano due lunghe aste di rame a V, vicine in basso e larghe in alto (il cerchio e'
-- l'avviso). In mezzo ai suoi piedi si accende un arco elettrico, "ZZT!", che sale ronzando e si allarga,
-- "BZZ... BZZ...", e in cima si spezza con uno schiocco: "PAF!". Poi si riaccende in basso e risale piu'
-- veloce, e l'ultimo schiocco lo sbalza via: "CRACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(205, 120, 65)
	local DARK = Color3.fromRGB(45, 45, 55)
	local ARC = Color3.fromRGB(190, 160, 255)
	local RH = 9 -- altezza delle aste
	local NA = 3

	local function ladder(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.scalaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or COPPER
		local c = G.fxColor(item.fx, ARC)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local rods, feet, bot, top = {}, {}, {}, {}
		for j = 1, 2 do
			local s = (j == 1) and 1 or -1
			bot[j] = P + side * s * 1 + UP * 0.6
			top[j] = P + side * s * 3.6 + UP * RH
			rods[j] = S.part({ size = Vector3.new(0.3, 0.3, 1), color = cC, mat = "Metal", life = L })
			feet[j] = S.part({ size = Vector3.new(1, 1.2, 1), color = DARK, cf = CFrame.new(bot[j]), life = L })
		end
		local arcs = {}
		for i = 1, NA do
			arcs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, transp = 1, life = L })
		end
		local st = { g = 0, h = 0, on = false }
		S.loop(function(dt, t)
			if not rods[1].Parent then
				return false
			end
			for j = 1, 2 do
				local tp = bot[j]:Lerp(top[j], math.max(0.05, st.g))
				rods[j].Size = Vector3.new(0.3, 0.3, (tp - bot[j]).Magnitude)
				rods[j].CFrame = CFrame.lookAt((bot[j] + tp) / 2, tp)
			end
			local f = st.h / RH
			local a = bot[1]:Lerp(top[1], f)
			local b = bot[2]:Lerp(top[2], f)
			local bow = 0.3 + 1.2 * f
			local pts = { a }
			for i = 1, NA - 1 do
				local jit = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.5
				pts[i + 1] = a:Lerp(b, i / NA) + UP * bow + jit
			end
			pts[NA + 1] = b
			for i = 1, NA do
				local p, q = pts[i], pts[i + 1]
				arcs[i].Transparency = st.on and 0 or 1
				arcs[i].Size = Vector3.new(0.25, 0.25, math.max(0.2, (q - p).Magnitude))
				arcs[i].CFrame = CFrame.lookAt((p + q) / 2, q)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.g = S.ease.back(a)
		end)
		S.say(top[1] + UP, "BZZ?", c, 0.6)
		S.warn(P, 3, 1, c)
		-- una salita dell'arco: si accende in basso, sale, schiocca in cima
		local function climb(t0, dur, dmgTop, optsTop, word)
			G.after(t0, function()
				if not u.alive then
					return
				end
				st.h = 0.4
				st.on = true
				S.anim(dur, function(a)
					st.h = 0.4 + (RH - 0.6) * a * a
				end, function()
					if not u.alive then
						return
					end
					st.on = false
					local tp = (top[1] + top[2]) / 2
					S.show("label", tp + UP * 2, { tx = word, c = c, size = 1.2 })
					S.show("sparkle", tp, { c = c, n = 10 })
					S.hit(u, P, 3.2, dmgTop * k, optsTop)
				end)
			end, "giacobbe sale")
			G.after(t0 + dur - 0.6, function()
				if u.alive then
					S.warn(P, 3.2, 0.6, c)
				end
			end, "giacobbe avviso")
		end
		G.after(1, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "ZZT!", c = c, size = 0.8 })
			S.hit(u, P, 2.8, 4 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = bag })
			S.say(P + UP * 6, "BZZ... BZZ...", c, 0.7)
		end, "giacobbe zzt")
		climb(1, 0.8, 5, { knock = 0, slow = 1, fx = item.fx, bag = bag }, "PAF!")
		climb(1.95, 0.5, 7, { knock = 20, up = 8, fx = item.fx, bag = bag }, "CRACK!")
		G.after(2.75, function()
			for j = 1, 2 do
				S.fade(rods[j], 0.35)
				S.fade(feet[j], 0.35)
			end
			for i = 1, NA do
				S.fade(arcs[i], 0.2)
			end
		end, "giacobbe via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.scalaT or 0) then
				return
			end
			ladder(ps, item, w)
		end,
	}
end
