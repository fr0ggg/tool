-- MARITOZZO (stella K, throw): la brioche piena di panna in faccia resta. In piu' davanti a te si posa un
-- MARITOZZO gigante: il cappello di pan dolce si apre e la panna montata si alza da sola, gonfia come una
-- nuvoletta. Vola sopra il nemico e "PIOVE PANNA!": tre goccioloni, ognuno col suo cerchio. Poi la nuvola si
-- strizza tutta e lascia cadere l'ultimo ciuffo enorme: "SPLAF!". La brioche vuota sospira: "TUTTA FINITA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUN = Color3.fromRGB(215, 160, 90)
	local CREAM = Color3.fromRGB(255, 252, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or BUN
			local cC = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, cB)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local B = S.ground(G.pos(u) + fwd * 4)
			local lo = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 2.4, 2.4) * s, color = cB, mat = "Sand", life = 3.8 })
			local hi = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 2.2, 2.2) * s, color = cB, mat = "Sand", life = 3.8 })
			local puffs = {}
			for i = 1, 3 do
				puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2, 1.6, 2) * s, color = cC, life = 3.8 })
			end
			local st = { open = 0, cpos = B + UP * 2, grow = 0.6 }
			S.loop(function(dt, t)
				if not (S.alive(rec) and lo.Parent) then
					return false
				end
				local base = CFrame.lookAt(B + UP * 1.2 * s, B + UP * 1.2 * s + fwd) * CFrame.Angles(0, math.pi / 2, 0)
				lo.CFrame = base
				hi.CFrame = base * CFrame.new(0, 1.0 * s, -1.1 * s) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 0.6 * s, 1.1 * s)
				for i = 1, 3 do
					local an = i * math.pi * 2 / 3 + t * 1.5
					local q = st.cpos + Vector3.new(math.cos(an) * 1.3, math.sin(t * 4 + i) * 0.2, math.sin(an) * 1.3) * st.grow
					puffs[i].CFrame = CFrame.new(q)
					puffs[i].Size = Vector3.new(2.2, 1.7, 2.2) * s * st.grow
				end
				return true
			end, 3.8)
			S.say(lo, "LIEVE COME UNA NUVOLA!", cB, 0.8)
			S.anim(0.4, function(a)
				st.open = 1.1 * S.ease.back(a)
				st.cpos = B + UP * (2 + 3 * a)
				st.grow = 0.6 + 0.6 * a
			end)
			local e
			local function target()
				if e and e.alive then
					return S.ground(G.pos(e))
				end
				return S.ground(G.pos(u) + fwd * 18)
			end
			-- un gocciolone di panna: cerchio, poi cade dalla nuvola
			local function drop(big)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local T = target()
				local r = big and 4.2 or 2.6
				S.warn(T, r, big and 0.65 or 0.55, c)
				local from = st.cpos
				S.anim(big and 0.35 or 0.3, function(a)
					st.cpos = from:Lerp(T + UP * 8, a)
				end)
				G.after(big and 0.35 or 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local blob = S.part({ shape = "Ball", size = Vector3.new(r, r * 0.8, r), color = cC, life = 0.6 })
					S.fly(blob, st.cpos - UP, T + UP * 0.4, big and 0.3 or 0.25, 0, function()
						S.fade(blob, 0.3)
						if not u.alive then
							return
						end
						S.fx("poof", { c = cC, pos = T + UP * 0.5, r = r })
						if big then
							S.show("label", T + UP * 6, { tx = "SPLAF!", c = cC, size = 1.4 })
							S.hit(u, T, r, 8 * k, { knock = 12, up = 8, slow = 2, fx = item.fx, bag = rec })
						else
							S.show("label", T + UP * 4, { tx = "PLOF!", c = cC, size = 0.8 })
							S.hit(u, T, r, 3 * k, { knock = 2, slow = 1, fx = item.fx, bag = rec })
						end
					end)
				end, "maritozzo goccia")
			end
			S.seq({
				{ 0.3, function()
					e = S.enemy(u, 55)
					local T = target()
					local from = st.cpos
					S.anim(0.5, function(a)
						st.cpos = from:Lerp(T + UP * 8, S.ease.inOut(a))
					end)
				end },
				{ 0.8, function()
					S.say(st.cpos + UP * 2, "PIOVE PANNA!", cC, 0.8)
					drop(false)
				end },
				{ 1.25, function()
					drop(false)
				end },
				{ 1.7, function()
					drop(false)
				end },
				{ 2.2, function()
					S.anim(0.3, function(a)
						st.grow = 1.2 - 0.5 * a
					end)
					drop(true)
				end },
				{ 3.0, function()
					st.open = 0.2
					S.say(lo, "TUTTA FINITA...", cB, 0.7)
					for i = 1, 3 do
						S.fade(puffs[i], 0.3)
					end
				end },
				{ 3.3, function()
					S.fade(lo, 0.4)
					S.fade(hi, 0.4)
				end },
			})
		end,
	}
end
