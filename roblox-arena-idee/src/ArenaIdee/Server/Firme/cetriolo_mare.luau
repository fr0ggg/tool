-- CETRIOLO DI MARE (stella S, trap): la trappola che spruzza la colla bianca resta. In piu' arriva strisciando un
-- cetriolo di mare simpatico, con gli occhietti e la pancia a bozzi: "PIANO PIANO...". Fa il trucco dei veri
-- cetrioli di mare, che diventano molli o duri in un attimo: prima tutto MOLLICCIO si avvolge attorno ai piedi
-- del nemico come una ciambella e lo trattiene (il cerchio e' l'avviso). Poi "DURO!": diventa rigido come un
-- cerchio di legno, si stringe... e scatta aperto come una molla: "TWANG!", il nemico vola in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(140, 95, 60)
	local OLIVE = Color3.fromRGB(120, 130, 60)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local N = 8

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
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BROWN
				local cO = item.colors[2] or OLIVE
				local c = G.fxColor(item.fx, WHITE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local L = 3.6
				local balls = {}
				for i = 1, N do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and cO or cB, mat = "Sand", life = L })
				end
				local eyes = {}
				for j = 1, 2 do
					eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = WHITE, life = L })
					eyes[j + 2] = S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = BLACK, life = L })
				end
				-- ring = 0 in fila per terra, 1 ciambella attorno al nemico; r = raggio; soft = tremolio; y = quota
				local st = { head = P - d * 9, ring = 0, r = 2.2, soft = 0, y = 0, spin = 0 }
				local function spot0(i, t)
					local a = (i - 1) / (N - 1)
					local wave = math.sin(t * 7 - i) * 0.25
					local line = st.head - d * (i - 1) * 1.05 + UP * (0.6 + math.max(0, wave))
					local an = i * math.pi * 2 / N + st.spin
					local ring = P + Vector3.new(math.cos(an), 0, math.sin(an)) * st.r + UP * (0.7 + st.y)
					return line:Lerp(ring, st.ring), a
				end
				S.loop(function(dt, t)
					if not balls[1].Parent then
						return false
					end
					for i = 1, N do
						local p = spot0(i, t)
						local wob = 1 + math.sin(t * 16 + i * 1.3) * 0.15 * st.soft
						local s = 1.3 * wob
						balls[i].Size = Vector3.new(s, s, s)
						balls[i].CFrame = CFrame.new(p)
					end
					local hp = balls[1].Position
					local look = G.flatDir(balls[2].Position, hp)
					local sd = Vector3.new(-look.Z, 0, look.X)
					for j = 1, 2 do
						local sj = (j == 1) and -1 or 1
						local ep = hp + look * 0.45 + sd * sj * 0.32 + UP * 0.45
						eyes[j].CFrame = CFrame.new(ep)
						eyes[j + 2].CFrame = CFrame.new(ep + look * 0.18)
					end
					return S.alive(rec)
				end, L)
				S.say(balls[1], "PIANO PIANO...", cO, 0.6)
				local h0 = st.head
				S.anim(0.6, function(a)
					st.head = h0:Lerp(P - d * 3, a)
				end)
				S.seq({
					{ 0.5, function()
						S.warn(P, 3, 0.85, c)
					end },
					{ 0.65, function()
						st.soft = 1
						S.say(balls[1], "MOLLICCIO...", cO, 0.7)
						S.anim(0.4, function(a)
							st.ring = S.ease.inOut(a)
							st.spin = a * 2
						end)
					end },
					{ 1.35, function()
						if u.alive then
							S.show("label", P + UP * 5, { tx = "SPLOSH!", c = cO, size = 0.9 })
							S.hit(u, P, 3, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						end
					end },
					{ 1.6, function()
						st.soft = 0
						for i = 1, N do
							balls[i].Color = cB:Lerp(BLACK, 0.3)
						end
						S.show("label", P + UP * 5.5, { tx = "DURO!", c = cB, size = 1.1 })
						S.warn(P, 3.2, 0.65, c)
						S.anim(0.6, function(a)
							st.r = 2.2 - 0.5 * a
						end)
					end },
					{ 2.25, function()
						S.anim(0.15, function(a)
							st.r = 1.7 + 3.5 * a
							st.y = 2 * a
						end)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TWANG!", c = cO, size = 1.3 })
						S.show("ring", P + UP * 1, { c = cO, n = 2, r = 5 })
						S.hit(u, P, 3.2, 8 * k, { knock = 8, up = 26, fx = item.fx, bag = rec })
					end },
					{ 2.55, function()
						for i = 1, N do
							balls[i].Color = (i % 2 == 0) and cO or cB
						end
						st.soft = 1
						S.say(balls[1], "AAAH... ORA MI RILASSO.", cO, 0.8)
						S.anim(0.4, function(a)
							st.y = 2 * (1 - a)
						end)
					end },
					{ 3.15, function()
						for i = 1, N do
							S.fade(balls[i], 0.3)
						end
						for j = 1, 4 do
							S.fade(eyes[j], 0.3)
						end
					end },
				})
			end, "cetriolo_mare")
		end,
	}
end
