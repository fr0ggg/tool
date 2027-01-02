-- BORSONE (stella R, throw): il borsone pesantissimo che fa volare via resta. In piu' accanto al nemico ne
-- piomba uno gigante, "TUMP!", cosi' pesante che tutto gli scivola incontro: sassolini, foglie e pure il
-- nemico, trascinato verso di lui passo dopo passo ("PESO TROPPO...", il cerchio e' l'avviso). Quando
-- arriva il borsone si gonfia e lo rimbalza via lontanissimo: "SBOING!", "...C'E' DENTRO DI TUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAP = Color3.fromRGB(30, 30, 32)
	local ZIP = Color3.fromRGB(200, 200, 205)
	local NP = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cG = item.colors[1] or Color3.fromRGB(40, 80, 50)
				local cN = item.colors[2] or STRAP
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 180, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local D = P + side * 5
				local L = 3.3
				local sz = math.clamp(item.size or 1, 0.8, 1.6)
				local body = S.part({ shape = "Cylinder", size = Vector3.new(5 * sz, 2.8 * sz, 2.8 * sz), color = cG, mat = "Fabric", life = L })
				local zip = S.part({ size = Vector3.new(4.4 * sz, 0.2, 0.3), color = ZIP, mat = "Metal", life = L })
				local hA = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = cN, life = L })
				local hB = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = cN, life = L })
				local R0 = 1.4 * sz
				-- y: caduta; sq: schiacciato/gonfio
				local st = { y = 22, sq = 1 }
				S.loop(function()
					if not body.Parent then
						return false
					end
					local cf = CFrame.lookAt(D + UP * (R0 * st.sq + st.y), D + UP * (R0 * st.sq + st.y) + d)
					body.Size = Vector3.new(5 * sz / st.sq, 2.8 * sz * st.sq, 2.8 * sz * st.sq)
					body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					zip.CFrame = cf * CFrame.new(0, R0 * st.sq, 0) * CFrame.Angles(0, math.pi / 2, 0)
					hA.CFrame = cf * CFrame.new(0, R0 * st.sq + 0.4, -0.9)
					hB.CFrame = cf * CFrame.new(0, R0 * st.sq + 0.4, 0.9)
					return S.alive(rec)
				end, L)
				S.warn(D, 3, 0.4, c)
				S.anim(0.4, function(a)
					st.y = 22 * (1 - a * a)
				end, function()
					S.show("label", D + UP * 5, { tx = "TUMP!", c = cG, size = 1 })
					S.shake(D, 0.5)
					S.show("smoke", D, { c = Color3.fromRGB(200, 190, 170), n = 5 })
					S.anim(0.2, function(a)
						st.sq = 1 - 0.3 * math.sin(a * math.pi)
					end)
				end)
				-- sassolini e foglie che scivolano verso il borsone
				for i = 1, NP do
					local a = i / NP * math.pi * 2
					local from = S.ground(D + Vector3.new(math.cos(a), 0, math.sin(a)) * 9) + UP * 0.3
					local bit = S.part({ shape = (i % 2 == 0) and "Ball" or nil, size = Vector3.new(0.6, 0.4, 0.6), color = (i % 2 == 0) and Color3.fromRGB(150, 145, 140) or Color3.fromRGB(110, 170, 70), life = 2, cf = CFrame.new(from) })
					G.after(0.45 + i * 0.05, function()
						S.fly(bit, from, D + UP * 0.4, 0.9, 0.3, function()
							S.remove(bit)
						end)
					end, "borsone")
				end
				S.warn(D, 5, 1.55, c)
				S.seq({
					{ 0.5, function()
						S.show("bubble", D + UP * 4, { tx = "PESO TROPPO...", c = cG })
					end },
					-- trascinato verso il borsone, due strattoni
					{ 0.6, function()
						for j = 0, 2 do
							G.after(j * 0.3, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								local tgt = S.targets(u.team, D, 12)
								for i = 1, #tgt do
									local v = tgt[i].u
									local pull = G.flatDir(G.pos(v), D)
									if v.alive and pull.Magnitude > 0.1 then
										G.knock(v, pull * 16)
									end
								end
							end, "borsone")
						end
					end },
					{ 1.6, function()
						S.anim(0.2, function(a)
							st.sq = 1 + 0.35 * math.sin(a * math.pi)
						end)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", D + UP * 6, { tx = "SBOING!", c = c, size = 1.3 })
						S.show("props", D + UP * 2, { mode = "cube", c = cG, c2 = cN, n = 8, size = 0.5 })
						S.hit(u, D, 5, 13 * k, { knock = 45, up = 14, stun = 0.4, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						S.show("bubble", D + UP * 4, { tx = "...C'E' DENTRO DI TUTTO!", c = cG })
					end },
					{ 2.8, function()
						for _, p in ipairs({ body, zip, hA, hB }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "borsone")
		end,
	}
end
