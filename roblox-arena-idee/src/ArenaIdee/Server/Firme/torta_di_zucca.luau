-- TORTA DI ZUCCA (stella R, throw): la torta in faccia che rallenta e confonde resta. In piu' accanto a te si
-- posa una torta di zucca intera, appena sfornata e gia' tiepida, con il ciuffo di panna. Ne esce un nastro
-- di PROFUMINO alla cannella che serpeggia fino al nemico (il cerchio e' l'avviso) e lo solleva per il naso:
-- "MMMH... CHE PROFUMO!", lui galleggia incantato tra i cuoricini. Intanto la torta gli scivola sotto e diventa
-- enorme, morbida come un TRAMPOLINO: quando il profumo lo molla lui ci cade sopra, "BOING!", rimbalza in
-- alto e ricade ancora, "BOING BOING!", finche' scende tutto confuso e lento con la testa che gira.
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
				-- at = centro della torta, big = ingrandita, sq = schiacciata dal rimbalzo, reach = quanto e' arrivato il profumo
				local A = O + side * 4 + UP * 1
				local st = { at = A, big = 1, sq = 0, reach = 0, scent = true }
				S.loop(function(dt, t)
					if not crust.Parent then
						return false
					end
					local b, h = st.big, 1 - 0.6 * st.sq
					local cf = CFrame.new(st.at)
					crust.Size = Vector3.new(1 * h, 5 * b, 5 * b)
					crust.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					fill.Size = Vector3.new(0.4 * h, 4.2 * b, 4.2 * b)
					fill.CFrame = cf * CFrame.new(0, 0.4 * h, 0) * CFrame.Angles(0, 0, math.pi / 2)
					dollop.Size = Vector3.new(1.4, 1.1 * h, 1.4) * math.sqrt(b)
					dollop.CFrame = cf * CFrame.new(1.2 * b, 0.9 * h * math.sqrt(b), 0)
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
				-- un rimbalzo sul trampolino: la torta si schiaccia e chi c'e' sopra vola su
				local function bounce(txt, dmg, up, last)
					S.anim(0.25, function(a)
						st.sq = math.sin(a * math.pi)
					end)
					S.show("label", P + UP * 7, { tx = txt, c = cP, size = last and 1.3 or 1 })
					S.show("ring", P + UP * 0.5, { c = cW, n = 2, r = 6 })
					if not (u.alive and S.alive(rec)) then
						return
					end
					local _, list = S.hit(u, P, 6, dmg * k, { knock = 2, up = up, slow = last and 2 or nil, fx = item.fx, bag = rec })
					if last then
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.4, 1, u)
						end
						S.show("glyphs", P + UP * 6, { tx = "?", c = cW, n = 4, mode = "orbit", r = 2 })
					end
				end
				S.seq({
					{ 0.85, function()
						S.say(P + UP * 7, "MMMH... CHE PROFUMO!", c, 0.9)
						S.show("glyphs", P + UP * 5, { tx = "♥", c = Color3.fromRGB(255, 120, 170), n = 6, mode = "orbit", r = 2 })
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "lift", 0.7, 1, u)
						end
						S.warn(P, 6, 0.75, c)
						local from = st.at
						S.anim(0.5, function(a)
							st.at = from:Lerp(P + UP * 0.6, a) + UP * 3 * math.sin(a * math.pi)
							st.big = 1 + 1.5 * S.ease.back(a)
						end)
					end },
					{ 1.45, function()
						st.scent = false
						S.say(P + UP * 9, "TRAMPOLINO!", cC, 0.6)
					end },
					{ 1.6, function()
						bounce("BOING!", 5, 30, false)
						S.warn(P, 6, 0.55, c)
					end },
					{ 2.15, function()
						bounce("BOING BOING!", 6, 22, true)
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
