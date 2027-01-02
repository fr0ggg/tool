-- MODA (stella T, aura): l'entrata in scena alla moda che lascia tutti a bocca aperta resta. In piu' accanto
-- al nemico atterra una STELLA dorata con un paio di occhiali da sole enormi, che si mette in posa: "POSA!",
-- "ALTRA POSA!" (a ogni posa una pioggia di brillantini che lo lascia incantato; il cerchio e' l'avviso).
-- Alla terza la stella si abbassa piano piano gli occhiali sulla punta... "...E ORA, LO SGUARDO!": dagli
-- occhi parte un'onda di glitter fucsia che lo spinge via, e lei si rimette gli occhiali: "TROPPO GLAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local FUCHSIA = Color3.fromRGB(255, 60, 170)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local ROT = CFrame.Angles(0, math.pi / 2, 0)
	local H = 5

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cF = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 5)
		local look = G.flatDir(B, P)
		local L = 3.2
		local star = S.prop("symbol", "star", { cG, cF }, H)
		local lens = {
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = BLACK, mat = "Glass", life = L }),
			S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.3, 1.3), color = BLACK, mat = "Glass", life = L }),
		}
		local bridge = S.part({ size = Vector3.new(0.6, 0.15, 0.15), color = BLACK, life = L })
		-- drop = discesa, tilt/hop = la posa, gl = occhiali abbassati (0..1)
		local st = { drop = 1, tilt = 0, hop = 0, gl = 0 }
		S.loop(function(dt, t)
			if not star.Parent then
				return false
			end
			local cf = S.face(B + UP * (st.drop * 14 + st.hop), look) * CFrame.Angles(0, 0, st.tilt)
			S.place(star, cf)
			local g = cf * CFrame.new(0, H * 0.6 - st.gl * 0.9, -0.9 - st.gl * 0.4) * CFrame.Angles(st.gl * 0.5, 0, 0)
			lens[1].CFrame = g * CFrame.new(-0.75, 0, 0) * ROT
			lens[2].CFrame = g * CFrame.new(0.75, 0, 0) * ROT
			bridge.CFrame = g
			return true
		end, L)
		S.anim(0.35, function(a)
			st.drop = 1 - S.ease.out(a)
		end)
		S.say(B + UP * (H + 2), "UN MOMENTO, MI SISTEMO...", cF, 0.6)
		S.warn(P, 3.5, 0.75, c)
		local function pose(txt, tilt, dmg)
			S.anim(0.25, function(a)
				st.tilt = tilt * S.ease.back(a)
				st.hop = math.sin(a * math.pi) * 1.5
			end)
			if not u.alive then
				return
			end
			S.show("label", B + UP * (H + 2), { tx = txt, c = cG, size = 1 })
			S.show("sparkle", P + UP * 3, { c = cG, n = 12 })
			S.fx("pulse", { c = cG, pos = P + UP, r = 3 })
			local _, list = S.hit(u, P, 3.5, dmg * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "charm", 0.7, 1, u)
			end
		end
		S.seq({
			{ 0.75, function()
				pose("POSA!", 0.35, 2)
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 1.35, function()
				pose("ALTRA POSA!", -0.35, 2)
			end },
			{ 1.6, function()
				S.anim(0.3, function(a)
					st.tilt = -0.35 * (1 - a)
				end)
				S.anim(0.6, function(a)
					st.gl = S.ease.inOut(a)
				end)
				S.say(B + UP * (H + 2), "...E ORA, LO SGUARDO!", cF, 0.7)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SGUARDO!", c = cF, size = 1.4 })
				S.show("beamto", P + UP, { from = B + UP * H * 0.6, c = cF, size = 1.2 })
				S.show("ring", P + UP * 2, { c = cF, r = 6, n = 2 })
				S.show("confetti", P + UP * 2, { c = cF, c2 = cG, n = 24 })
				S.hit(u, P, 4.5, 8 * k, { knock = 24, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.55, function()
				S.anim(0.25, function(a)
					st.gl = 1 - a
				end)
				S.say(B + UP * (H + 2), "TROPPO GLAM!", cG, 0.6)
			end },
			{ 2.9, function()
				S.fade(star, 0.3)
				S.fade(lens[1], 0.3)
				S.fade(lens[2], 0.3)
				S.fade(bridge, 0.3)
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
			end, "moda")
		end,
	}
end
