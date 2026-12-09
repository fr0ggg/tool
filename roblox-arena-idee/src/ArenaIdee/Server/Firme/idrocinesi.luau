-- IDROCINESI (stella K, strike): l'onda che travolge i nemici parte come sempre. In piu' sotto il nemico
-- si allarga una pozzanghera (il cerchio azzurro e' l'avviso) e ne esce una MANO D'ACQUA trasparente,
-- tra te e lui. "PRONTO?": piega il dito indietro contro il pollice, lo tiene teso tremando... e "FLIC!",
-- gli tira una schicchera che lo spara lontano. Poi la mano ricade nella pozzanghera con uno "SPLASH".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 255)
	local FOAM = Color3.fromRGB(230, 245, 255)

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
			local cW = item.colors[1] or WATER
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local H = P - d * 3.2
				local base = CFrame.lookAt(H, H + d)
				local function wp(size, shape)
					return S.part({ size = size, shape = shape, color = cW, transp = 0.3, mat = "Glass", life = 3 })
				end
				local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cW, transp = 0.35, mat = "Glass", life = 3 })
				local wrist = wp(Vector3.new(1, 1.6, 1.6), "Cylinder")
				local palm = wp(Vector3.new(2.4, 2.6, 0.9))
				local thumb = wp(Vector3.new(0.6, 0.6, 1.5))
				local idx = wp(Vector3.new(0.55, 0.55, 2.1))
				local curl1 = wp(Vector3.new(0.5, 0.9, 0.9))
				local curl2 = wp(Vector3.new(0.5, 0.9, 0.9))
				local st = { h = 0, pitch = 0, shake = 0 }
				local function put()
					-- la mano sale da sotto terra: B = attaccatura del polso
					local wH = math.max(0.2, st.h - 3)
					local B = base * CFrame.new(math.sin(G.now() * 50) * st.shake, st.h - 3, 0)
					wrist.Size = Vector3.new(wH, 1.6, 1.6)
					wrist.CFrame = base * CFrame.new(0, wH / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
					palm.CFrame = B * CFrame.new(0, 1.3, 0)
					thumb.CFrame = B * CFrame.new(-1.2, 1.1, -0.6) * CFrame.Angles(0, 0.5, 0)
					idx.CFrame = B * CFrame.new(0.6, 2.6, -0.4) * CFrame.Angles(st.pitch, 0, 0) * CFrame.new(0, 0, -1)
					curl1.CFrame = B * CFrame.new(-0.1, 2.5, -0.4)
					curl2.CFrame = B * CFrame.new(-0.75, 2.4, -0.4)
				end
				put()
				S.warn(P, 4, 1.35, c)
				S.say(P + UP * 4, "SPLISH...", FOAM, 0.6)
				S.anim(0.45, function(a)
					local r = 1 + 9 * S.ease.out(a)
					puddle.Size = Vector3.new(0.2, r, r)
					puddle.CFrame = CFrame.new((P + H) / 2 + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
					st.h = 4.5 * S.ease.back(a)
					put()
				end)
				S.seq({
					{ 0.5, function()
						S.say(palm, "PRONTO?", c, 0.7)
						S.anim(0.6, function(a)
							st.pitch = 1.9 * S.ease.out(a)
							st.shake = 0.12 * a
							put()
						end)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.pitch = 1.9 - 2.2 * a
							st.shake = 0
							put()
						end, function()
							S.show("label", P + UP * 6, { tx = "FLIC!", c = c, size = 1.4 })
							S.show("props", P + UP * 2, { c = FOAM, n = 10, mode = "ball" })
							S.show("ring", P + UP * 0.3, { c = c, r = 4, dur = 0.35 })
							S.hit(u, P - d * 2, 5.5, 12 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
						end)
					end },
					{ 1.9, function()
						S.anim(0.35, function(a)
							st.h = 4.5 * (1 - a)
							put()
						end, function()
							S.fx("geyser", { c = cW, pos = H, r = 3 })
							S.say(H + UP * 2, "SPLASH", FOAM, 0.5)
							local all = { wrist, palm, thumb, idx, curl1, curl2, puddle }
							for i = 1, #all do
								S.fade(all[i], 0.3)
							end
						end)
					end },
				})
			end, "idrocinesi")
		end,
	}
end
