-- CESPUGLIO DI PEPERONCINI (stella P, uproot): strappi la pianta e la scagli come sempre. In piu' accanto
-- al nemico SPUNTA un secondo cespuglio coi peperoncini ancora acerbi, che maturano a vista come un
-- semaforo: "VERDE...", "GIALLO...", "ROSSO!" (intanto il cerchio a terra avvisa e la pianta trema sempre
-- di piu'). Appena sono tutti rossi il cespuglio fa "FRRR!", i peperoncini si staccano, fanno una piroetta
-- in aria e gli piovono addosso a punta in giu': "SCOTTA!". La pianta, spoglia: "TUTTO ESAURITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 150, 60)
	local STAGES = {
		{ Color3.fromRGB(90, 190, 70), "VERDE..." },
		{ Color3.fromRGB(250, 210, 40), "GIALLO..." },
		{ Color3.fromRGB(225, 35, 30), "ROSSO!" },
	}
	local N = 5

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
			local cL = item.colors[1] or LEAF
			local cR = item.colors[2] or STAGES[3][1]
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 40))
			G.after(0.25, function()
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
				local B = S.ground(P + side * 4.5)
				local L = 3.4
				local leaves, peps = {}, {}
				for i = 1, 3 do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cL, mat = "Grass", life = L })
				end
				for i = 1, N do
					peps[i] = S.part({ size = Vector3.new(0.6, 1.7, 0.6), color = STAGES[1][1], life = L })
				end
				local st = { rise = 0, shake = 0, col = STAGES[1][1], free = false }
				S.loop(function(dt, t)
					if not leaves[1].Parent then
						return false
					end
					local wob = math.sin(t * 25) * st.shake
					local base = CFrame.new(B + UP * (2.2 - 4.5 * (1 - st.rise))) * CFrame.Angles(wob, 0, wob * 0.7)
					leaves[1].CFrame = base
					leaves[2].CFrame = base * CFrame.new(1.4, 0.9, 0.4)
					leaves[3].CFrame = base * CFrame.new(-1.3, 1, -0.3)
					if not st.free then
						for i = 1, N do
							local a = i * 2 * math.pi / N
							peps[i].CFrame = base * CFrame.new(math.cos(a) * 1.9, -0.3 + (i % 2) * 0.9, math.sin(a) * 1.9) * CFrame.Angles(0, 0, wob * 2)
							peps[i].Color = st.col
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("uproot", { pos = B, r = 3 })
				S.say(B + UP * 6, "SPUNTO!", cL, 0.4)
				S.warn(P, 4, 1.55, c)
				for s = 1, 3 do
					S.seq({ { 0.35 + (s - 1) * 0.42, function()
						local from = st.col
						S.anim(0.3, function(a)
							st.col = from:Lerp(STAGES[s][1], a)
						end)
						st.shake = 0.04 * s
						S.say(B + UP * (6 + s * 0.4), STAGES[s][2], STAGES[s][1], 0.4)
					end } })
				end
				S.seq({
					{ 1.4, function()
						st.col = cR
						S.show("label", B + UP * 7, { tx = "FRRR!", c = cR, size = 0.9 })
						st.shake = 0.2
					end },
					{ 1.55, function()
						if not S.alive(rec) then
							return
						end
						st.free = true
						st.shake = 0
						for i = 1, N do
							local p = peps[i]
							local a = i * 2 * math.pi / N
							local to = P + Vector3.new(math.cos(a) * 1.8, 0.8, math.sin(a) * 1.8)
							S.fly(p, p.Position, to, 0.45, 7, nil, 2)
						end
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SCOTTA!", c = cR, size = 1.2 })
						S.fx("blast", { c = c, pos = P, r = 4 })
						S.hit(u, P, 4, 10 * k, { knock = 10, up = 10, fx = item.fx, bag = rec })
						for i = 1, N do
							S.fade(peps[i], 0.4)
						end
					end },
					{ 2.45, function()
						S.say(B + UP * 5, "TUTTO ESAURITO!", cL, 0.6)
						S.anim(0.6, function(a)
							st.rise = 1 - a
						end)
					end },
				})
			end, "cespuglio_di_peperoncini")
		end,
	}
end
