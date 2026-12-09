-- TORNIO DEL VASAIO (stella M, throw): il vaso modellato al volo e spaccato in testa resta. In piu'
-- davanti a te compare il tornio con un vaso d'argilla che cresce: "PIANO... PIANO...". Ma il tornio
-- accelera da solo, "TROPPO VELOCE!", il vaso traballa, si allarga e si schiaccia in un piatto storto
-- che schizza palle d'argilla sul nemico (un cerchio per ognuna): "SPLAT! SPLAT!". Alla fine il piatto
-- vola via come un disco e gli piomba addosso: "CRASH!", e chi e' sporco d'argilla resta lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 50)
	local CLAY = Color3.fromRGB(190, 110, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CLAY
			local cO = item.colors[2] or Color3.fromRGB(220, 170, 60)
			local c = G.fxColor(item.fx, cC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = O + d * 4 + side * 2
				local L = 3.8
				local base = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.4, 2.4), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(W + UP) * CFrame.Angles(0, 0, math.pi / 2) })
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4, 4), color = WOOD, mat = "Wood", life = L })
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(1, 2, 2), color = cC, mat = "Slate", life = L })
				local st = { h = 1, w = 2, rot = 0, spd = 3, wob = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and disc.Parent) then
						return false
					end
					st.rot = st.rot + dt * st.spd
					local top = CFrame.new(W + UP * 2.15) * CFrame.Angles(0, st.rot, 0)
					disc.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
					pot.Size = Vector3.new(st.h, st.w, st.w)
					pot.CFrame = top * CFrame.Angles(math.sin(t * 25) * st.wob, 0, math.cos(t * 25) * st.wob) * CFrame.new(0, 0.15 + st.h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					return true
				end, L)
				S.say(pot, "PIANO... PIANO...", cC, 0.8)
				S.anim(0.6, function(a)
					st.h = 1 + a * 2.5
				end)
				S.seq({
					{ 0.6, function()
						st.spd = 14
						st.wob = 0.2
						S.say(base, "TROPPO VELOCE!", cO, 0.8)
						S.show("glyphs", W + UP * 5, { tx = "?!", c = cO, n = 4, mode = "spin" })
						S.warn(P, 3.5, 0.9, c)
						S.anim(0.6, function(a)
							st.h = 3.5 - a * 3
							st.w = 2 + a * 3
						end)
					end },
				})
				-- palle d'argilla: due spruzzi con cerchio, poi il piatto-disco
				for j = 0, 1 do
					G.after(1.5 + j * 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(P + side * (j == 0 and 1.5 or -1.5))
						local blob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cC, mat = "Slate", life = 1 })
						S.fly(blob, W + UP * 3, Q + UP, 0.3, 3, function()
							S.show("label", Q + UP * 5, { tx = "SPLAT!", c = cC, size = 0.9 })
							S.fx("poof", { c = cC, pos = Q, r = 2.5 })
							S.hit(u, Q, 3.5, 6 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
							S.remove(blob)
						end)
					end, "tornio splat")
				end
				G.after(2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = S.ground(e and e.alive and G.pos(e) or P)
					S.warn(Q, 3.5, 0.6, c)
					st.on = false
					S.say(pot, "VIAAA!", cO, 0.5)
					S.fly(pot, pot.Position, Q + UP * 1.2, 0.6, 5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 6, { tx = "CRASH!", c = cO, size = 1.3 })
						S.show("props", Q + UP, { c = cC, n = 8, mode = "wedge" })
						S.shake(Q, 0.6)
						S.hit(u, Q, 3.5, 9 * k, { knock = 20, up = 6, stun = 0.6, slow = 2, fx = item.fx, bag = rec })
						S.remove(pot)
					end, 3)
					S.fade(disc, 0.8)
					S.fade(base, 0.8)
				end, "tornio piatto")
			end, "tornio vasaio")
		end,
	}
end
