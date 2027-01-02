-- TIP TAP (stella P, melee): i quattro colpi di tacco velocissimi restano. Al primo colpo e poi ogni quarto
-- parte la SFIDA DI TIP TAP: due occhi di bue si accendono, uno su di te e uno sul nemico. Tu batti il tuo
-- ritmo, "TIP-TAP-TIPPI-TAP!", e sotto i piedi del nemico spuntano due placchette d'argento: "TOCCA A TE!".
-- I suoi piedi rispondono da soli a tempo, "TIP!" "TAP!" "TIP!" (ogni volta prima si accende il cerchio) e
-- lo fanno saltellare; poi il tuo gran finale: un colpo di tacco che corre per terra fino a lui, "TAAAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local SPOT = Color3.fromRGB(255, 245, 200)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local ANSWER = { "TIP!", "TAP!", "TIP!" }

	local function duel(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.tapT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cS)
		local L = 3.2
		local plates = {}
		for i = 1, 2 do
			plates[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = cS, mat = "Metal", transp = 1, life = L })
		end
		local st = { on = false, hop = 0 }
		S.loop(function(dt, t)
			if not plates[1].Parent then
				return false
			end
			if st.on and e.alive then
				local p = S.ground(G.pos(e))
				for i = 1, 2 do
					local x = (i == 1) and -0.6 or 0.6
					plates[i].CFrame = CFrame.new(p + Vector3.new(x, 0.15 + st.hop, 0)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			return true
		end, L)
		S.show("spot", G.pos(u), { c = SPOT, r = 3, dur = 2.8 })
		S.show("spot", G.pos(e), { c = SPOT, r = 3, dur = 2.8 })
		S.say(u.model, "TIP-TAP-TIPPI-TAP!", cS, 0.8)
		for i = 1, 4 do
			G.after((i - 1) * 0.15, function()
				if u.alive then
					S.show("ring", S.ground(G.pos(u)), { c = cS, r = 3, n = 1 })
				end
			end, "tip tap chiamata")
		end
		S.show("glyphs", G.pos(u) + UP * 2, { tx = "♪", c = cS, n = 5, mode = "rise" })
		-- la risposta: i piedi del nemico ballano da soli
		G.after(0.6, function()
			if not (u.alive and e.alive) then
				return
			end
			st.on = true
			for i = 1, 2 do
				plates[i].Transparency = 0
			end
			S.say(e.model or G.pos(e), "TOCCA A TE!", cS, 0.6)
		end, "tip tap risposta")
		local P = S.ground(G.pos(e))
		for i = 1, 3 do
			local at = 1.1 + (i - 1) * 0.45
			G.after(at - 0.5, function()
				if u.alive and e.alive then
					P = S.ground(G.pos(e))
					S.warn(P, 3, 0.5, c)
				end
			end, "tip tap avviso")
			G.after(at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = ANSWER[i], c = cS, size = 0.9 })
				S.anim(0.25, function(a)
					st.hop = 1.2 * 4 * a * (1 - a)
				end)
				S.hit(u, P, 3, 2.5 * k, { knock = 0, up = 9, fx = item.fx, bag = bag })
			end, "tip tap passo")
		end
		-- gran finale: il colpo di tacco corre per terra
		local Q = P
		G.after(2.0, function()
			if not u.alive then
				return
			end
			Q = S.ground(e.alive and G.pos(e) or P)
			local a0 = S.ground(G.pos(u))
			local mid = (a0 + Q) / 2 + UP * 0.08
			S.part({ size = Vector3.new(1.6, 0.1, (Q - a0).Magnitude), color = c, neon = true, transp = 0.5, life = 0.7, cf = CFrame.lookAt(mid, Q + UP * 0.08) })
			S.warn(Q, 3.5, 0.6, c)
			S.say(u.model, "GRAN FINALE!", cB, 0.6)
		end, "tip tap finale avviso")
		G.after(2.6, function()
			if not u.alive then
				return
			end
			st.on = false
			S.show("label", Q + UP * 6, { tx = "TAAAP!", c = c, size = 1.4 })
			S.show("props", Q + UP, { mode = "cyl", c = cS, c2 = cB, n = 6, size = 0.4 })
			S.shake(Q, 0.6)
			S.hit(u, Q, 3.5, 7 * k, { knock = 18, up = 10, stun = 0.4, fx = item.fx, bag = bag })
			for i = 1, 2 do
				S.fly(plates[i], plates[i].Position, plates[i].Position + Vector3.new((i == 1) and -4 or 4, 5, 0), 0.5, 2, function()
					S.fade(plates[i], 0.2)
				end)
			end
		end, "tip tap finale")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tapT or 0) then
				return
			end
			duel(ps, item, w)
		end,
	}
end
