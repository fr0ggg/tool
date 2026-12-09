-- MANDARINO (stella H, lancio): lanci un mandarino grosso come un pallone che atterra accanto al nemico,
-- "TUNF!", e si sbuccia da solo: la buccia si apre a fiore, "SBUCCIA!". Gli spicchi saltano fuori uno
-- alla volta e gli volano addosso a ventaglio, "SPICC! SPICC! SPICC!" (il cerchio arancione e' l'avviso).
-- Poi dalla buccia si alza l'ultimo spicchio, enorme: "L'ULTIMO E' IL PIU' GROSSO!", e gli piomba sopra
-- con una spruzzata di succo appiccicoso che rallenta: "SPRUZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local PULP = Color3.fromRGB(255, 190, 90)
	local JUICE = Color3.fromRGB(255, 200, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or ORANGE
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 15))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local M = S.ground(P - d * 4)
				local L = 3.2
				S.warn(P, 3.5, 1.3, c)
				S.say(u.model, "UN MANDARINO? NO: IL MANDARINO!", c, 0.9)
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.4, 2.6) * sz, color = c, life = L })
				S.fly(ball, G.pos(u) + UP * 2, M + UP * 1.2 * sz, 0.4, 5)
				local petals = {}
				for i = 1, 4 do
					petals[i] = S.part({ size = Vector3.new(1.8, 0.2, 1.8) * sz, color = c, life = L, transp = 1 })
				end
				local function openPeel(a)
					for i = 1, 4 do
						local ang = i * math.pi / 2
						local o = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local hinge = M + o * 0.9 * sz + UP * 0.1
						petals[i].CFrame = CFrame.lookAt(hinge, hinge + o) * CFrame.Angles(math.rad(90) * (1 - a), 0, 0) * CFrame.new(0, 0, -0.9 * sz)
					end
				end
				G.after(0.4, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", M + UP * 4, { tx = "TUNF!", c = c, size = 0.8 })
					S.remove(ball)
					for i = 1, 4 do
						petals[i].Transparency = 0
					end
					openPeel(0)
					S.anim(0.25, function(a)
						openPeel(S.ease.back(a))
					end)
					S.say(M + UP * 3, "SBUCCIA!", c, 0.5)
				end, "mandarino buccia")
				-- gli spicchi a ventaglio
				local side = Vector3.new(-d.Z, 0, d.X)
				for i = 1, 5 do
					G.after(0.7 + i * 0.12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local seg = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 1.4), color = PULP, life = 0.8 })
						local to = P + UP * 1 + side * ((i - 3) * 0.6)
						S.fly(seg, M + UP * 1, to, 0.3, 3, function()
							S.remove(seg)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (4 + i * 0.3), { tx = "SPICC!", c = PULP, size = 0.6 })
							S.hit(u, P, 3.5, 2 * k, { bag = rec, fx = item.fx, knock = 2 })
						end, 3)
					end, "mandarino spicchio")
				end
				-- l'ultimo spicchio, gigante
				G.after(1.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					if e and e.alive then
						P = S.ground(G.pos(e))
					end
					S.say(M + UP * 4, "L'ULTIMO E' IL PIU' GROSSO!", JUICE, 0.8)
					S.warn(P, 4.5, 0.75, c)
					local big = S.part({ shape = "Ball", size = Vector3.new(2.2, 3, 4.5) * sz, color = PULP, life = 1.3 })
					S.fly(big, M + UP * 1.5, P + UP * 1.4, 0.75, 7, function()
						if not (S.alive(rec) and u.alive) then
							S.remove(big)
							return
						end
						S.show("label", P + UP * 5, { tx = "SPRUZZ!", c = JUICE, size = 1.3 })
						S.show("props", P + UP, { c = c, n = 10, mode = "ball" })
						S.show("smoke", P, { c = JUICE, n = 6, r = 3 })
						S.fx("pop", { c = JUICE, pos = P + UP, r = 4.5 })
						S.hit(u, P, 4.5, 9 * k, { bag = rec, fx = item.fx, knock = 20, up = 5, slow = 2 })
						S.fade(big, 0.3)
					end, 1)
				end, "mandarino spicchione")
				G.after(2.8, function()
					for i = 1, 4 do
						S.fade(petals[i], 0.4)
					end
				end, "mandarino fine")
			end, "mandarino")
		end,
	}
end
