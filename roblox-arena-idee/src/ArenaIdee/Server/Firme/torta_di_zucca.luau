-- TORTA DI ZUCCA (stella R, throw): la torta in faccia che rallenta e confonde resta. In piu' accanto a te si
-- posa una torta di zucca intera, appena sfornata e gia' tiepida, con il ciuffo di panna. Ne esce un nastro
-- di PROFUMINO alla cannella che serpeggia fino al nemico (il cerchio e' l'avviso) e lo solleva per il naso:
-- "MMMH... CHE PROFUMO!", lui galleggia incantato tra i cuoricini. Intanto la torta vola sopra di lui, si
-- capovolge e gli scende in testa: "TORTA CAPPELLO!", e lui resta impiastricciato, lento e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUMPKIN = Color3.fromRGB(225, 120, 40)
	local CRUST = Color3.fromRGB(215, 165, 100)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local SCENT = Color3.fromRGB(255, 200, 140)
	local NW = 7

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or PUMPKIN
				local cC = item.colors[2] or CRUST
				local cW = item.colors[3] or CREAM
				local c = G.fxColor(item.fx, SCENT)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local crust = S.part({ shape = "Cylinder", size = Vector3.new(1, 5, 5), color = cC, mat = "Sand", life = L })
				local fill = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.2, 4.2), color = cP, life = L })
				local dollop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 1.4), color = cW, life = L })
				local wisps = {}
				for i = 1, NW do
					wisps[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 1, life = L })
				end
				-- at = centro della torta, flip = capovolta (0..1), reach = quanto e' arrivato il profumo
				local A = O + side * 4 + UP * 1
				local st = { at = A, flip = 0, reach = 0, scent = true }
				S.loop(function(dt, t)
					if not crust.Parent then
						return false
					end
					local cf = CFrame.new(st.at) * CFrame.Angles(math.pi * st.flip, 0, 0)
					crust.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					fill.CFrame = cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					dollop.CFrame = cf * CFrame.new(0, 0.9, 0)
					local tgt = P + UP * 3.5
					for i = 1, NW do
						local f = (i / NW) * st.reach
						local p = A:Lerp(tgt, f) + side * math.sin(f * 10 + t * 5) * 0.9 + UP * (1.5 + math.sin(f * math.pi) * 3)
						wisps[i].Transparency = (st.scent and st.reach > 0.01) and (0.45 + 0.2 * math.sin(t * 8 + i)) or 1
						wisps[i].CFrame = CFrame.new(p)
					end
					return S.alive(rec)
				end, L)
				S.say(A + UP * 4, "APPENA SFORNATA!", cP, 0.7)
				S.warn(P, 3.6, 0.85, c)
				S.anim(0.7, function(a)
					st.reach = S.ease.out(a)
				end)
				S.seq({
					{ 0.85, function()
						S.say(P + UP * 7, "MMMH... CHE PROFUMO!", c, 0.9)
						S.show("glyphs", P + UP * 5, { tx = "♥", c = Color3.fromRGB(255, 120, 170), n = 6, mode = "orbit", r = 2 })
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "lift", 1.1, 1, u)
						end
						S.warn(P, 4, 1.0, c)
						local from = st.at
						S.anim(0.65, function(a)
							st.at = from:Lerp(P + UP * 11, a) + UP * 4 * math.sin(a * math.pi)
							st.flip = S.ease.inOut(a)
						end)
					end },
					{ 1.6, function()
						st.scent = false
						local from = st.at
						S.anim(0.25, function(a)
							st.at = from:Lerp(P + UP * 3, a * a)
						end)
					end },
					{ 1.85, function()
						S.shake(P, 0.6)
						S.show("label", P + UP * 7, { tx = "TORTA CAPPELLO!", c = cP, size = 1.2 })
						S.show("props", P + UP * 2, { c = cP, c2 = cW, n = 8, mode = "ball" })
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 4, 9 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.4, 1, u)
						end
					end },
					{ 2.8, function()
						for _, p in ipairs({ crust, fill, dollop }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "torta_di_zucca")
		end,
	}
end
