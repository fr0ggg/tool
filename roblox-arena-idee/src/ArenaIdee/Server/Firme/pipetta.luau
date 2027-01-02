-- PIPETTA (stella L, shoot): le gocce di reagente plic plic restano. Al primo colpo e poi ogni cinque sotto
-- il nemico si stende una grossa CARTINA TORNASOLE e sopra cala una pipetta gigante: "ESPERIMENTO!" (il
-- cerchio e' l'avviso). Strizza la pompetta: PLIC, la cartina diventa gialla; PLIC, arancione... e all'ultima
-- goccia rossa come il fuoco: "ACIDISSIMO!", la cartina frizza in una nuvola di schiuma che brucia chi c'e' sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(210, 235, 245)
	local LIME = Color3.fromRGB(150, 230, 90)
	local STEPS = {
		{ 0.75, Color3.fromRGB(240, 220, 60), "PLIC" },
		{ 1.1, Color3.fromRGB(250, 150, 40), "PLIC!" },
		{ 1.45, Color3.fromRGB(235, 40, 40), "PLOC!!" },
	}

	local function test(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.pipBusy = G.now() + 3
		local k = S.mul(item)
		local cB = item.colors[2] or LIME
		local c = G.fxColor(item.fx, cB)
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
			local L = 2.6
			local strip = S.part({ size = Vector3.new(4.5, 0.1, 8), color = Color3.fromRGB(120, 200, 110), life = L, cf = S.face(P + UP * 0.06, d) })
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.9, 0.9), color = item.colors[1] or GLASS, transp = 0.45, life = L })
			local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.35, 0.35), color = item.colors[1] or GLASS, transp = 0.3, life = L })
			local bulb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cB, life = L })
			local st = { h = 16, sq = 0 }
			S.loop(function(dt, t)
				if not tube.Parent then
					return false
				end
				local top = P + UP * (st.h + 5.6)
				tube.CFrame = CFrame.new(top - UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2)
				tip.CFrame = CFrame.new(top - UP * 5.5) * CFrame.Angles(0, 0, math.pi / 2)
				local s = 1.8 - st.sq * 0.7
				bulb.Size = Vector3.new(s, 1.8 + st.sq * 0.4, s)
				bulb.CFrame = CFrame.new(top + UP * 0.6)
				return t < L
			end, L)
			S.anim(0.4, function(a)
				st.h = 16 - 10 * S.ease.out(a)
			end)
			S.say(u.model, "ESPERIMENTO!", cB, 0.7)
			S.warn(P, 3.5, 0.75, c)
			for i = 1, #STEPS do
				local sp = STEPS[i]
				G.after(sp[1] - 0.25, function()
					S.anim(0.25, function(a)
						st.sq = math.sin(a * math.pi)
					end)
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), color = c, neon = true, life = 0.4 })
					local from = P + UP * (st.h - 0.2)
					S.anim(0.25, function(a)
						if drop.Parent then
							drop.CFrame = CFrame.new(from:Lerp(P + UP * 0.3, a * a))
						end
					end)
				end, "pipetta")
				G.after(sp[1], function()
					if not u.alive then
						return
					end
					strip.Color = sp[2]
					S.say(P + UP * 3, sp[3], sp[2], 0.3)
					S.fx("pop", { c = sp[2], pos = P + UP * 0.3, r = 1.5 })
					S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = w })
				end, "pipetta")
			end
			S.seq({
				{ 1.5, function()
					S.warn(P, 4, 0.5, STEPS[3][2])
				end },
				{ 2.0, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "ACIDISSIMO!", c = STEPS[3][2], size = 1.3 })
					S.show("smoke", P + UP, { c = Color3.fromRGB(255, 235, 240), n = 9 })
					S.fx("pop", { c = c, pos = P + UP, r = 4 })
					local _, list = S.hit(u, P, 4, 8 * k, { knock = 12, up = 8, fx = item.fx, bag = w })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "burn", 2)
					end
					S.anim(0.4, function(a)
						st.h = 6 + 12 * a * a
					end)
				end },
				{ 2.2, function()
					S.fade(strip, 0.35)
					S.fade(tube, 0.3)
					S.fade(tip, 0.3)
					S.fade(bulb, 0.3)
				end },
			})
		end, "pipetta")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.pipBusy or 0) then
				return
			end
			test(ps, item, w)
		end,
	}
end
