-- DIARIO (stella G, scudo): il muro di pagine davanti a te resta. In piu' il diario vola davanti al
-- nemico, ma e' cosi' pieno di roba e di pagine incollate che non si apre: trema e si gonfia, "NNNGH!"
-- (il cerchio e' l'avviso). Poi le pagine si scollano di colpo, "STRAP!", e il diario si spalanca
-- sparando addosso al nemico un quadrimestre intero di fogli, foto e adesivi a stella che gli restano
-- appiccicati (rallentato): "TUTTO IL QUADRIMESTRE!". Il diario, finalmente leggero, vola via sventolando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)

	local function burst(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(240, 60, 170)
		local c2 = item.colors[2] or Color3.fromRGB(255, 220, 60)
		local c3 = item.colors[3] or Color3.fromRGB(110, 200, 255)
		local cw = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local dd = G.flatDir(G.pos(u), P)
		if dd.Magnitude < 0.1 then
			dd = Vector3.new(0, 0, -1)
		end
		local start = G.pos(u) + UP * 4
		local H = P - dd * 5 + UP * 3
		local cover = S.part({ size = Vector3.new(3.4, 0.3, 4.4), color = c1, life = 3 })
		local pages = S.part({ size = Vector3.new(3.1, 0.9, 4.1), color = PAPER, life = 3 })
		local lid = S.lid(cover, { size = Vector3.new(3.4, 0.3, 4.4), pos = Vector3.new(0, 0.95, 0), hinge = Vector3.new(-1.7, 0, 0), axis = "z", color = c1 })
		-- at: dove vola; puff: quanto e' gonfio; shake: tremarella; tilt: inclinazione verso il nemico
		local st = { at = start, puff = 0, shake = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not cover.Parent then
				return false
			end
			local j = Vector3.new(math.sin(t * 50), math.cos(t * 43), 0) * 0.15 * st.shake
			local cf = S.face(st.at + j, dd) * CFrame.Angles(-st.tilt, 0, 0)
			cover.CFrame = cf
			pages.Size = Vector3.new(3.1 + 0.4 * st.puff, 0.9 + 1.2 * st.puff, 4.1 + 0.4 * st.puff)
			pages.CFrame = cf * CFrame.new(0, 0.5 + 0.6 * st.puff, 0)
			return t < 3
		end, 3.1)
		S.say(cover, "IL MIO DIARIO!", c1, 0.6)
		S.anim(0.45, function(a)
			st.at = start:Lerp(H, S.ease.out(a)) + UP * (4 * a * (1 - a))
			st.tilt = 1.0 * a
		end)
		S.seq({
			{ 0.5, function()
				S.say(cover, "NNNGH!", c2, 0.8)
				S.warn(P, 4.5, 1.0, cw)
				S.anim(0.9, function(a)
					st.puff = a
					st.shake = a
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.shake = 0
				st.puff = 0.2
				lid:open(0.15, 150)
				S.show("label", H + UP * 4, { tx = "STRAP!", c = c1, size = 1.3 })
				S.shake(P, 0.4)
				local cols = { PAPER, c2, c3, PAPER, c1, c2, PAPER, c3, c2, PAPER }
				for i = 1, #cols do
					local star = (i % 3 == 2)
					local sz = star and Vector3.new(0.9, 0.9, 0.12) or Vector3.new(1.4, 0.06, 1.8)
					local bit = S.part({ size = sz, color = cols[i], neon = star, life = 2.2 })
					local a = i * 0.63
					local to = P + Vector3.new(math.cos(a) * (1 + i % 3), 0.4 + (i % 4) * 0.7, math.sin(a) * (1 + i % 3))
					S.fly(bit, H + UP * 0.5, to, 0.25 + (i % 3) * 0.05, 1.5, function()
						S.fade(bit, 1.2)
					end, 3)
				end
				S.show("props", P + UP * 2, { mode = "wedge", c = PAPER, c2 = c2, n = 8 })
				S.hit(u, P, 4.5, 10 * k, { knock = 16, up = 4, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 1.95, function()
				S.show("label", P + UP * 6, { tx = "TUTTO IL QUADRIMESTRE!", c = c2, size = 1 })
				S.show("sparkle", P + UP * 2, { c = c3, n = 10 })
			end },
			{ 2.2, function()
				S.say(cover, "PIU' LEGGERO!", c1, 0.6)
				local from = st.at
				S.anim(0.6, function(a)
					st.at = from + UP * 6 * a - dd * 3 * a
					st.tilt = 1.0 + math.sin(a * 12) * 0.3
				end)
				lid:close(0.2)
			end },
			{ 2.55, function()
				S.fade(cover, 0.35)
				S.fade(pages, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			burst(ps, item)
		end,
	}
end
