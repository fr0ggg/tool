-- PARCHIMETRO (stella J, sparo): la mitraglia di monetine resta. Al primo colpo e poi ogni quarto sopra il
-- nemico si accende il display del parchimetro e parte il conto alla rovescia ("3... 2... 1...", cerchio
-- giallo d'avviso). "TEMPO SCADUTO!": da terra scatta una GANASCIA gialla gigante che gli blocca i piedi.
-- Lui resta li' inchiodato finche' il parchimetro non sputa il resto: "DRIN!" e un getto di monete lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 30)
	local GREY = Color3.fromRGB(110, 115, 125)
	local LCD = Color3.fromRGB(120, 255, 140)

	local function clamp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local yel = item.colors[2] or YELLOW
		local grey = item.colors[1] or GREY
		local c = G.fxColor(item.fx, yel)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local screen = S.part({ size = Vector3.new(3.2, 1.4, 0.3), color = Color3.fromRGB(25, 30, 30), life = L,
			cf = S.face(P + UP * 7.5, -d) })
		local glow = S.part({ size = Vector3.new(2.7, 0.9, 0.1), color = LCD, neon = true, life = L,
			cf = screen.CFrame * CFrame.new(0, 0, -0.18) })
		S.warn(P, 3.2, 1.3, c)
		S.show("count", P + UP * 6, { n = 3, tx = "SCADUTO!", c = LCD })
		-- le due mezze ganasce: escono da terra ai lati e si chiudono
		local jawA = S.part({ size = Vector3.new(1.2, 2.2, 4), color = yel, mat = "Metal", life = L })
		local jawB = S.part({ size = Vector3.new(1.2, 2.2, 4), color = yel, mat = "Metal", life = L })
		local bolt = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 0.7, 0.7), color = grey, mat = "Metal", life = L })
		local lock = S.part({ size = Vector3.new(1.2, 1.2, 0.8), color = Color3.fromRGB(200, 40, 40), mat = "Metal", life = L })
		local st = { gap = 4.5, y = -3, spin = 0 }
		local caught = {}
		S.loop(function(dt, t)
			if not jawA.Parent then
				return false
			end
			local base = S.face(P + UP * st.y, d) * CFrame.Angles(0, st.spin, 0)
			jawA.CFrame = base * CFrame.new(-st.gap, 1.1, 0) * CFrame.Angles(0, 0, -0.25)
			jawB.CFrame = base * CFrame.new(st.gap, 1.1, 0) * CFrame.Angles(0, 0, 0.25)
			bolt.CFrame = base * CFrame.new(0, 0.4, 0)
			lock.CFrame = base * CFrame.new(st.gap + 0.9, 1.4, 0)
			if glow.Parent then
				glow.Color = (math.floor(t * 6) % 2 == 0) and LCD or Color3.fromRGB(255, 80, 60)
			end
			return t < L - 0.1
		end, L)
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.anim(0.25, function(a)
						st.y = -3 + 3 * S.ease.out(a)
					end)
				end
			end },
			{ 1.3, function()
				if not (u.alive and jawA.Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.gap = 4.5 - 3.2 * a
				end)
				S.show("label", P + UP * 5, { tx = "CLANK!", c = yel, size = 1.1 })
				S.say(screen, "TEMPO SCADUTO!", c, 1)
				S.shake(P, 0.5)
				local _, list = S.hit(u, P, 3.2, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.1)
					caught[list[i].u] = true
				end
			end },
			{ 1.75, function()
				if u.alive and screen.Parent then
					S.warn(P, 3.6, 0.6, LCD)
					S.say(P + UP * 9.5, "IL RESTO...", LCD, 0.6)
				end
			end },
			{ 2.35, function()
				if not (u.alive and jawA.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "DRIN!", c = c, size = 1.3 })
				S.fx("coins", { pos = P + UP * 2 })
				S.show("props", P + UP * 1.5, { c = Color3.fromRGB(255, 200, 60), n = 10, mode = "cyl" })
				-- chi e' nella ganascia prende il resto in faccia; gli altri solo se sono nel cerchio
				local opts = { knock = 35, up = 14, fx = item.fx, bag = w }
				for t in pairs(caught) do
					if t.alive then
						S.hitOne(u, t, 6 * k, opts)
					end
				end
				S.hit(u, P, 3.6, 6 * k, { knock = 35, up = 14, fx = item.fx, bag = w, skip = caught })
				S.anim(0.25, function(a)
					st.gap = 1.3 + 4 * S.ease.back(a)
					st.spin = a * 1.2
				end, function()
					local list = { jawA, jawB, bolt, lock, screen, glow }
					for i = 1, #list do
						S.fade(list[i], 0.4)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.ganasciaBusy or 0) then
				return
			end
			w.ganasciaBusy = G.now() + 3
			clamp(ps, item, w)
		end,
	}
end
