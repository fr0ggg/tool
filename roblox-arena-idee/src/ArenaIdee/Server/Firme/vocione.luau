-- VOCIONE (stella O, strike): il rimbombo che spazza via chi hai davanti resta. In piu' fai il
-- VENTRILOQUO: accanto al nemico spunta da terra un pupazzetto di pezza minuscolo, con gli occhi a bottone,
-- che apre e chiude la bocca, "ehm ehm...". Si gonfia, spalanca la bocca (il cerchio e' l'avviso) e ne esce
-- il TUO vocione, enorme: "UOOOOH!", che butta via il nemico. Lui si guarda attorno stupito, "...SONO STATO
-- IO?", e ci riprova piu' piccolo ("UOH!", che fa girare la testa). Poi fa l'inchino e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FELT = Color3.fromRGB(240, 120, 60)
	local INK = Color3.fromRGB(30, 30, 40)
	local MOUTH = Color3.fromRGB(150, 30, 50)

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
			local cF = item.colors[2] or FELT
			local cI = item.colors[1] or INK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				local d = S.dir(u)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local Q = S.ground(P + sd * 3.5 - d * 1)
				local L = 3.3
				local body = S.part({ size = Vector3.new(1.6, 1.8, 1.2), color = cF, mat = "Fabric", life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.6, 1.6), color = cF, mat = "Fabric", life = L })
				local jaw = S.part({ size = Vector3.new(1.4, 0.4, 1.2), color = cF, mat = "Fabric", life = L })
				local mouth = S.part({ size = Vector3.new(1.2, 0.2, 1), color = MOUTH, life = L })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cI, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cI, life = L }),
				}
				-- y = quanto e' fuori da terra, open = bocca aperta, puff = guance gonfie, bow = inchino
				local st = { y = -3, open = 0, puff = 0, bow = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local look = G.flatDir(Q, P)
					if look.Magnitude < 0.1 then
						look = -sd
					end
					local F = S.face(Q + UP * (0.9 + st.y), look) * CFrame.Angles(-st.bow, 0, 0)
					body.CFrame = F
					local s = 1 + st.puff * 0.45
					head.Size = Vector3.new(1.8, 1.6, 1.6) * s
					local H = F * CFrame.new(0, 1.7 + st.puff * 0.3, 0) * CFrame.Angles(st.open * 0.35, 0, 0)
					head.CFrame = H
					eyes[1].CFrame = H * CFrame.new(-0.4 * s, 0.3 * s, -0.75 * s)
					eyes[2].CFrame = H * CFrame.new(0.4 * s, 0.3 * s, -0.75 * s)
					local J = F * CFrame.new(0, 0.95, -0.1) * CFrame.Angles(-st.open * 0.7, 0, 0) * CFrame.new(0, 0, -0.4)
					jaw.CFrame = J
					mouth.CFrame = J * CFrame.new(0, 0.25, 0)
					return S.alive(rec)
				end, L)
				S.say(u.model, "(psst...)", Color3.new(1, 1, 1), 0.4)
				S.anim(0.3, function(a)
					st.y = -3 * (1 - S.ease.back(a))
				end)
				local function clack(n, t)
					S.anim(t, function(a)
						st.open = math.abs(math.sin(a * math.pi * n)) * 0.6
					end)
				end
				S.seq({
					{ 0.3, function()
						S.say(head, "ehm ehm...", cF, 0.5)
						clack(3, 0.45)
						S.warn(P, 4.5, 0.85, c)
					end },
					{ 0.75, function()
						S.anim(0.35, function(a)
							st.puff = S.ease.out(a)
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.open = 1.4
						st.puff = 0.3
						S.show("label", P + UP * 7, { tx = "UOOOOH!", c = cI, size = 1.6 })
						S.show("ring", Q + UP * 2, { c = c, r = 6 })
						S.shake(P, 0.8)
						S.hit(u, P, 4.5, 8 * k, { knock = 22, up = 6, stun = 0.4, fx = item.fx, bag = rec })
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
					end },
					{ 1.55, function()
						st.open = 0
						st.puff = 0
						S.say(head, "...SONO STATO IO?", cF, 0.6)
						S.warn(P, 5, 0.65, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						clack(1, 0.3)
						S.show("label", P + UP * 5, { tx = "UOH!", c = cI, size = 0.9 })
						local _, list = S.hit(u, P, 5, 4 * k, { knock = 8, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
					end },
					{ 2.6, function()
						S.anim(0.3, function(a)
							st.bow = 0.8 * math.sin(a * math.pi)
						end, function()
							S.anim(0.3, function(a)
								st.y = -3 * a
							end)
						end)
					end },
				})
			end, "vocione pupazzo")
		end,
	}
end
