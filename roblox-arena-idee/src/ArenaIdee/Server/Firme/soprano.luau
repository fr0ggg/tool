-- SOPRANO (stella R, force): l'acuto che scaraventa via tutti resta. Al primo colpo (poi ogni 6 secondi)
-- accanto al nemico spunta una TORRE DI CARTONE dipinta, quella delle scenografie dell'opera. La cantante
-- fa i vocalizzi, "MI-MI-MI...", poi attacca l'acuto "AAAAAH..." e la torre comincia a tremare e ballare
-- sempre di piu': la merlatura salta via e gli cade in testa, "TOC!". All'ultima nota, "IIIIIH!", tutta la
-- torre gli crolla addosso lungo la striscia: "PLOF!". E lei, gentile: "OH! SCUSATE!", tra le rose del pubblico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(205, 175, 130)
	local PAINT = Color3.fromRGB(150, 150, 165)
	local WIN = Color3.fromRGB(60, 50, 80)
	local RED = Color3.fromRGB(170, 30, 50)
	local GOLD = Color3.fromRGB(240, 195, 80)

	local function aria(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = P + side * 6
		local L = 3.4
		-- la scenografia sta su rotelle: prima di ogni avviso si sposta accanto al nemico
		local function relock()
			if e.alive and (G.pos(e) - P).Magnitude < 30 then
				P = S.ground(G.pos(e))
			end
			local q0, q1 = Q, P + side * 6
			S.anim(0.25, function(a)
				Q = q0:Lerp(q1, a)
			end)
		end
		local body = S.part({ size = Vector3.new(3.2, 7, 0.5), color = PAINT, mat = "Cardboard", life = L })
		local win = S.part({ size = Vector3.new(1, 1.6, 0.55), color = WIN, life = L })
		local top = S.part({ size = Vector3.new(3.8, 1.4, 0.6), color = CARD, mat = "Cardboard", life = L })
		local prop = S.part({ size = Vector3.new(0.3, 5, 0.3), color = CARD, mat = "Wood", life = L })
		-- wob: quanto balla la torre; fall: caduta verso il nemico (0..1); tp: dove sta la merlatura (nil = sulla torre)
		local st = { wob = 0, fall = 0, grow = 0, tp = nil }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local ang = math.sin(t * (8 + 14 * st.wob)) * 0.12 * st.wob - st.fall * (math.pi / 2)
			local F = CFrame.lookAt(Q, Q - d) * CFrame.Angles(0, 0, ang) * CFrame.new(0, -7 * (1 - st.grow), 0)
			body.CFrame = F * CFrame.new(0, 3.5, 0)
			win.CFrame = F * CFrame.new(0, 4.6, 0)
			prop.CFrame = F * CFrame.new(0, 2.5, 0.5) * CFrame.Angles(0.35, 0, 0)
			if st.tp then
				top.CFrame = CFrame.new(st.tp)
			else
				top.CFrame = F * CFrame.new(0, 7.6, 0)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(u.model, "MI-MI-MI...", cG, 0.6)
		S.seq({
			{ 0.4, function()
				S.say(u.model, "AAAAAAH...", cG, 1)
				S.show("meter", G.pos(u) + UP * 6, { tx = "ACUTO", c = cR, dur = 1.6 })
				S.anim(1.6, function(a)
					st.wob = a
				end)
				relock()
				S.warn(P, 3, 0.6, c)
				S.show("glyphs", G.pos(u) + UP * 4, { tx = "~", c = cG, n = 5, mode = "spin" })
			end },
			{ 0.55, function()
				local from = (CFrame.lookAt(Q, Q - d) * CFrame.new(0, 7.6, 0)).Position
				st.tp = from
				S.anim(0.45, function(a)
					st.tp = from:Lerp(P + UP * 5.5, a) + UP * math.sin(a * math.pi) * 3
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC!", c = CARD, size = 1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = bag })
				S.fade(top, 0.3)
			end },
			{ 1.45, function()
				relock()
				S.say(u.model, "IIIIIH!", cR, 0.7)
				S.show("ring", G.pos(u) + UP * 3, { c = cG, r = 5, n = 3 })
				local mid = P + side * 2.5
				S.part({ size = Vector3.new(7, 0.12, 3.4), cf = CFrame.lookAt(mid + UP * 0.1, mid + UP * 0.1 + d), color = c, neon = true, transp = 0.5, life = 0.8 })
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.95, function()
				S.anim(0.3, function(a)
					st.fall = a * a
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOF!", c = CARD, size = 1.4 })
				S.fx("thud", { pos = P, r = 4 })
				S.show("smoke", P + UP, { c = CARD, n = 5, r = 3 })
				S.hit(u, P, 4, 8 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				S.say(u.model, "OH! SCUSATE!", cR, 0.8)
				S.show("confetti", G.pos(u) + UP * 4, { c = cR, c2 = Color3.fromRGB(255, 255, 255), n = 12 })
				S.show("label", G.pos(u) + UP * 7, { tx = "BRAVA!", c = cG, size = 1 })
				for _, p in ipairs({ body, win, prop }) do
					S.fade(p, 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.acutoT or 0) then
				return
			end
			w.acutoT = G.now() + 6
			G.after(0.1, function()
				aria(ps, item, w)
			end, "soprano")
		end,
	}
end
