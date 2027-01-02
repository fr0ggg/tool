-- RETE ANTIUCCELLI (stella Q, trap): le reti che impigliano restano. In piu' accanto al nemico spunta il
-- paletto dell'orto col GUFO FINTO di plastica che fa la guardia alle ciliegie. Sta li' immobile, girato
-- dall'altra parte... poi la testa ruota a scatti tutta all'indietro verso il nemico, "CRIC... CRIC...", gli
-- occhi gialli si accendono (il cerchio e' l'avviso) e "UUUH!": una sbattuta d'ali rigide lo spinge via.
-- Poi il gufo salta giu' dal paletto, arriva saltellando sulla sua base tonda e gli piomba addosso: "TONK!".
-- Torna al suo posto e si rimette immobile: "...FINTO, EH?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 150, 70)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local OWL = Color3.fromRGB(140, 95, 60)
	local EYE = Color3.fromRGB(255, 210, 40)
	local BEAK = Color3.fromRGB(255, 160, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cN = item.colors[1] or GREEN
			local cO = item.colors[2] and item.colors[2]:Lerp(OWL, 0.6) or OWL
			local c = G.fxColor(item.fx, EYE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local O = S.ground(P + sd * 4.5)
				local toE = G.flatDir(O, P)
				local L = 3.8
				local H = 3.2
				local net = S.part({ size = Vector3.new(6, 0.1, 6), cf = CFrame.lookAt(P + UP * 0.06, P + UP * 0.06 + d), color = cN, mat = "Fabric", transp = 0.6, life = L })
				local stake = S.part({ size = Vector3.new(0.3, H, 0.3), color = WOOD, mat = "Wood", life = L })
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), color = cN, life = L })
				local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 2, 1.4), color = cO, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.3, 1.3), color = cO, life = L })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.2), color = EYE, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.2), color = EYE, life = L }),
				}
				local beak = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.4, 0.3), color = BEAK, life = L })
				local wings = {
					S.part({ size = Vector3.new(0.2, 1.4, 0.9), color = cO:Lerp(Color3.new(0, 0, 0), 0.25), life = L }),
					S.part({ size = Vector3.new(0.2, 1.4, 0.9), color = cO:Lerp(Color3.new(0, 0, 0), 0.25), life = L }),
				}
				-- pos = dove sta la base, y = altezza, hy = giro della testa, flap = ali, pole = paletto fuori da terra
				local st = { pos = O, y = H, hy = 0, flap = 0, pole = 0 }
				S.loop(function()
					if not body.Parent then
						return false
					end
					local ph = H * st.pole
					stake.Size = Vector3.new(0.3, math.max(0.2, ph), 0.3)
					stake.CFrame = CFrame.new(O + UP * (ph / 2))
					local y = (st.y >= H) and ph or st.y
					local bp = st.pos + UP * y
					local base = CFrame.lookAt(bp, bp - toE)
					disc.CFrame = base * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, 0, math.pi / 2)
					body.CFrame = base * CFrame.new(0, 1.2, 0)
					local hc = base * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, st.hy, 0)
					head.CFrame = hc
					eyes[1].CFrame = hc * CFrame.new(-0.32, 0.1, -0.6)
					eyes[2].CFrame = hc * CFrame.new(0.32, 0.1, -0.6)
					beak.CFrame = hc * CFrame.new(0, -0.2, -0.65) * CFrame.Angles(math.pi, 0, 0)
					for i = 1, 2 do
						local sg = (i == 1) and -1 or 1
						wings[i].CFrame = base * CFrame.new(sg * 0.85, 1.6, 0) * CFrame.Angles(0, 0, sg * st.flap) * CFrame.new(0, -0.5, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pole = S.ease.back(a)
				end)
				local function hop(to, t, h)
					local from = st.pos
					local y0 = st.y
					S.anim(t, function(a)
						st.pos = from:Lerp(to, a)
						st.y = y0 * (1 - a) + math.sin(a * math.pi) * h
					end)
				end
				S.seq({
					{ 0.35, function()
						S.say(body, "FINTO...", cN, 0.5)
					end },
					{ 0.55, function()
						S.warn(P, 3.6, 1.0, c)
						S.say(head, "CRIC... CRIC...", Color3.new(1, 1, 1), 0.6)
						S.anim(0.5, function(a)
							st.hy = math.pi * math.floor(a * 4 + 0.5) / 4
						end)
					end },
					{ 1.1, function()
						for i = 1, 2 do
							eyes[i].Material = Enum.Material.Neon
							eyes[i].Size = Vector3.new(0.6, 0.6, 0.25)
						end
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.flap = 1.3 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 6, { tx = "UUUH!", c = c, size = 1.2 })
						S.fx("cone", { c = cN, dir = toE, from = O + UP * 4, range = 7 })
						S.hit(u, P, 3.6, 5 * k, { knock = 12, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						local Q = e and e.alive ~= false and S.ground(G.pos(e)) or P
						st.Q = Q
						S.warn(Q, 3.4, 0.8, c)
						st.hy = 0
						hop(O:Lerp(Q, 0.4), 0.3, 2)
					end },
					{ 2.2, function()
						S.say(body, "HOP!", BEAK, 0.3)
						hop(O:Lerp(st.Q, 0.75), 0.25, 2)
					end },
					{ 2.45, function()
						hop(st.Q, 0.25, 4)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.Q + UP * 6, { tx = "TONK!", c = BEAK, size = 1.3 })
						S.fx("thud", { pos = st.Q, r = 3 })
						S.hit(u, st.Q, 3.4, 8 * k, { knock = 14, up = 10, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.95, function()
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(O, a)
							st.y = math.sin(a * math.pi) * 4 + H * a
						end)
					end },
					{ 3.4, function()
						S.say(body, "...FINTO, EH?", cN, 0.5)
						for i = 1, 2 do
							eyes[i].Material = Enum.Material.SmoothPlastic
						end
						S.fade(net, 0.3)
					end },
				})
			end, "rete_antiuccelli")
		end,
	}
end
