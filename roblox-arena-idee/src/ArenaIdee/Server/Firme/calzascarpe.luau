-- CALZASCARPE (stella Q, melee): le palettate che fanno volare restano. Al primo colpo e poi ogni tre un
-- calzascarpe gigante scivola per terra e si infila sotto i piedi del nemico: "INFILATO!" (il cerchio e'
-- l'avviso). Poi scatta come un'altalena, "OPLA'!", e lo lancia in alto. Ricade di botto sul manico,
-- che vibra come un righello sul banco, "BOING-OING-OING!", e fa tremare tutto il cerchio attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local STEEL = Color3.fromRGB(180, 185, 195)

	local function horn(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 32)
		if not e then
			return
		end
		w.hornT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cG)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local spoon = S.part({ size = Vector3.new(2.6, 0.3, 3), color = cG, mat = "Metal", life = L })
		local lip = S.part({ size = Vector3.new(2.6, 0.9, 0.3), color = cG, mat = "Metal", life = L })
		local handle = S.part({ size = Vector3.new(0.8, 0.3, 4.5), color = cS, mat = "Metal", life = L })
		-- perno sotto il manico, dietro il nemico; ang > 0 alza la paletta
		local st = { slide = 0, ang = 0 }
		local pivot = P - d * 2.2 + UP * 0.3
		S.loop(function(dt, t)
			if not spoon.Parent then
				return false
			end
			local start = O - P
			local base = S.face(pivot + start * (1 - st.slide), d) * CFrame.Angles(st.ang, 0, 0)
			handle.CFrame = base * CFrame.new(0, 0, 0.6)
			spoon.CFrame = base * CFrame.new(0, 0, -2.6)
			lip.CFrame = base * CFrame.new(0, 0.4, -4)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.slide = S.ease.out(a)
		end)
		S.warn(P, 3.5, 0.8, c)
		S.say(P + UP * 5, "INFILATO!", cG, 0.6)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.ang = 1.1 * a
				end)
				S.show("label", P + UP * 6, { tx = "OPLA'!", c = cG, size = 1.2 })
				S.hit(u, P - d * 1.5, 4, 6 * k, { knock = 6, up = 26, fx = item.fx, bag = bag })
			end },
			{ 1.1, function()
				S.warn(P, 6, 0.8, c)
				S.anim(0.12, function(a)
					st.ang = 1.1 * (1 - a) - 0.15 * a
				end)
			end },
			{ 1.25, function()
				-- il righello che vibra
				S.anim(0.9, function(a)
					st.ang = -0.15 * math.cos(a * 30) * (1 - a)
				end)
				S.show("glyphs", pivot + UP * 3, { tx = "OING", c = cS, n = 4 })
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOING-OING-OING!", c = cS, size = 1.1 })
				S.show("ring", P + UP * 0.3, { c = cG, r = 6, n = 3 })
				S.shake(P, 0.4)
				S.hit(u, P, 6, 6 * k, { knock = 12, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.fade(spoon, 0.3)
				S.fade(lip, 0.3)
				S.fade(handle, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.hornT or 0) then
				return
			end
			horn(ps, item, w)
		end,
	}
end
