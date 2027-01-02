-- TAJINE (stella T, shield): il coperchio a cono che ti cala addosso e ti protegge resta. In piu' accanto al
-- nemico spunta una seconda tajine di terracotta che cuoce piano piano e... RESPIRA. Il coperchio si alza e
-- si riabbassa da solo: "PFFF!", "PFFFF!", e a ogni respiro esce un anello di vapore profumato e tiepido che
-- lo spinge (il cerchio e' l'avviso). Poi un respiro lunghissimo all'indentro, "...MMMH!", che lo tira verso
-- la pentola, e il coperchio ricade sul suo piatto con un gran "TOC! E' PRONTO!" che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(185, 95, 55)
	local OCHRE = Color3.fromRGB(215, 165, 80)
	local STEAM = Color3.fromRGB(250, 245, 235)
	local RINGS = { 5.6, 4.2, 2.8, 1.4 }

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CLAY
		local cO = item.colors[2] or OCHRE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local T = P + sd * 4.5
		local L = 3.6
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 7, 7), color = cC, mat = "Slate", life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7.2, 7.2), color = cO, life = L })
		local cone = {}
		for i = 1, #RINGS do
			cone[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.1, RINGS[i], RINGS[i]), color = (i % 2 == 0) and cO or cC, mat = "Slate", life = L })
		end
		local knob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cO, life = L })
		-- y: uscita da terra; lift: coperchio alzato; tw: tremolio
		local st = { y = -4, lift = 0, tw = 0 }
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			local base = T + UP * st.y
			plate.CFrame = CFrame.new(base + UP * 0.45) * CFrame.Angles(0, 0, math.pi / 2)
			band.CFrame = CFrame.new(base + UP * 0.75) * CFrame.Angles(0, 0, math.pi / 2)
			local wob = math.sin(t * 30) * 0.08 * st.tw
			local top = CFrame.new(base + UP * (0.9 + st.lift)) * CFrame.Angles(wob, 0, wob)
			for i = 1, #RINGS do
				cone[i].CFrame = top * CFrame.new(0, 0.55 + (i - 1) * 1.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			knob.CFrame = top * CFrame.new(0, 0.6 + #RINGS * 1.05, 0)
			return u.alive
		end, L)
		local function lid(to, time, fin)
			local from = st.lift
			S.anim(time, function(a)
				st.lift = from + (to - from) * math.sin(a * math.pi / 2)
			end, fin)
		end
		local function breath(tx, r, dmg, opts)
			if not u.alive then
				return
			end
			lid(1.6, 0.15, function()
				lid(0, 0.25)
			end)
			S.show("ring", T + UP * 1.5, { c = STEAM, r = r, dur = 0.5 })
			S.show("smoke", T + UP * 2, { c = STEAM, n = 4 })
			S.show("label", T + UP * 8, { tx = tx, c = STEAM, size = 1 })
			opts.fx = item.fx
			opts.bag = bag
			S.hit(u, T, r, dmg * k, opts)
		end
		S.anim(0.35, function(a)
			st.y = -4 * (1 - S.ease.back(a))
		end)
		S.say(T + UP * 7, "PIANO PIANO... CUOCE.", cO, 0.8)
		S.warn(T, 6.5, 0.9, c)
		S.seq({
			{ 0.9, function()
				breath("PFFF!", 6.5, 3, { knock = 12, slow = 1 })
				S.warn(T, 6.5, 0.6, c)
			end },
			{ 1.5, function()
				breath("PFFFF!", 6.5, 3, { knock = 16, slow = 1 })
			end },
			{ 1.6, function()
				st.tw = 1
				lid(2.4, 0.5)
				S.say(T + UP * 7, "...MMMH!", cO, 0.7)
				S.warn(T, 7, 1.1, c)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				-- respiro all'indentro: la spinta parte da oltre il nemico e lo porta verso la pentola
				local far = T + (P - T).Unit * 9
				S.show("smoke", P + UP * 2, { c = STEAM, n = 4 })
				S.hit(u, far, 6, 2 * k, { knock = 18, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				st.tw = 0
				lid(0, 0.12)
				S.shake(T, 0.6)
				S.show("ring", T + UP * 1, { c = cO, r = 8, dur = 0.5 })
				S.show("label", T + UP * 8, { tx = "TOC! E' PRONTO!", c = cO, size = 1.3 })
				S.hit(u, T, 7, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
			end },
			{ 3.1, function()
				for _, p in ipairs({ plate, band, cone[1], cone[2], cone[3], cone[4], knob }) do
					S.fade(p, 0.4)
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
				go(ps, item)
			end, "tajine")
		end,
	}
end
