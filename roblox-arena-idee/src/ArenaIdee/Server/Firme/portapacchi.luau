-- PORTAPACCHI (stella L, throw): il box da tetto che rimbalza perdendo borse resta. Al primo lancio e poi
-- ogni quattro cade dal cielo un BOX DA TETTO gigante, aperto come una bocca sopra il nemico (il cerchio e'
-- l'avviso): "C'E' ANCORA POSTO!". Il coperchio si chiude di colpo, "SCLAC!", e lui resta chiuso dentro,
-- stordito, mentre il box trema tutto "PIENO ZEPPO...". Poi si spalanca e lo sputa in aria con una valigia:
-- "TROPPA ROBA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local SILVER = Color3.fromRGB(190, 195, 205)

	local function roofbox(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.boxBusy = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[1] or BLACK
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 40))
		G.after(0.15, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local L = 2.7
			local body = S.part({ size = Vector3.new(5, 2.2, 9), color = cB, mat = "SmoothPlastic", life = L })
			local lid = S.part({ size = Vector3.new(5.2, 1, 9.2), color = cB, mat = "SmoothPlastic", life = L })
			local railL = S.part({ size = Vector3.new(0.3, 0.3, 9.6), color = cS, mat = "Metal", life = L })
			local railR = S.part({ size = Vector3.new(0.3, 0.3, 9.6), color = cS, mat = "Metal", life = L })
			local st = { h = 14, ang = 75, wob = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local cf = S.face(P + UP * (1.1 + st.h), d) * CFrame.Angles(0, 0, math.sin(t * 40) * st.wob)
				body.CFrame = cf
				lid.CFrame = cf * CFrame.new(0, 1.1, 4.6) * CFrame.Angles(math.rad(st.ang), 0, 0) * CFrame.new(0, 0.5, -4.6)
				railL.CFrame = cf * CFrame.new(-2.7, -0.9, 0)
				railR.CFrame = cf * CFrame.new(2.7, -0.9, 0)
				return t < L
			end, L)
			S.say(u.model, "C'E' ANCORA POSTO!", cS, 0.8)
			S.warn(P, 4, 0.8, c)
			S.anim(0.45, function(a)
				st.h = 14 * (1 - S.ease.out(a))
			end)
			S.seq({
				{ 0.8, function()
					if not u.alive then
						return
					end
					S.anim(0.1, function(a)
						st.ang = 75 * (1 - a)
					end)
					S.show("label", P + UP * 6, { tx = "SCLAC!", c = cS, size = 1.2 })
					S.fx("thud", { pos = P, r = 4 })
					S.hit(u, P, 4, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = w })
				end },
				{ 0.95, function()
					st.wob = 0.05
					S.say(P + UP * 4, "PIENO ZEPPO...", cB, 0.6)
					S.warn(P, 4.5, 0.6, c)
				end },
				{ 1.55, function()
					st.wob = 0
					if not u.alive then
						return
					end
					S.anim(0.15, function(a)
						st.ang = 115 * S.ease.back(a)
					end)
					S.show("label", P + UP * 8, { tx = "TROPPA ROBA!", c = c, size = 1.4 })
					S.show("props", P + UP * 2, { c = cS, n = 6, mode = "cube" })
					S.hit(u, P, 4.5, 9 * k, { knock = 14, up = 22, fx = item.fx, bag = w })
					local ok, m = pcall(S.prop, "container", "suitcase", { Color3.fromRGB(200, 60, 60), cS }, 2)
					if ok and m then
						S.remove(m, 1.2)
						S.fly(m, P + UP * 2, P + d * 7, 0.8, 10, nil, 2)
					end
				end },
				{ 2.2, function()
					for _, p in ipairs({ body, lid, railL, railR }) do
						S.fade(p, 0.4)
					end
				end },
			})
		end, "portapacchi")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.boxBusy or 0) then
				return
			end
			roofbox(ps, item, w)
		end,
	}
end
