-- LANCIO DEL PESO (stella R, throw): il peso che cade e fa tremare il terreno resta. In piu' un secondo
-- peso ti gira attorno, "GIRA... GIRA...", e parte ad arco sul cerchio sotto il nemico: "TUNF!". Poi arriva
-- il giudice col METRO A NASTRO: il nastro giallo si srotola da te fino al peso ("RECORD?!", la striscia
-- e' l'avviso)... e si riavvolge di scatto, "ZZZIP!", trascinando il peso che rotola indietro lungo la
-- striscia travolgendo chi c'e'. Arrivato da te: "...TRE CENTIMETRI IN MENO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAPE = Color3.fromRGB(255, 210, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local cI = item.colors[1] or Color3.fromRGB(110, 110, 120)
				local c = G.fxColor(item.fx, Color3.fromRGB(170, 120, 70))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local R = 0.9 + 0.4 * (item.size or 1)
				local shot = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cI, mat = "Metal", life = L })
				local st = { orbit = true }
				S.loop(function(dt, t)
					if not (st.orbit and shot.Parent and u.alive and u.root) then
						return false
					end
					shot.Position = u.root.Position + Vector3.new(math.cos(t * 14) * 2.6, 0.5, math.sin(t * 14) * 2.6)
					return true
				end, 0.8)
				S.show("ring", A + UP * 0.2, { c = Color3.new(1, 1, 1), n = 2, r = 3 })
				S.say(u.model, "GIRA... GIRA...", cI, 0.8)
				S.warn(P, 4, 1.5, c)
				local len = math.max(4, (P - A).Magnitude - 2)
				local B = A + d * 1.5
				S.seq({
					{ 0.8, function()
						st.orbit = false
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fly(shot, shot.Position, P + UP * R, 0.7, 14, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TUNF!", c = cI, size = 1.2 })
							S.fx("quake", { pos = P, r = 6 })
							S.shake(P, 0.4)
							S.hit(u, P, 4, 8 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = rec })
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local box = S.part({ size = Vector3.new(1.6, 1.6, 0.8), color = TAPE, cf = S.face(B + UP * 0.8, d), life = 1.9 })
						local tape = S.part({ size = Vector3.new(0.9, 0.12, 0.1), color = TAPE, neon = true, life = 1.9 })
						local m = { l = 0.1 }
						S.loop(function()
							if not tape.Parent then
								return false
							end
							tape.Size = Vector3.new(0.9, 0.12, math.max(0.1, m.l))
							tape.CFrame = S.face(B + d * (m.l / 2) + UP * 0.12, d)
							return true
						end, 1.9)
						S.anim(0.5, function(a)
							m.l = len * S.ease.out(a)
						end, function()
							S.show("label", P + UP * 5, { tx = tostring(math.floor(len + 2)) .. " M... RECORD?!", c = TAPE, size = 0.9 })
						end)
						local seen = {}
						G.after(0.8, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.say(box, "ZZZIP!", TAPE, 0.5)
							local prev = shot.Position
							S.anim(0.45, function(a)
								m.l = len * (1 - a)
								if not shot.Parent then
									return
								end
								local p = B + d * (len * (1 - a) + 0.5) + UP * R
								shot.CFrame = CFrame.new(p) * CFrame.Angles(-a * 12, 0, 0)
								S.sweep(u, prev, p, R + 1, 6 * k, { knock = 10, up = 5, fx = item.fx, bag = rec }, seen)
								prev = p
							end, function()
								if u.alive then
									S.say(u.model, "...TRE CENTIMETRI IN MENO.", TAPE, 0.9)
								end
								S.fade(shot, 0.5)
								S.fade(box, 0.5)
							end)
						end, "peso metro")
					end },
				})
			end, "lancio_peso")
		end,
	}
end
