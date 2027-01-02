-- TIFOSO (stella R, aura): il coro che assorda chi ti sta vicino resta. In piu' il tifoso piu' allegro della
-- squadra ROSA-MENTA fa spuntare accanto al nemico una MANONA DI GOMMAPIUMA col dito alzato che dondola,
-- "NUMERO UNO!" (il cerchio e' l'avviso), e poi si piega e gli fa "BOOP!" in testa. Per finire suona la
-- trombetta lungo la striscia accesa: "PE-PE-PEEE!", un'onda di note e coriandoli rosa e menta lo spinge
-- via. La manona saluta: "GRAZIE A TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 170)
	local MINT = Color3.fromRGB(120, 235, 190)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or Color3.fromRGB(250, 210, 40)
		local c = G.fxColor(item.fx, PINK)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local B = P + side * 3.6
		local hand = S.prop("glove", "finger", { PINK, MINT }, 5)
		S.remove(hand, L)
		local st = { th = 0, y = -5, wag = true }
		S.loop(function(dt, t)
			if not hand.Parent then
				return false
			end
			local th = st.th + (st.wag and math.sin(t * 12) * 0.25 or 0)
			S.place(hand, CFrame.fromMatrix(B + UP * st.y, d, UP * math.cos(th) - side * math.sin(th)))
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = -5 + 5 * S.ease.back(a)
		end)
		S.say(u.model, "FORZA ROSA-MENTA!", PINK, 0.8)
		S.say(B + UP * 7, "NUMERO UNO!", MINT, 0.7)
		S.warn(P, 3.2, 1.0, c)
		S.seq({
			{ 0.8, function()
				st.wag = false
				S.anim(0.2, function(a)
					st.th = math.rad(72) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BOOP!", c = PINK, size = 1.1 })
					S.show("sparkle", P + UP * 4, { c = MINT, n = 6 })
					S.hit(u, P, 3.2, 6 * k, { knock = 10, up = 8, stun = 0.3, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.2, function()
				st.wag = true
				S.anim(0.25, function(a)
					st.th = math.rad(72) * (1 - a)
				end)
				if not u.alive then
					return
				end
				A = S.ground(G.pos(u))
				P = S.ground(e.alive and G.pos(e) or P)
				local lane = S.part({ size = Vector3.new(2.5, 0.1, math.max(2, (P - A).Magnitude)), color = MINT, neon = true,
					transp = 0.4, cf = CFrame.lookAt((A + P) / 2 + UP * 0.1, P + UP * 0.1), life = 0.9 })
				S.warn(P, 3, 0.65, c)
				S.say(u.model, "UN, DUE, TRE...", cT, 0.6)
				G.after(0.65, function()
					S.fade(lane, 0.2)
					if not u.alive then
						return
					end
					local dd = G.flatDir(A, P)
					if dd.Magnitude < 0.1 then
						dd = d
					end
					S.say(u.model, "PE-PE-PEEE!", cT, 0.7)
					S.show("glyphs", P, { tx = "♪♫", c = cT, n = 8, mode = "burst" })
					S.show("confetti", P + UP * 2, { c = PINK, c2 = MINT, n = 30 })
					S.show("ring", A + UP * 2, { c = PINK, n = 3, r = 6 })
					S.cone(u, A, dd, (P - A).Magnitude + 4, 30, 7 * k, { knock = 26, up = 6, fx = item.fx, bag = bag })
				end, "tifoso trombetta")
			end },
			{ 2.4, function()
				S.say(hand, "GRAZIE A TUTTI!", MINT, 0.6)
				S.fade(hand, 0.5)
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
			end, "tifoso")
		end,
	}
end
