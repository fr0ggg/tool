-- ORECCHINI (stella L, throw): i cerchi che rotolano restano. In piu' un ORECCHINO A CERCHIO gigante
-- d'oro atterra in piedi attorno al nemico e comincia a girare sul bordo come una moneta: "VRRR...".
-- Si inclina sempre di piu' e gira sempre piu' veloce (il cerchio dorato a terra e' l'avviso), finche'
-- crolla piatto con un "CLANG!" che lo stordisce, e poi trilla ancora due volte: "DRIIIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local NS = 12
	local R = 4.2

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local T = 3.2
				local segs = {}
				local len = 2 * math.pi * R / NS + 0.35
				for i = 1, NS do
					segs[i] = S.part({ size = Vector3.new(0.7, 0.7, len), color = cG, mat = "Metal", life = T })
				end
				local gem = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = item.colors[2] or Color3.fromRGB(255, 80, 120), neon = true, life = T })
				local st = { tilt = math.rad(84), phi = 0, spin = 0, drop = 14, buzz = 0 }
				S.loop(function(dt, t)
					if not (segs[1].Parent and S.alive(rec)) then
						return false
					end
					local w = 3 + 16 * (1 - st.tilt / math.rad(84))
					st.phi = st.phi + w * dt
					st.spin = st.spin + w * 0.5 * dt
					local h = Vector3.new(math.cos(st.phi), 0, math.sin(st.phi))
					local n = UP * math.cos(st.tilt) + h * math.sin(st.tilt)
					local e1 = Vector3.new(-h.Z, 0, h.X)
					local e2 = n:Cross(e1)
					local C = P + UP * (R * math.sin(st.tilt) + 0.35 + st.drop + math.sin(t * 60) * 0.06 * st.buzz)
					for i = 1, NS do
						local b = st.spin + i * 2 * math.pi / NS
						local q = C + (e1 * math.cos(b) + e2 * math.sin(b)) * R
						local tg = e2 * math.cos(b) - e1 * math.sin(b)
						segs[i].CFrame = CFrame.lookAt(q, q + tg, n)
					end
					local g = C + (e1 * math.cos(st.spin) + e2 * math.sin(st.spin)) * R
					gem.CFrame = CFrame.new(g - e2 * 0.6)
					return true
				end, T)
				S.anim(0.3, function(a)
					st.drop = 14 * (1 - a) * (1 - a)
				end, function()
					S.fx("thud", { pos = P, r = 3 })
					S.say(P + UP * 10, "VRRR...", cG, 0.9)
				end)
				S.warn(P, R + 0.8, 1.4, c)
				S.anim(1.3, function(a)
					st.tilt = math.rad(84) * (1 - a * a)
				end, function()
					st.tilt = 0
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.buzz = 1
					S.show("label", P + UP * 6, { tx = "CLANG!", c = cG, size = 1.3 })
					S.show("ring", P + UP * 0.5, { c = cG, r = R + 1 })
					S.shake(P, 0.9)
					S.hit(u, P, R + 0.6, 9 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
					S.warn(P, R + 0.8, 0.9, c)
				end)
				for i = 1, 2 do
					G.after(1.6 + 0.5 * i, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * (6 + i), "DRIIIN!", cG, 0.5)
						S.show("ring", P + UP * 0.5, { c = cG, r = R + 2 * i })
						S.hit(u, P, R + 0.6, 3 * k, { knock = 10 + 8 * i, up = 4 * i, fx = item.fx, bag = rec })
						st.buzz = 1 - 0.5 * i
						if i == 1 then
							S.warn(P, R + 0.8, 0.5, c)
						end
					end, "orecchini trillo")
				end
				G.after(2.8, function()
					for i = 1, NS do
						if segs[i].Parent then
							S.fade(segs[i], 0.3)
						end
					end
					if gem.Parent then
						S.fade(gem, 0.3)
					end
				end, "orecchini fine")
			end, "orecchini")
		end,
	}
end
