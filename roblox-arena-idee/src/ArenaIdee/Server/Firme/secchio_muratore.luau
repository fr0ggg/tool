-- SECCHIO DA MURATORE (stella Q, throw): la secchiata di malta che rallenta tutti resta. In piu' tra te e il
-- nemico compaiono tre paia di guanti da lavoro arancioni che si passano un secchio pieno a catena: "A TE!",
-- "A TE!", "A TE!". L'ultimo paio dondola il secchio avanti e indietro, "UNO... DUE... TRE!" (il cerchio e'
-- l'avviso), e la malta parte tutta intera come una gelatina grigia che gli piomba addosso: "SPLOF!". Resta
-- una pozza appiccicosa che lo tiene ancora un attimo: "APPICCICA!". I guanti si salutano: "FINE TURNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local BLACK = Color3.fromRGB(35, 35, 38)
	local MORTAR = Color3.fromRGB(140, 140, 135)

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BLACK
				local cM = item.colors[2] or MORTAR
				local c = G.fxColor(item.fx, ORANGE)
				local e = S.enemy(u, 55)
				local P0 = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P0)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local spots, gloves = {}, {}
				for i = 1, 3 do
					spots[i] = (O + d * 3):Lerp(P0 - d * 5, (i - 1) / 2) + UP * 3
					for j = 1, 2 do
						local g = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.7, 0.9), color = ORANGE, mat = "Fabric", life = L })
						g.CFrame = CFrame.new(spots[i] + side * (j * 2 - 3) * 0.9)
						gloves[#gloves + 1] = g
					end
				end
				local body = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cB, life = L })
				local mortar = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = cM, mat = "Sand", life = L })
				local st = { pos = spots[1], carry = false }
				S.loop(function()
					if not body.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, 0, math.pi / 2)
					body.CFrame = cf
					mortar.CFrame = cf * CFrame.new(0.95, 0, 0)
					for j = 5, 6 do
						if not st.carry then
							break
						end
						gloves[j].CFrame = CFrame.new(st.pos + side * (j * 2 - 11) * 1.25)
					end
					return true
				end, L)
				local function hop(a0, b0, t)
					S.anim(t, function(a)
						st.pos = a0:Lerp(b0, a) + UP * (10 * a * (1 - a))
					end)
				end
				local P = P0
				S.say(spots[1], "A TE!", c, 0.4)
				S.seq({
					{ 0.3, function()
						hop(spots[1], spots[2], 0.4)
					end },
					{ 0.7, function()
						S.say(spots[2], "A TE!", c, 0.4)
						hop(spots[2], spots[3], 0.4)
					end },
					{ 1.1, function()
						-- il bersaglio si fissa quando compare il cerchio
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						st.carry = true
						S.say(spots[3], "A TE!", c, 0.3)
						S.warn(P, 3.4, 1.2, c)
						S.anim(0.7, function(a)
							st.pos = spots[3] - d * math.sin(a * math.pi * 3.5) * (0.6 + 1.2 * a) + UP * (0.5 * math.abs(math.sin(a * math.pi * 3.5)))
						end)
					end },
					{ 1.15, function()
						S.say(spots[3] + UP * 2, "UNO...", ORANGE, 0.3)
					end },
					{ 1.45, function()
						S.say(spots[3] + UP * 2, "DUE...", ORANGE, 0.3)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(spots[3] + UP * 2, "TRE!", ORANGE, 0.4)
						mortar.Transparency = 1
						local blob = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.8, 2.4), color = cM, mat = "Sand", life = 1 })
						S.anim(0.45, function(a)
							local w = 1 + math.sin(a * 20) * 0.15
							blob.Size = Vector3.new(2.4 * w, 1.8 / w, 2.4 * w)
							blob.CFrame = CFrame.new(st.pos:Lerp(P + UP * 1.2, a) + UP * (24 * a * (1 - a)))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "SPLOF!", c = cM, size = 1.2 })
							S.fx("poof", { c = cM, pos = P + UP, r = 3 })
							S.hit(u, P, 3.4, 8 * k, { knock = 10, slow = 2.5, fx = item.fx, bag = rec })
							S.fade(blob, 0.15)
							local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 6, 6), color = cM, mat = "Sand", life = 1.4 })
							pool.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
							S.warn(P, 3, 0.6, c)
							G.after(0.6, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.say(P + UP * 4, "APPICCICA!", cM, 0.6)
								S.hit(u, P, 3, 3 * k, { knock = 0, up = 3, slow = 1.5, stun = 0.3, fx = item.fx, bag = rec })
								S.fade(pool, 0.6)
							end, "secchio_muratore")
						end)
					end },
					{ 3.0, function()
						S.say(spots[2], "FINE TURNO!", c, 0.6)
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
