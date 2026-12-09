-- TENDA ALLAGATA (stella P, strike): l'acquazzone della prima notte di campeggio cade sui nemici come
-- sempre. In piu' sopra il nemico si monta un TELO DA TENDA su quattro paletti e la pioggia ci si raccoglie
-- sopra in una pancia d'acqua che cresce, "GLU GLU GLU...", gocciolando "PLIC!" (il cerchio e' l'avviso).
-- Da sotto spunta un manico di scopa che da' un colpetto al telo: "TOC!"... "SPLASH!", tutta l'acqua gli
-- crolla in testa e lo lascia fradicio e lento. Il telo, sgonfio, si affloscia per terra: "FLOP".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 150, 230)
	local POLE = Color3.fromRGB(150, 150, 160)
	local WOOD = Color3.fromRGB(160, 115, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or Color3.fromRGB(70, 150, 80)
			local c = G.fxColor(item.fx, WATER)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local H = 8
				local poles = {}
				for i = 1, 4 do
					local sx = (i <= 2) and 1 or -1
					local sz = (i % 2 == 0) and 1 or -1
					poles[i] = { p = S.part({ size = Vector3.new(0.3, H, 0.3), color = POLE, mat = "Metal", life = L }), at = P + side * sx * 4 + d * sz * 4 }
				end
				local tarp = S.part({ size = Vector3.new(8.6, 0.25, 8.6), color = cT, mat = "Fabric", life = L })
				local belly = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cT, mat = "Fabric", life = L })
				local water = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.3, life = L })
				local broom = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.35, 0.35), color = WOOD, mat = "Wood", life = L })
				local st = { up = -H, r = 1, sag = 0, poke = -6, drop = 0, flop = 0 }
				S.loop(function(dt, t)
					if not tarp.Parent then
						return false
					end
					local top = P + UP * (H + st.up - st.flop)
					for i = 1, 4 do
						poles[i].p.CFrame = CFrame.new(poles[i].at + UP * (H / 2 + st.up)) * CFrame.Angles(st.flop * 0.08, 0, st.flop * 0.08 * ((i <= 2) and 1 or -1))
					end
					tarp.CFrame = CFrame.lookAt(top, top + d)
					local r = st.r
					belly.Size = Vector3.new(r * 1.1, r * 0.8, r * 1.1)
					belly.CFrame = CFrame.new(top - UP * (r * 0.3 + st.sag) + Vector3.new(0, math.sin(t * 7) * 0.08, 0))
					water.Size = Vector3.new(r, r * 0.7, r)
					water.CFrame = CFrame.new(top + UP * 0.2 - UP * (st.sag + st.drop))
					broom.CFrame = CFrame.new(P + d * 1.5 + UP * (st.poke + 3)) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.up = -H * (1 - S.ease.back(a))
				end)
				S.say(P + UP * (H + 3), "GLU GLU GLU...", c, 0.9)
				S.anim(1.1, function(a)
					st.r = 1 + 4.5 * a
					st.sag = 1.6 * a
				end)
				S.warn(P, 5, 1.65, c)
				for i = 1, 3 do
					G.after(0.3 + i * 0.25, function()
						S.show("label", P + side * (i - 2) * 1.5 + UP * (H - 2), { tx = "PLIC!", c = c, size = 0.6 })
					end, "tenda plic")
				end
				S.seq({
					{ 1.1, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.25, function(a)
							st.poke = -6 + 5.2 * S.ease.out(a)
						end)
					end },
					{ 1.35, function()
						S.say(P + d * 1.5 + UP * (H - 1), "TOC!", WOOD, 0.4)
						st.sag = 2.2
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.drop = (H - 1) * a * a
						end, function()
							water.Transparency = 1
						end)
						S.anim(0.3, function(a)
							st.r = 5.5 - 4.5 * a
							st.sag = 2.2 * (1 - a)
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.5 })
						S.fx("geyser", { c = c, pos = P, r = 4 })
						S.show("ring", P, { c = c, r = 7, n = 3 })
						S.hit(u, P, 5, 11 * k, { knock = 10, slow = 2, fx = item.fx, bag = rec })
						st.poke = -6
					end },
					{ 2.4, function()
						S.say(P + UP * 4, "FRADICIO!", c, 0.6)
						S.anim(0.5, function(a)
							st.flop = (H - 0.5) * S.ease.bounce(a)
						end, function()
							S.show("label", P + UP * 3, { tx = "FLOP", c = cT, size = 0.8 })
						end)
					end },
					{ 3.5, function()
						for i = 1, 4 do
							S.fade(poles[i].p, 0.3)
						end
						for _, p in ipairs({ tarp, belly, water, broom }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "tenda_allagata")
		end,
	}
end
