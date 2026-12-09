-- PELLICOLA PER BAGAGLI (stella P, trap): le trappole che incellofanano restano. In piu' sotto il nemico spunta
-- la pedana girevole della macchina che avvolge le valigie (il cerchio e' l'avviso): "SI GIRA!". La pedana
-- lo fa girare come una trottola mentre il rotolo sul palo sale e scende e la pellicola trasparente lo avvolge
-- strato dopo strato, "AVVOLTO!". Alla fine la pedana va a tutta velocita' e lo srotola via: "ZZZIIIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FILM = Color3.fromRGB(170, 225, 255)
	local DISK = Color3.fromRGB(70, 75, 85)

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cF = item.colors[2] or FILM
				local c = G.fxColor(item.fx, cF)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 7, 7), color = DISK, mat = "Metal", life = L })
				local stripe = S.part({ size = Vector3.new(6.6, 0.55, 0.5), color = Color3.fromRGB(255, 200, 40), life = L })
				local pole = S.part({ size = Vector3.new(0.5, 7, 0.5), color = Color3.fromRGB(190, 195, 205), mat = "Metal", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 1, 1), color = cF, mat = "Glass", transp = 0.3, life = L })
				local wrap = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.4, 3.4), color = c, mat = "Glass", transp = 0.45, life = L })
				local wrap2 = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.8, 3.8), color = c, mat = "Glass", transp = 0.7, life = L })
				-- st.up: uscita da terra; st.h: altezza della pellicola; st.rot: giro della pedana
				local st = { up = 0, h = 0, rot = 0, speed = 0, rollY = 1, burst = 0 }
				S.loop(function(dt, t)
					if not disk.Parent then
						return false
					end
					st.rot = st.rot + st.speed * dt
					local y = -0.5 + 0.75 * st.up
					disk.CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, st.rot, math.pi / 2)
					stripe.CFrame = CFrame.new(P + UP * (y + 0.05)) * CFrame.Angles(0, st.rot, 0)
					pole.CFrame = CFrame.new(P + side * 4.6 + UP * (7 * st.up - 3.5))
					local ry = 0.6 + st.rollY * 5
					roll.CFrame = CFrame.new(P + side * 4 + UP * ry) * CFrame.Angles(0, 0, math.pi / 2)
					local h = math.max(0.1, st.h * 6)
					local r = 3.4 + st.burst * 6
					wrap.Size = Vector3.new(h, r, r)
					wrap.CFrame = CFrame.new(P + UP * (y + h / 2)) * CFrame.Angles(0, st.rot * 1.5, math.pi / 2)
					wrap.Transparency = (st.h > 0) and (0.45 + 0.55 * st.burst) or 1
					wrap2.Size = Vector3.new(math.max(0.1, h * 0.8), r + 0.4, r + 0.4)
					wrap2.CFrame = CFrame.new(P + UP * (y + h * 0.45)) * CFrame.Angles(0, -st.rot, math.pi / 2)
					wrap2.Transparency = (st.h > 0.3) and (0.7 + 0.3 * st.burst) or 1
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.up = S.ease.back(a)
				end)
				S.say(pole, "SI GIRA!", c, 0.7)
				S.warn(P, 3.5, 0.9, c)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.speed = 6
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(P, 3.6, 1.3, c)
						S.anim(1.2, function(a)
							st.h = a
							st.rollY = 0.5 + 0.5 * math.cos(a * math.pi * 3)
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "AVVOLTO!", c = c, size = 1.1 })
						local n, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2)
						end
					end },
					{ 2.1, function()
						S.say(pole, "ULTIMO GIRO!", c, 0.5)
						S.warn(P, 4, 0.55, c)
						S.anim(0.4, function(a)
							st.speed = 6 + 24 * a
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "ZZZIIIP!", c = c, size = 1.4 })
						S.fx("vortex", { c = c, pos = P, r = 4, time = 0.6 })
						local n, list = S.hit(u, P, 4, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5)
						end
						S.anim(0.35, function(a)
							st.burst = a
						end)
					end },
					{ 3.2, function()
						for _, p in ipairs({ disk, stripe, pole, roll, wrap, wrap2 }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "avvolgi_bagagli")
		end,
	}
end
