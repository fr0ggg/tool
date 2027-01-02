-- ETICHETTA DEL BAGAGLIO (stella P, throw): le etichette che incollano restano. In piu' un'etichetta gigante
-- vola girando sul nemico (il cerchio e' l'avviso) e gli si attacca addosso: "ETICHETTATO!", e c'e' scritto
-- "DESTINAZIONE: LONTANO". Dal lato arriva subito il trattorino delle piste coi carrelli e la lucina
-- arancione, "BIP BIP!", che lo carica al volo e lo porta via: "SPEDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TAG = Color3.fromRGB(255, 220, 60)
	local CART = Color3.fromRGB(240, 240, 245)
	local ORANGE = Color3.fromRGB(255, 140, 30)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or TAG
				local cD = item.colors[2] or Color3.fromRGB(30, 30, 30)
				local c = G.fxColor(item.fx, cT)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				-- etichetta: cartellino + buco + laccio
				local tag = S.part({ size = Vector3.new(2.2, 3.2, 0.12), color = cT, life = L })
				local hole = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.2), color = cD, life = L })
				local band = S.part({ size = Vector3.new(0.12, 1.6, 0.12), color = cD, life = L })
				local st = { at = G.pos(u) + UP * 3, spin = 0, stuck = nil }
				S.loop(function(dt, t)
					if not tag.Parent then
						return false
					end
					local p = st.at
					if st.stuck and st.stuck.alive then
						p = G.pos(st.stuck) + d * -1.4 + UP * 0.8
					end
					local cf = S.face(p, d) * CFrame.Angles(0, st.spin, math.sin(t * 6) * 0.15)
					tag.CFrame = cf
					hole.CFrame = cf * CFrame.new(0, 1.2, 0)
					band.CFrame = cf * CFrame.new(0, 2.1, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 3.2, 0.7, c)
				local from = st.at
				S.anim(0.7, function(a)
					st.at = from:Lerp(P + UP * 2.5, a) + UP * math.sin(a * math.pi) * 4
					st.spin = a * 12
				end)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.spin = 0
						S.show("label", P + UP * 6, { tx = "ETICHETTATO!", c = cT, size = 1.1 })
						local n, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						if list[1] then
							st.stuck = list[1].u
							S.status(list[1].u, "sticky", 1.2)
						end
						S.say(tag, "DESTINAZIONE: LONTANO", cD, 0.9)
						-- il trattorino parte dal lato
						local A = P - side * 20
						local B = P + side * 14
						local L2 = 1.9
						local body = S.part({ size = Vector3.new(2.6, 1.6, 3.4), color = ORANGE, life = L2 })
						local cab = S.part({ size = Vector3.new(2.2, 1.4, 1.4), color = CART, transp = 0.3, life = L2 })
						local cart = S.part({ size = Vector3.new(3, 1, 4), color = CART, mat = "Metal", life = L2 })
						local lamp = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = ORANGE, neon = true, life = L2 })
						local wheels = {}
						for i = 1, 4 do
							wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = Color3.fromRGB(30, 30, 30), life = L2 })
						end
						local seen = {}
						local prev = A
						S.warn(P, 3.6, 1.15, ORANGE)
						S.show("label", A + UP * 4, { tx = "BIP BIP!", c = ORANGE, size = 0.9 })
						S.anim(1.6, function(a)
							-- piano piano fino a 0,5, poi a tutto gas
							local f = (a < 0.5) and (a * 0.55) or (0.275 + (a - 0.5) * 1.45)
							local p = A:Lerp(B, f)
							local cf = CFrame.fromMatrix(p + UP * 1.1, -d, UP)
							body.CFrame = cf
							cab.CFrame = cf * CFrame.new(0, 1.5, 0.6)
							cart.CFrame = cf * CFrame.new(0, -0.3, 4.2)
							lamp.CFrame = cf * CFrame.new(0, 2.5, 0.6)
							lamp.Transparency = (math.floor(a * 16) % 2 == 0) and 0 or 0.8
							for i = 1, 4 do
								local x = (i <= 2) and 0 or 4.2
								local zs = (i % 2 == 0) and 1 or -1
								wheels[i].CFrame = cf * CFrame.new(1.5 * zs, -0.6, x) * CFrame.Angles(a * 30, 0, 0)
							end
							if a > 0.5 and S.alive(rec) and u.alive then
								local hitList = S.sweep(u, prev, p, 2.4, 8 * k, { knock = 24, up = 6, stun = 0.3, fx = item.fx, bag = rec }, seen)
								if hitList[1] then
									S.show("label", p + UP * 6, { tx = "SPEDITO!", c = ORANGE, size = 1.3 })
									st.stuck = nil
									st.at = p + UP * 3
								end
							end
							prev = p
						end, function()
							for _, q in ipairs({ body, cab, cart, lamp }) do
								S.fade(q, 0.2)
							end
							for i = 1, 4 do
								S.fade(wheels[i], 0.2)
							end
						end)
					end },
					{ 2.7, function()
						S.fade(tag, 0.3)
						S.fade(hole, 0.3)
						S.fade(band, 0.3)
					end },
				})
			end, "etichetta_bagaglio")
		end,
	}
end
