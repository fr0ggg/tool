-- LANTERNA DEL CIMITERO (stella L, aura): la luce verde che scaccia i mostri e rallenta resta. In piu' la
-- lanterna si stacca dalla tua mano e vola a mettersi sopra il nemico, ondeggiando come un lumino da
-- passeggio ("TI FACCIO LUCE!", il cerchio e' l'avviso). Il gancio del manico scende e lo acchiappa per il
-- colletto: "PRESO PER IL COLLETTO!", e la lanterna sale come una lanterna di carta portandoselo su. Poi la fiammella
-- fa "FFFU..." e si spegne: giu' tutti e due, "PUF!", in uno sbuffo di luce verde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(60, 60, 70)
	local GREEN = Color3.fromRGB(90, 255, 140)

	local function lantern(ps, item)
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
		local cI = item.colors[1] or IRON
		local cG = item.colors[2] or GREEN
		local c = G.fxColor(item.fx, cG)
		local L = 3.4
		local glass = S.part({ size = Vector3.new(1.8, 2.2, 1.8), color = cG, transp = 0.55, life = L })
		local cap = S.part({ shape = "Wedge", size = Vector3.new(2.2, 0.9, 2.2), color = cI, mat = "Metal", life = L })
		local base = S.part({ size = Vector3.new(2.2, 0.35, 2.2), color = cI, mat = "Metal", life = L })
		local flame = S.part({ shape = "Ball", size = Vector3.new(0.8, 1.1, 0.8), color = cG, neon = true, life = L })
		local hook = S.part({ size = Vector3.new(0.2, 1, 0.2), color = cI, mat = "Metal", life = L })
		local st = { pos = G.pos(u) + UP * 5, drop = 0, glow = 1 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 3) * 0.15, t * 0.8, math.cos(t * 2.6) * 0.12)
			glass.CFrame = cf
			cap.CFrame = cf * CFrame.new(0, 1.55, 0)
			base.CFrame = cf * CFrame.new(0, -1.25, 0)
			local s = st.glow * (0.8 + 0.25 * math.sin(t * 14))
			flame.Size = Vector3.new(0.8, 1.1, 0.8) * math.max(0.05, s)
			flame.CFrame = cf * CFrame.new(0, -0.2, 0)
			local len = 0.6 + st.drop
			hook.Size = Vector3.new(0.2, len, 0.2)
			hook.CFrame = CFrame.new(st.pos - UP * (1.4 + len / 2))
			return true
		end, L)
		local P = S.ground(G.pos(e))
		local from = st.pos
		S.say(glass, "TI FACCIO LUCE!", cG, 0.8)
		S.anim(0.6, function(a)
			st.pos = from:Lerp(P + UP * 9, S.ease.out(a)) + UP * (3 * math.sin(a * math.pi))
		end)
		S.warn(P, 4, 1.3, c)
		S.show("spot", P, { c = cG, r = 4, dur = 1.3 })
		S.seq({
			{ 0.95, function()
				S.anim(0.35, function(a)
					st.drop = 5 * a
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PRESO PER IL COLLETTO!", c = cG, size = 1.1 })
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, up = 16, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "lift", 1.1, 1, u)
				end
				local p0 = st.pos
				S.anim(0.7, function(a)
					st.pos = p0 + UP * (4 * S.ease.out(a))
					st.drop = 5 * (1 - a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.say(glass, "FFFU...", cG, 0.6)
				S.show("smoke", st.pos, { c = Color3.fromRGB(180, 200, 190), r = 2 })
				S.anim(0.3, function(a)
					st.glow = 1 - a
				end)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.35, function()
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0:Lerp(P + UP * 1.6, a * a)
				end)
			end },
			{ 2.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PUF!", c = cG, size = 1.3 })
				S.fx("nova", { c = cG, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 14, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				S.fade(glass, 0.3)
				S.fade(cap, 0.3)
				S.fade(base, 0.3)
				S.fade(hook, 0.3)
				S.fade(flame, 0.2)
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
				lantern(ps, item)
			end, "lanterna spettrale")
		end,
	}
end
