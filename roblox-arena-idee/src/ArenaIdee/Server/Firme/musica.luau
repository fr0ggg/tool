-- MUSICA (stella T, aura): ogni battito di musica colpisce chi ti sta vicino, come sempre. In piu' attorno
-- a te si disegna la MUSICA in persona: un'onda luminosa chiusa in cerchio che ondeggia a tempo. Sopra di
-- te compaiono le scritte dello spartito, "p"... "f"... e a ogni battuta l'onda si alza di piu' e i picchi
-- colpiscono chi c'e' dentro (il cerchio e' l'avviso). Poi "PAUSA...": l'onda si appiattisce in silenzio,
-- tutti trattengono il fiato... e "FFF!": un'onda altissima fa saltare via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 80, 255)
	local N = 22

	local function song(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cA)
		local R = 13 * math.clamp(item.size or 1, 1, 1.3)
		local C = S.ground(G.pos(u))
		local L = 4
		local bars = {}
		for i = 1, N do
			bars[i] = S.part({ size = Vector3.new(0.5, 1, 1.2), color = (i % 2 == 0) and cA or c, neon = true, life = L })
		end
		-- amp: altezza dell'onda; spd: velocita'; dim: trasparenza (pausa)
		local st = { amp = 0.2, spd = 6, dim = 0 }
		S.loop(function(dt, t)
			if not bars[1].Parent then
				return false
			end
			for i = 1, N do
				local a = (i / N) * math.pi * 2
				local h = 0.3 + st.amp * (0.55 + 0.45 * math.sin(a * 4 + t * st.spd))
				local p = C + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * (h / 2)
				bars[i].Size = Vector3.new(0.5, h, 1.2)
				bars[i].CFrame = CFrame.lookAt(p, C + UP * (h / 2))
				bars[i].Transparency = st.dim
			end
			return u.alive
		end, L)
		local function amp(to, time)
			local a0 = st.amp
			S.anim(time, function(a)
				st.amp = a0 + (to - a0) * S.ease.out(a)
			end)
		end
		local function beat(tx, size, dmg, opts)
			if not u.alive then
				return
			end
			S.show("label", C + UP * 9, { tx = tx, c = c, size = size })
			S.show("ring", C + UP * 0.5, { c = c, r = R + 2, dur = 0.5 })
			amp(1.5 + dmg * 0.6, 0.15)
			opts.fx = item.fx
			opts.bag = bag
			S.hit(u, C, R + 2, dmg * k, opts)
			G.after(0.25, function()
				amp(1.2, 0.3)
			end, "musica")
		end
		amp(1.2, 0.4)
		S.say(u.model, "UN, DUE, TRE...", cA, 0.7)
		S.seq({
			{ 0.3, function()
				S.show("label", C + UP * 9, { tx = "p", c = cA, size = 0.8 })
				S.warn(C, R + 2, 0.6, c)
			end },
			{ 0.9, function()
				beat("TUM!", 0.9, 3, { knock = 6 })
			end },
			{ 1.1, function()
				S.show("label", C + UP * 9, { tx = "f", c = cA, size = 1.1 })
				S.warn(C, R + 2, 0.6, c)
			end },
			{ 1.7, function()
				beat("TUM TUM!", 1.1, 4, { knock = 10, slow = 1 })
			end },
			{ 2.0, function()
				S.say(u.model, "PAUSA...", cA, 0.8)
				amp(0.05, 0.4)
				st.spd = 1
				S.anim(0.4, function(a)
					st.dim = 0.6 * a
				end)
				S.warn(C, R + 3, 0.9, c)
			end },
			{ 2.9, function()
				st.dim = 0
				st.spd = 14
				S.shake(C, 0.6)
				beat("FFF!", 1.6, 8, { knock = 30, up = 16, stun = 0.4 })
				S.show("glyphs", C + UP * 4, { tx = "!", c = cA, n = 6, dur = 0.9 })
			end },
			{ 3.5, function()
				for i = 1, N do
					S.fade(bars[i], 0.4)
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
			G.after(0.1, function()
				song(ps, item)
			end, "musica")
		end,
	}
end
