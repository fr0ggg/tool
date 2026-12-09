-- VETRINA (stella P, shield): ti chiudi nella vetrina e i nemici guardano ma non toccano, come sempre. In
-- piu' attorno al nemico sale da terra una seconda vetrina con la PEDANA GIREVOLE: "NUOVI ARRIVI!". Il faretto
-- lo illumina e la pedana gira sempre piu' veloce (il cerchio e' l'avviso): "UN GIRO!", "DUE GIRI!", "TRE
-- GIRI!", e lui si mette in posa come un manichino tutto confuso. Alla fine i vetri si aprono e la pedana lo
-- scaraventa fuori: "FINE ESPOSIZIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WARM = Color3.fromRGB(255, 230, 150)
	local TEXTS = { "UN GIRO!", "DUE GIRI!", "TRE GIRI!" }

	local function display(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GLASS
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local F = S.face(P, d)
		local L = 3.8
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 6.4, 6.4), color = cW, mat = "Marble", life = L })
		local stripes = {}
		for i = 1, 2 do
			stripes[i] = S.part({ size = Vector3.new(6, 0.1, 0.5), color = WARM, neon = true, life = L })
		end
		local panes = {}
		for i = 1, 4 do
			panes[i] = S.part({ size = Vector3.new(7.4, 6.5, 0.2), color = cG, mat = "Glass", transp = 0.6, life = L })
		end
		local sign = S.part({ size = Vector3.new(6, 1, 0.3), color = cW, life = L })
		local st = { sink = 7, spin = 0, w = 1.5, open = 0 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			st.spin = st.spin + st.w * (dt or 0.03)
			local base = F * CFrame.new(0, 0.25 - st.sink, 0)
			disc.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				stripes[i].CFrame = base * CFrame.Angles(0, st.spin + i * math.pi / 2, 0) * CFrame.new(0, 0.3, 0)
			end
			for i = 1, 4 do
				local a = i * math.pi / 2
				local pane = F * CFrame.Angles(0, a, 0) * CFrame.new(0, 3.3 - st.sink, -3.7)
				panes[i].CFrame = pane * CFrame.new(0, -3.25, 0) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 3.25, 0)
			end
			sign.CFrame = F * CFrame.new(0, 7.2 - st.sink, 3.75)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.sink = 7 * (1 - S.ease.back(a))
		end)
		S.say(P + UP * 9, "NUOVI ARRIVI!", cW, 0.9)
		S.warn(P, 3.2, 0.9, c)
		S.seq({
			{ 0.35, function()
				S.show("spot", P, { c = WARM, dur = 2.4 })
			end },
		})
		S.anim(2.4, function(a)
			st.w = 1.5 + 16 * a * a
		end)
		-- tre giri: ogni giro un colpetto e la testa che gira
		for i = 1, 3 do
			G.after(0.9 + (i - 1) * 0.55, function()
				if not (u.alive and disc.Parent) then
					return
				end
				S.show("label", P + UP * (5 + i * 0.5), { tx = TEXTS[i], c = WARM, size = 0.7 + 0.15 * i })
				local n, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				if n > 0 and i == 2 then
					for j = 1, #list do
						S.status(list[j].u, "confuse", 1.5)
					end
				end
			end, "vetrina giro")
		end
		S.seq({
			{ 2.4, function()
				S.warn(P, 4.2, 0.6, c)
				S.say(P + UP * 9, "ULTIMO GIRO!", cW, 0.5)
			end },
			{ 3.0, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.open = 1.5 * S.ease.out(a)
				end)
				S.show("label", P + UP * 7, { tx = "FINE ESPOSIZIONE!", c = cG, size = 1.2 })
				S.show("sparkle", P + UP * 2, { c = WARM, n = 12 })
				S.hit(u, P, 4.2, 9 * k, { knock = 30, up = 6, fx = item.fx, bag = bag })
			end },
			{ 3.35, function()
				S.anim(0.4, function(a)
					st.sink = 7 * a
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
			G.after(0.15, function()
				display(ps, item)
			end, "vetrina")
		end,
	}
end
