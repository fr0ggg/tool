-- CATENA DI GRAFFETTE (stella M, melee): la frustata lunga che stordisce resta. Al primo colpo e poi ogni
-- quattro, otto graffette si staccano dalla catena e strisciano per terra fino al nemico, "CLIP CLIP CLIP!",
-- poi gli si arrotolano attorno a molla salendo a spirale (il cerchio e' l'avviso). "STRETTO!": la molla
-- si chiude e lo stordisce, poi scatta via in tutte le direzioni: "SPROING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local N = 8

	local function coil(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.clipBusy = G.now() + 3.2
		local k = S.mul(item)
		local cS = item.colors[1] or SILVER
		local cI = item.colors[2] or Color3.fromRGB(120, 125, 135)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local U0 = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U0, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local links = {}
		for j = 1, N do
			links[j] = {
				S.part({ size = Vector3.new(0.9, 0.15, 1.9), color = cS, mat = "Metal", life = L }),
				S.part({ size = Vector3.new(0.45, 0.17, 1.3), color = cI, mat = "Metal", life = L }),
			}
		end
		local st = { mode = 0, crawl = 0, r = 2.6, h = 0, spin = 0, fly = 0 }
		S.loop(function(dt, t)
			if not links[1][1].Parent then
				return false
			end
			st.spin = st.spin + dt * (st.mode == 1 and 7 or 2)
			for j = 1, N do
				local cf
				if st.mode == 0 then
					local a = math.clamp(st.crawl * 1.4 - (j - 1) * 0.05, 0, 1)
					local p = U0:Lerp(P, a) + side * math.sin(a * 9 + j * 0.8) * 0.9 + UP * 0.3
					cf = S.face(p, d)
				else
					local ang = (j / N) * math.pi * 2 + st.spin
					local r = st.r + st.fly
					local p = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * (0.6 + (j - 1) * 0.5 * st.h + st.fly * 0.3)
					local tan = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					cf = S.face(p, tan) * CFrame.Angles(0, 0, math.pi / 2)
				end
				links[j][1].CFrame = cf
				links[j][2].CFrame = cf
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 5, { tx = "CLIP CLIP CLIP!", c = cS, size = 0.9 })
		S.anim(0.7, function(a)
			st.crawl = a
		end, function()
			st.mode = 1
			S.anim(0.6, function(a)
				st.h = a
			end)
		end)
		S.warn(P, 3, 1.0, c)
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.r = 2.6 - 1.2 * a
				end)
				S.say(P + UP * 7, "STRETTO!", cS, 0.6)
				S.hit(u, P, 3, 5 * k, { knock = 0, stun = 1, fx = item.fx, bag = w })
			end },
			{ 1.9, function()
				S.warn(P, 4.5, 0.65, c)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.anim(0.35, function(a)
					st.fly = 8 * S.ease.out(a)
				end)
				S.show("label", P + UP * 7, { tx = "SPROING!", c = c, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = cS, n = 8 })
				S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 8, fx = item.fx, bag = w })
			end },
			{ 2.75, function()
				for j = 1, N do
					S.fade(links[j][1], 0.3)
					S.fade(links[j][2], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.clipBusy or 0) then
				return
			end
			coil(ps, item, w)
		end,
	}
end
