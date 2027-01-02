-- AQUILONE NEL TEMPORALE (stella O, strike): i fulmini che inseguono i nemici cadono come sempre. In piu'
-- arriva l'aquilone piu' strano della fiera: e' una NUVOLETTA DI TEMPORALE con gli occhioni, legata a un
-- filo, con una coda di cinque fiocchi. Si mette sopra il nemico, "MI CARICO!", e i fiocchi si accendono
-- uno a uno dal primo all'ultimo (il cerchio e' l'avviso). Quando la coda e' tutta gialla, "ZAC!", la
-- scossa scende lungo la coda e sopra la testa del nemico si accende una LAMPADINA gigante: "CHE IDEA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(120, 125, 150)
	local VOLT = Color3.fromRGB(255, 235, 70)
	local INK = Color3.fromRGB(25, 25, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(230, 60, 60)
			local c = G.fxColor(item.fx, VOLT)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local face = G.flatDir(P, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local L = 3
				local PO = { Vector3.new(0, 0, 0), Vector3.new(-1.8, -0.4, 0), Vector3.new(1.8, -0.4, 0) }
				local PS = { 3.4, 2.4, 2.4 }
				local puffs = {}
				for i = 1, 3 do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(PS[i], PS[i], PS[i]), color = CLOUD, life = L })
				end
				local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.3), color = INK, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.3), color = INK, life = L }) }
				local cord = S.part({ size = Vector3.new(0.08, 0.08, 1), color = Color3.fromRGB(240, 240, 240), life = L })
				local bows = {}
				for i = 1, 5 do
					bows[i] = S.part({ size = Vector3.new(0.9, 0.4, 0.2), color = cA, life = L })
				end
				local glass = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.8, 2.4), color = Color3.fromRGB(255, 255, 230), transp = 1, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = Color3.fromRGB(160, 160, 170), mat = "Metal", transp = 1, life = L })
				-- pos = dove sta la nuvola, tail = quanto scende la coda (0..1)
				local st = { pos = G.pos(u) + UP * 4, tail = 0.3 }
				S.loop(function(dt, t)
					if not puffs[1].Parent then
						return false
					end
					local C = CFrame.lookAt(st.pos, st.pos + face) * CFrame.Angles(0, 0, math.sin(t * 3) * 0.12)
					for i = 1, 3 do
						puffs[i].CFrame = C * CFrame.new(PO[i] + Vector3.new(0, math.sin(t * 4 + i) * 0.1, 0))
					end
					eyes[1].CFrame = C * CFrame.new(-0.6, 0.3, -1.6)
					eyes[2].CFrame = C * CFrame.new(0.6, 0.3, -1.6)
					local hand = G.pos(u) + UP * 2
					if u.alive then
						cord.Size = Vector3.new(0.08, 0.08, (st.pos - hand).Magnitude)
						cord.CFrame = CFrame.lookAt((st.pos + hand) / 2, st.pos)
					end
					local drop = (st.pos.Y - P.Y - 1.6) / 5
					for i = 1, 5 do
						local q = st.pos + UP * (-1.6 - i * drop * st.tail) + Vector3.new(math.sin(t * 5 + i) * 0.5, 0, math.cos(t * 4 + i) * 0.3)
						bows[i].CFrame = CFrame.new(q) * CFrame.Angles(0, t * 2 + i, 0)
					end
					return true
				end, L)
				local from = st.pos
				S.anim(0.45, function(a)
					st.pos = from:Lerp(P + UP * 11, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
				end, function()
					S.say(puffs[1], "MI CARICO!", VOLT, 0.6)
				end)
				for i = 1, 5 do
					G.after(0.5 + (i - 1) * 0.2, function()
						if bows[i].Parent then
							bows[i].Color = c
							bows[i].Material = Enum.Material.Neon
							st.tail = 0.3 + i * 0.14
							S.show("sparkle", bows[i].Position, { c = c, n = 3 })
						end
					end, "aquilone fiocco")
				end
				S.seq({
					{ 1.0, function()
						if S.alive(rec) then
							S.warn(P, 3.6, 0.75, c)
						end
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("bolt", { big = true, c = c, from = st.pos, to = P + UP * 0.5 })
						glass.Transparency = 0.15
						glass.Material = Enum.Material.Neon
						glass.CFrame = CFrame.new(P + UP * 6.5)
						cap.Transparency = 0
						cap.CFrame = CFrame.new(P + UP * 4.9) * CFrame.Angles(0, 0, math.pi / 2)
						S.show("label", P + UP * 9.5, { tx = "CHE IDEA!", c = c, size = 1.3 })
						S.show("flash", P, { c = VOLT, r = 10 })
						S.hit(u, P, 3.6, 10 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						S.say(puffs[1], "HI HI!", VOLT, 0.4)
						local f2 = st.pos
						S.anim(0.5, function(a)
							st.pos = f2 + UP * (8 * a) + face * (math.sin(a * math.pi * 2) * 3)
						end)
					end },
					{ 2.5, function()
						for _, p in ipairs({ puffs[1], puffs[2], puffs[3], eyes[1], eyes[2], cord, glass, cap }) do
							S.fade(p, 0.4)
						end
						for i = 1, 5 do
							S.fade(bows[i], 0.4)
						end
					end },
				})
			end, "aquilone_temporale")
		end,
	}
end
