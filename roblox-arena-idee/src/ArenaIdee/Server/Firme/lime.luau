-- LIME (stella J, throw): i lanci acidi che rimbalzano restano. Al primo lancio e poi ogni quarto il lime
-- atterra accanto al nemico e si apre "TAC!": ne esce una LIMETTA per unghie gigante, verde e ruvida
-- ("LIMETTA!", proprio come il frutto). Sul nemico si accende il cerchio e la lima ci passa sopra avanti e
-- indietro, "ZIG!" "ZAG!" "ZIG!", grattandolo e rallentandolo; poi si gira e lo scaccia con un colpo
-- aspro ("CHE ASPRO!") che gli lascia la smorfia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 200, 50)
	local DARK = Color3.fromRGB(40, 110, 30)
	local GRIT = Color3.fromRGB(235, 225, 190)
	local SOUR = Color3.fromRGB(200, 255, 90)

	local function rasp(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cL = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, SOUR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = P - side * 6 * sz
		local B = P + side * 6 * sz
		-- il lime vola e si pianta accanto al nemico
		local lime = S.prop("food_round", "lime", { cL, item.colors[2] or DARK }, 1.2)
		S.remove(lime, 1)
		S.fly(lime, G.pos(u) + UP * 2, A + UP * 0.6, 0.35, 4, function()
			if not u.alive then
				return
			end
			S.show("label", A + UP * 3, { tx = "TAC!", c = cL, size = 0.8 })
			S.fx("pop", { pos = A + UP, r = 1.5, c = SOUR })
			S.remove(lime)
		end, 2)
		-- la limetta: barra ruvida in piedi, lunga di lato
		local bar = S.part({ size = Vector3.new(0.35, 1.4 * sz, 7 * sz), color = cL, mat = "Sand", life = 3 })
		local grit = S.part({ size = Vector3.new(0.45, 1.1 * sz, 6.2 * sz), color = GRIT, mat = "Sand", life = 3 })
		local st = { pos = A, h = -1.5, tilt = 0 }
		S.loop(function(dt, t)
			if not bar.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos + UP * (st.h + 2), st.pos + UP * (st.h + 2) + side) * CFrame.Angles(0, 0, st.tilt)
			bar.CFrame = cf
			grit.CFrame = cf
			return true
		end, 3)
		local function pass(from, to, txt, n)
			S.anim(0.34, function(a)
				st.pos = from:Lerp(to, S.ease.inOut(a))
			end)
			G.after(0.17, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (5 + n * 0.4), { tx = txt, c = cL, size = 0.8 })
				S.show("props", P + UP * 2, { c = GRIT, n = 4, mode = "cube" })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = w })
			end, "lime zig")
		end
		S.seq({
			{ 0.35, function()
				S.anim(0.3, function(a)
					st.h = -1.5 + 1.5 * S.ease.back(a)
				end)
				S.say(bar, "LIMETTA!", cL, 0.7)
				S.warn(P, 3.2, 0.95, c)
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 0.6 })
			end },
			{ 0.9, function()
				pass(A, B, "ZIG!", 1)
			end },
			{ 1.25, function()
				pass(B, A, "ZAG!", 2)
				S.warn(P, 3.6, 0.95, c)
			end },
			{ 1.6, function()
				pass(A, P, "ZIG!", 3)
			end },
			{ 2.05, function()
				-- la lima si gira di piatto e scaccia il nemico
				S.anim(0.15, function(a)
					st.tilt = a * math.pi / 2
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6.5, { tx = "CHE ASPRO!", c = SOUR, size = 1.2 })
					S.show("glyphs", P + UP * 3, { tx = "><", c = SOUR, n = 5, mode = "burst" })
					S.fx("pulse", { pos = P + UP, r = 4, c = c })
					S.hit(u, P, 3.6, 6 * k, { knock = 28, up = 8, fx = item.fx, bag = w })
				end)
			end },
			{ 2.5, function()
				S.fade(bar, 0.4)
				S.fade(grit, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.limettaT or -10) < 3 then
				return
			end
			w.limettaT = G.now()
			rasp(ps, item, w)
		end,
	}
end
