-- EMPANADA (stella S, throw): il fagottino che insegue il nemico fino a centrarlo resta. In piu' arriva
-- un'EMPANADA gigante col bordo a treccina e tre tagli sopra: dai tagli escono sbuffi di vapore tiepido che
-- la sollevano come un cuscino d'aria, "FFFT!", e lei plana inseguendo il nemico. Quando gli e' sopra si
-- ferma (il cerchio e' l'avviso) e i tagli soffiano all'ingiu', "PFF! PFF! PFF!", facendolo saltellare;
-- l'ultimo sbuffo, enorme, "PFFOOOM!", lo spara via e lei vola via contenta: "VOLA, FAGOTTINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 165, 70)
	local DARK = Color3.fromRGB(150, 95, 40)
	local STEAM = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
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
				local c1 = item.colors[1] or GOLD
				local c2 = item.colors[2] or DARK
				local c = G.fxColor(item.fx, c1)
				local e = S.enemy(u, 55)
				local L = 3.9
				local body = S.part({ shape = "Ball", size = Vector3.new(5.4, 1.8, 3.2), color = c1, life = L })
				local bits = {}
				for i = 1, 3 do
					bits[i] = S.part({ size = Vector3.new(0.25, 0.2, 1.2), color = c2, life = L })
				end
				for i = 1, 5 do
					bits[3 + i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 0.8), color = c2, life = L })
				end
				local st = { pos = G.pos(u) + UP * 3, hover = 6, yaw = 0, bob = 1 }
				S.loop(function(dt, tt)
					if not body.Parent then
						return false
					end
					local cf = CFrame.new(st.pos + UP * (st.hover + math.sin(tt * 5) * 0.3 * st.bob)) * CFrame.Angles(0, st.yaw, math.sin(tt * 3) * 0.08)
					body.CFrame = cf
					for i = 1, 3 do
						bits[i].CFrame = cf * CFrame.new(-1.3 + i * 0.65, 0.85, 0) * CFrame.Angles(0, 0.4, 0)
					end
					-- la treccina sul bordo curvo
					for i = 1, 5 do
						local an = (i - 3) * 0.45
						bits[3 + i].CFrame = cf * CFrame.new(math.sin(an) * 2.6, 0, math.cos(an) * 1.6)
					end
					return true
				end, L)
				S.say(body, "FFFT!", c1, 0.6)
				-- planata: insegue il nemico per un secondo, poi si ferma sopra di lui
				local chase = { t = 0 }
				S.loop(function(dt)
					chase.t = chase.t + dt
					if not body.Parent or chase.t > 1.0 then
						return false
					end
					local goal = (e and e.alive) and S.ground(G.pos(e)) or S.ground(spot)
					st.pos = st.pos + (goal - st.pos) * math.min(1, dt * 4.5)
					st.yaw = st.yaw + dt * 3
					if math.floor(chase.t * 6) ~= math.floor((chase.t - dt) * 6) then
						S.show("smoke", st.pos + UP * (st.hover - 1.2), { c = STEAM, n = 2 })
					end
					return true
				end, 1.2)
				local lock
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						lock = S.ground(st.pos)
						st.pos = lock
						S.warn(lock, 3.2, 0.6, c)
						S.anim(0.5, function(a)
							st.hover = 6 - 1.5 * a
						end)
					end },
				})
				local function puff(t0, big)
					G.after(t0, function()
						if not (lock and S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", lock + UP * 1.5, { c = STEAM, n = big and 8 or 3 })
						S.show("label", lock + UP * (big and 7 or 6), { tx = big and "PFFOOOM!" or "PFF!", c = c1, size = big and 1.3 or 0.7 })
						if big then
							S.hit(u, lock, 3.6, 8 * k, { knock = 24, up = 14, fx = item.fx, bag = rec })
							S.anim(0.6, function(a)
								st.hover = 4.5 + 14 * a * a
							end)
							S.say(body, "VOLA, FAGOTTINO!", c1, 0.6)
						else
							S.hit(u, lock, 3.2, 2 * k, { knock = 0, up = 9, fx = item.fx, bag = rec })
							S.anim(0.1, function(a)
								st.hover = 4.5 + 0.8 * math.sin(math.pi * a)
							end)
						end
					end, "empanada sbuffo")
				end
				puff(1.65, false)
				puff(1.9, false)
				puff(2.15, false)
				G.after(2.0, function()
					if lock then
						S.warn(lock, 3.6, 0.6, c)
					end
				end, "empanada avviso")
				puff(2.6, true)
				G.after(3.2, function()
					S.fade(body, 0.4)
					for i = 1, #bits do
						S.fade(bits[i], 0.4)
					end
				end, "empanada fine")
			end, "empanada")
		end,
	}
end
