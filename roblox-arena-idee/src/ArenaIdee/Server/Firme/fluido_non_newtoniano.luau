-- FLUIDO NON NEWTONIANO (stella O, trap): le pozze di pappa d'amido che impantanano restano. In piu' sotto
-- il nemico si allarga una pozza bianca: "SE STAI FERMO... AFFONDI!", e lui ci resta invischiato. Poi
-- arriva il MARTELLONE dell'esperimento: "SE PICCHI FORTE..." BAM! La pappa diventa dura come un tappeto
-- elastico, il martello rimbalza via girando e il nemico schizza in aria: "BOING!". "...E SE VAI PIANO?": il
-- martello si posa piano piano, affonda e resta INCASTRATO. Strattone, "PLOP!": schizzi di pappa addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local HEAD = Color3.fromRGB(205, 70, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(245, 245, 240)
			local cC = item.colors[2] or Color3.fromRGB(240, 225, 185)
			local c = G.fxColor(item.fx, cC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.5, 0.5), color = cW, mat = "SmoothPlastic", life = L })
				local handle = S.part({ size = Vector3.new(0.7, 6, 0.7), color = WOOD, mat = "Wood", transp = 1, life = L })
				local head = S.part({ size = Vector3.new(2.4, 2.4, 3.8), color = HEAD, transp = 1, life = L })
				-- st.r = raggio pozza; y = altezza del martello; rot = giravolta; wob = tremolio pozza
				local st = { r = 0.5, y = 14, rot = 0, wob = 0 }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					local w = 1 + st.wob * math.sin(t * 30) * 0.08
					pool.Size = Vector3.new(0.3, st.r * 2 * w, st.r * 2 / w)
					pool.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
					local hc = CFrame.new(P + UP * st.y) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(st.rot, 0, 0)
					head.CFrame = hc
					handle.CFrame = hc * CFrame.new(0, 4.2, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.r = 0.5 + 3.6 * S.ease.out(a)
				end)
				S.say(P + UP * 6, "SE STAI FERMO...", cC, 0.6)
				S.warn(P, 3.8, 0.6, c)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "...AFFONDI!", c = cC, size = 1 })
						st.wob = 1
						local _, list = S.hit(u, P, 3.8, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 0.8)
						end
					end },
					{ 0.7, function()
						head.Transparency = 0
						handle.Transparency = 0
						S.say(P + UP * 11, "SE PICCHI FORTE...", HEAD, 0.6)
						S.warn(P, 3.6, 0.6, HEAD)
						S.anim(0.2, function(a)
							st.y = 14 - 3 * a
						end)
					end },
					{ 1.2, function()
						S.anim(0.1, function(a)
							st.y = 11 - 9.6 * a * a
						end)
					end },
					{ 1.3, function()
						st.wob = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BAM! E' DURO!", c = HEAD, size = 1.2 })
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 3.6, 6 * k, { knock = 4, up = 26, fx = item.fx, bag = rec })
						S.anim(0.5, function(a)
							st.y = 1.4 + 9 * S.ease.out(a)
							st.rot = math.pi * 2 * a
						end)
						S.say(head, "BOING!", cW, 0.5)
					end },
					{ 1.9, function()
						st.rot = 0
						S.say(P + UP * 12, "...E SE VAI PIANO?", cC, 0.7)
						S.anim(0.6, function(a)
							st.y = 10.4 - 9.2 * a
						end)
					end },
					{ 2.5, function()
						st.wob = 0.6
						S.say(P + UP * 5, "GLUB... INCASTRATO!", HEAD, 0.6)
						S.warn(P, 3.6, 0.6, c)
						S.anim(0.4, function(a)
							st.y = 1.2 - 1.1 * a
						end)
					end },
					{ 3.1, function()
						st.wob = 0
						S.anim(0.3, function(a)
							st.y = 0.1 + 14 * a
						end)
						S.fade(head, 0.3)
						S.fade(handle, 0.3)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PLOP!", c = cW, size = 1.3 })
						for i = 1, 5 do
							local a = i * math.pi * 2 / 5
							local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, life = 0.8 })
							S.fly(b, P + UP * 0.5, P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * 2.5, 0.35, 3)
						end
						S.hit(u, P, 3.6, 6 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
						S.fade(pool, 0.4)
					end },
				})
			end, "fluido_non_newtoniano")
		end,
	}
end
