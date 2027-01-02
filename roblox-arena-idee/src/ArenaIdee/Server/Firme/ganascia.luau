-- GANASCIA (stella Q, trap): la ganascia che blocca il piede di chi passa resta. In piu' sopra il nemico
-- cala una GANASCIA GIGANTE gialla (il cerchio e' l'avviso): "CLANK! SOSTA VIETATA!". Col piede bloccato lui
-- puo' solo saltellare sul posto, "BOING! BOING! BOING!". Poi arriva volando una chiavona: "DOV'E' LA
-- CHIAVE?... ECCOLA!", entra nel lucchetto, gira "CLIC!" e la molla scatta: la ganascia si spalanca di
-- colpo, "TOING!", e lo sbalza via mentre le due ganasce volano in giro come mollette.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 30)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local STEEL = Color3.fromRGB(190, 195, 205)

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
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cB = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cY)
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
				local L = 3.6
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3, 3), color = cY, mat = "Metal", life = L })
				local hub = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.1, 1.1), color = cB, life = L })
				local lock = S.part({ size = Vector3.new(1, 1.2, 0.6), color = cB, life = L })
				local jaws = {}
				for j = 1, 2 do
					jaws[j] = S.part({ size = Vector3.new(2.4, 0.6, 0.9), color = cY, mat = "Metal", life = L })
				end
				local shaft = S.part({ size = Vector3.new(0.3, 0.3, 1.8), color = STEEL, mat = "Metal", life = L })
				local bow = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.3, 1.3), color = STEEL, mat = "Metal", life = L })
				local st = { y = 14, open = 0.9, key = P - d * 12 + UP * 9, turn = 0, keyOn = false, fly = 0 }
				S.loop(function(dt, t)
					if not disc.Parent then
						return false
					end
					local C = P + UP * (1.5 + st.y)
					local f = CFrame.lookAt(C, C + d)
					disc.CFrame = f * CFrame.Angles(0, math.pi / 2, 0)
					hub.CFrame = disc.CFrame
					lock.CFrame = f * CFrame.new(0, -0.7, 0.75)
					for j = 1, 2 do
						local side = (j == 1) and -1 or 1
						jaws[j].CFrame = f * CFrame.new(0, st.fly * 3, 0) * CFrame.Angles(0, 0, side * (0.6 + st.open + st.fly * 4)) * CFrame.new(side * 1.5, 1.2, 0)
					end
					if st.keyOn then
						local kf = CFrame.lookAt(st.key, st.key + d) * CFrame.Angles(0, 0, st.turn)
						shaft.CFrame = kf
						bow.CFrame = kf * CFrame.new(0, 0, 1.4) * CFrame.Angles(0, math.pi / 2, 0)
						shaft.Transparency = 0
						bow.Transparency = 0
					else
						shaft.Transparency = 1
						bow.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				-- la ganascia cala dall'alto: il cerchio resta acceso finche' scatta la molla
				S.warn(P, 3.5, 0.6, c)
				S.anim(0.6, function(a)
					st.y = 14 * (1 - a * a)
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.open = 0.9 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "CLANK!", c = cY, size = 1.2 })
						S.say(P + UP * 9, "SOSTA VIETATA!", cY, 0.8)
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 2.1, c)
					end },
					{ 1.05, function()
						for i = 1, 3 do
							G.after((i - 1) * 0.33, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * (5 + i), { tx = "BOING!", c = cY, size = 0.6 + i * 0.15 })
								S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 14, slow = 0.6, fx = item.fx, bag = rec })
							end, "ganascia boing")
						end
					end },
					{ 1.6, function()
						st.keyOn = true
						S.say(st.key, "DOV'E' LA CHIAVE?... ECCOLA!", STEEL, 0.9)
						local from = st.key
						local to = P + UP * 0.8 - d * 2.2
						S.anim(0.6, function(a)
							st.key = from:Lerp(to, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
						end)
					end },
					{ 2.25, function()
						S.anim(0.2, function(a)
							st.turn = a * math.pi / 2
						end)
						S.show("label", P - d * 2 + UP * 4, { tx = "CLIC!", c = STEEL, size = 0.9 })
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.5, function(a)
							st.fly = a
						end)
						S.show("label", P + UP * 8, { tx = "TOING!", c = c, size = 1.4 })
						S.show("ring", P, { c = cY, r = 5 })
						S.hit(u, P, 4, 7 * k, { knock = 18, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						st.keyOn = false
						for _, p in ipairs({ disc, hub, lock, jaws[1], jaws[2] }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "ganascia")
		end,
	}
end
