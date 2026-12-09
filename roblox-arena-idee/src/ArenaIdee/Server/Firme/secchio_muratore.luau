-- SECCHIO DA MURATORE (stella Q, throw): la secchiata di malta che rallenta tutti resta. In piu' tra te e il
-- nemico compaiono tre paia di guanti da lavoro arancioni che si passano un secchio pieno a catena: "A TE!",
-- "A TE!", "A TE!". L'ultimo paio glielo rovescia in testa come un cappello (il cerchio e' l'avviso):
-- "CAPPELLO NUOVO!", e la malta lo rallenta. Due colpetti gentili sul secchio, "DONG!", "DONG!"... "TA-DAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local BLACK = Color3.fromRGB(35, 35, 38)
	local MORTAR = Color3.fromRGB(140, 140, 135)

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
				local cB = item.colors[1] or BLACK
				local cM = item.colors[2] or MORTAR
				local c = G.fxColor(item.fx, ORANGE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local spots, gloves = {}, {}
				for i = 1, 3 do
					spots[i] = (O + d * 3):Lerp(P - d * 2.6, (i - 1) / 2) + UP * 3
					for j = 1, 2 do
						local g = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.9), color = ORANGE, mat = "Fabric", life = L })
						g.CFrame = CFrame.new(spots[i] + side * (j * 2 - 3) * 0.9)
						gloves[#gloves + 1] = g
					end
				end
				local body = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cB, life = L })
				local mortar = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = cM, mat = "Sand", life = L })
				local st = { pos = spots[1], flip = 0 }
				S.loop(function()
					if not body.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * CFrame.Angles(st.flip * math.pi, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
					body.CFrame = cf
					mortar.CFrame = cf * CFrame.new(0.95, 0, 0)
					return true
				end, L)
				local function hop(a0, b0, t, arc)
					S.anim(t, function(a)
						st.pos = a0:Lerp(b0, a) + UP * (arc * 4 * a * (1 - a))
					end)
				end
				-- il bersaglio si fissa quando compare il cerchio (al terzo "A TE!")
				local tg = { P = P, HEAD = P + UP * 5 }
				S.say(spots[1], "A TE!", c, 0.4)
				S.seq({
					{ 0.3, function()
						hop(spots[1], spots[2], 0.45, 2.5)
					end },
					{ 0.75, function()
						S.say(spots[2], "A TE!", c, 0.4)
						hop(spots[2], spots[3], 0.45, 2.5)
					end },
					{ 1.2, function()
						S.say(spots[3], "A TE!", c, 0.4)
						if e and e.alive then
							tg.P = S.ground(G.pos(e))
							tg.HEAD = tg.P + UP * 5
						end
						S.warn(tg.P, 3.2, 0.8, c)
					end },
					{ 1.4, function()
						hop(spots[3], tg.HEAD, 0.6, 3)
						S.anim(0.6, function(a)
							st.flip = a
						end)
						for j = 5, 6 do
							S.fly(gloves[j], gloves[j].Position, tg.HEAD + side * (j * 2 - 11) * 1.5, 0.6, 1)
						end
					end },
					{ 2.0, function()
						G.report("DBG STEP2", tostring(S.alive(rec)) .. tostring(u.alive))
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", tg.P + UP * 8, { tx = "CAPPELLO NUOVO!", c = c, size = 1 })
						S.show("props", tg.HEAD - UP, { mode = "ball", c = cM, n = 8, size = 0.4 })
						G.report("DBG HAT", tostring(e and (G.pos(e) - tg.P).Magnitude) .. " n=" .. tostring(S.hit(u, tg.P, 3.2, 5 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = rec }))))
						S.warn(tg.P, 3, 0.55, c)
					end },
				})
				for n = 1, 2 do
					S.seq({
						{ 2.55 + (n - 1) * 0.55, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", tg.HEAD + UP * 2, { tx = "DONG!", c = ORANGE, size = 0.8 + n * 0.2 })
							S.fx("pulse", { c = c, pos = tg.HEAD, r = 2 })
							S.hit(u, tg.P, 3, 3 * k, { knock = (n == 2) and 18 or 0, up = (n == 2) and 6 or 0, stun = 0.4, fx = item.fx, bag = rec })
							if n == 1 then
								S.warn(tg.P, 3, 0.55, c)
							end
						end },
					})
				end
				S.seq({
					{ 3.3, function()
						S.say(tg.HEAD, "TA-DAA!", c, 0.6)
						hop(tg.HEAD, tg.HEAD + UP * 6 + side * 3, 0.5, 1)
						S.fade(body, 0.5)
						S.fade(mortar, 0.5)
						for j = 1, #gloves do
							S.fade(gloves[j], 0.5)
						end
					end },
				})
			end, "secchio_muratore")
		end,
	}
end
