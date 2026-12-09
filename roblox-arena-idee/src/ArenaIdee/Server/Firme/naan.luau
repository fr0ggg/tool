-- NAAN (stella S, shield): il pane morbido davanti a te fa da scudo come sempre. In piu' lo prendi per un
-- lembo e lo TIRI: la pasta si allunga, "TIIIRA...", e diventa un lenzuolo sottile che vola fin sopra il
-- nemico e gli si posa addosso (il cerchio e' l'avviso): "FLOP!". Poi l'impasto torna indietro come un
-- elastico, "SBOING!", trascinandolo verso di te, e si richiude tondo e soffice: "POF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(235, 200, 140)
	local TOAST = Color3.fromRGB(165, 105, 55)

	local function pull(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or BREAD
		local c2 = item.colors[2] or TOAST
		local c = G.fxColor(item.fx, c2)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local A = O + d * 2 + UP * 3
		local seg1 = S.part({ size = Vector3.new(3.6, 0.3, 1), color = c1, mat = "Fabric", life = L })
		local seg2 = S.part({ size = Vector3.new(3.6, 0.3, 1), color = c1, mat = "Fabric", life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.4, 4.4), color = c1, mat = "Fabric", life = L })
		local spots = {}
		for i = 1, 3 do
			spots[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.3, 0.7), color = c2, life = L })
		end
		-- ext = quanto e' tirato (0..1), drape = quanto la punta si posa giu' (0..1)
		local st = { ext = 0, drape = 0, tipPos = A }
		local function span(part, a, b)
			local v = b - a
			local len = math.max(0.3, v.Magnitude)
			part.Size = Vector3.new(3.6 - 1.6 * st.ext, 0.3, len)
			if v.Magnitude < 0.05 then
				part.CFrame = CFrame.new(a)
			else
				part.CFrame = CFrame.lookAt((a + b) / 2, b, UP)
			end
		end
		S.loop(function(dt, tt)
			if not tip.Parent then
				return false
			end
			local over = P + UP * (6 - 4.8 * st.drape)
			local T = A:Lerp(over, st.ext)
			st.tipPos = T
			local M = A:Lerp(T, 0.5) + UP * (1.5 * st.ext * (1 - st.drape)) + side * math.sin(tt * 6) * 0.2 * st.ext
			span(seg1, A, M)
			span(seg2, M, T)
			local D = 4.4 + 2 * st.drape
			tip.Size = Vector3.new(0.4, D, D)
			tip.CFrame = CFrame.new(T) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local an = i * 2.1
				spots[i].CFrame = CFrame.new(T + UP * 0.25 + Vector3.new(math.cos(an), 0, math.sin(an)) * D * 0.25)
			end
			return u.alive
		end, L)
		S.say(u.model, "TIIIRA...", c1, 0.8)
		S.anim(0.6, function(a)
			st.ext = S.ease.out(a)
		end)
		S.warn(P, 3.5, 1.0, c)
		S.seq({
			{ 0.8, function()
				S.anim(0.2, function(a)
					st.drape = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "FLOP!", c = c2, size = 1.1 })
					S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.5, slow = 1, fx = item.fx, bag = bag })
					S.warn(P, 3, 0.6, c)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBOING!", c = c1, size = 1.3 })
				-- il centro del colpo sta OLTRE il nemico: la spinta lo porta verso di te
				S.hit(u, P + d * 4, 4.8, 8 * k, { knock = 32, up = 6, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.ext = 1 - S.ease.out(a)
					st.drape = 1 - a
				end, function()
					S.show("label", A + UP * 2, { tx = "POF!", c = c1, size = 0.9 })
					S.fx("poof", { c = Color3.fromRGB(250, 245, 230), pos = A, r = 2 })
					S.fade(seg1, 0.3)
					S.fade(seg2, 0.3)
					S.fade(tip, 0.3)
					for i = 1, 3 do
						S.fade(spots[i], 0.3)
					end
				end)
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
				pull(ps, item)
			end, "naan")
		end,
	}
end
