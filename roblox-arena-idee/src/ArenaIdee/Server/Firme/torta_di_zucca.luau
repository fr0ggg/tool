-- TORTA DI ZUCCA (stella R, throw): la torta in faccia che rallenta e confonde resta. In piu' vicino al nemico
-- si posa una torta di zucca intera, appena sfornata e tiepida, col ciuffo di panna. Ne esce un nastro di
-- PROFUMINO alla cannella che serpeggia fino a lui (il cerchio e' l'avviso) e lo solleva per il naso: "MMMH...
-- CHE PROFUMO!". Ma la torta fa la preziosa e saltella indietro due volte, "ANCORA UN PO'...", trascinandolo
-- per aria. Alla fine il profumo si spegne, "OPS!", e lui ci casca dentro di faccia: "SPLOF!", tutto
-- appiccicato di ripieno arancione, lento e confuso.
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
			rec.life = 3.9
			rec.expires = G.now() + 3.9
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
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local crust = S.part({ shape = "Cylinder", size = Vector3.new(1, 5, 5), color = cC, mat = "Sand", life = L })
				local fill = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.2, 4.2), color = cP, life = L })
				local dollop = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 1.4), color = cW, life = L })
				local wisps = {}
				for i = 1, NW do
					wisps[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, transp = 1, life = L })
				end
				-- at: centro della torta; big: grandezza; reach: quanto e' arrivato il profumo; hop: saltello
				local st = { at = S.ground(P + side * 6) + UP, big = 1, reach = 0, scent = true, hop = 0 }
				S.loop(function(dt, t)
					if not crust.Parent then
						return false
					end
					local b = st.big
					local cf = CFrame.new(st.at + UP * st.hop)
					crust.Size = Vector3.new(1, 5 * b, 5 * b)
					crust.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					fill.Size = Vector3.new(0.4, 4.2 * b, 4.2 * b)
					fill.CFrame = cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					dollop.CFrame = cf * CFrame.new(1.2 * b, 0.9 + math.sin(t * 6) * 0.1, 0)
					local from = st.at + UP * (1 + st.hop)
					local tgt = ((e and e.alive) and G.pos(e) or P + UP * 3) + UP * 1.5
					for i = 1, NW do
						local f = (i / NW) * st.reach
						local p = from:Lerp(tgt, f) + d * math.sin(f * 10 + t * 5) * 0.8 + UP * math.sin(f * math.pi) * 2
						wisps[i].Transparency = (st.scent and st.reach > 0.01) and (0.45 + 0.2 * math.sin(t * 8 + i)) or 1
						wisps[i].CFrame = CFrame.new(p)
					end
					return S.alive(rec)
				end, L)
				S.say(st.at + UP * 4, "APPENA SFORNATA!", cP, 0.7)
				S.warn(P, 3.6, 0.85, c)
				S.anim(0.7, function(a)
					st.reach = S.ease.out(a)
				end)
				-- la torta saltella indietro e il profumo si trascina dietro il nemico
				local function tease(t0, n)
					S.seq({ { t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = st.at
						local to = S.ground(from + side * 2.5) + UP
						S.say(from + UP * 4, n == 1 and "ANCORA UN PO'..." or "UN ALTRO PO'...", cP, 0.5)
						S.anim(0.35, function(a)
							st.at = from:Lerp(to, a)
							st.hop = math.sin(a * math.pi) * 1.5
						end)
						if e and e.alive then
							S.anim(0.35, function(a, dt)
								if e.alive then
									G.pull(e, side * (7 * dt))
								end
							end)
						end
					end } })
				end
				S.seq({
					{ 0.85, function()
						S.say(P + UP * 7, "MMMH... CHE PROFUMO!", c, 0.9)
						S.show("glyphs", P + UP * 5, { tx = "♥", c = Color3.fromRGB(255, 120, 170), n = 6, mode = "orbit", r = 2 })
						if not (u.alive and S.alive(rec)) then
							return
						end
						local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 10, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "lift", 1.3, 1, u)
						end
					end },
					{ 1.9, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3.5, 0.7, c)
						local from = st.at
						S.anim(0.4, function(a)
							st.at = from:Lerp(P + UP * 0.6, a)
							st.hop = math.sin(a * math.pi) * 2
							st.big = 1 + 0.6 * a
						end)
					end },
					{ 2.4, function()
						st.scent = false
						S.say(P + UP * 7, "OPS!", cW, 0.4)
					end },
					{ 2.6, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLOF!", c = cP, size = 1.4 })
						S.show("props", P + UP, { mode = "ball", c = cP, c2 = cW, n = 10 })
						local _, list = S.hit(u, P, 3.5, 10 * k, { knock = 2, slow = 2, stun = 0.4, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.2, 1, u)
							S.status(list[j].u, "confuse", 1.4, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "?", c = cW, n = 4, mode = "orbit", r = 2 })
					end },
					{ 3.0, function()
						for _, p in ipairs({ crust, fill, dollop }) do
							S.fade(p, 0.4)
						end
					end },
				})
				tease(1.05, 1)
				tease(1.5, 2)
			end, "torta_di_zucca")
		end,
	}
end
