-- SPECCHIO INFESTATO (stella L, summon): le due copie di te che si prendono i colpi escono come sempre.
-- In piu' accanto al nemico spunta lo specchio con dentro un fantasmino buffo che ALITA sul vetro:
-- "HHHAAA...". Il vetro si appanna e con il ditino ci scrive sopra, lettera per lettera, "B", "U", "!"
-- (intanto a terra si accende la striscia d'avviso). Poi soffia fortissimo: "BUUUH!", una folata di
-- nebbiolina gelata che spinge via e confonde. Un secondo sbuffo, e alla fine pulisce il vetro: "CHE PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOG = Color3.fromRGB(235, 245, 255)
	local BLACK = Color3.fromRGB(25, 25, 35)
	local CLOTH = Color3.fromRGB(240, 120, 150)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cS = item.colors[3] or Color3.fromRGB(150, 210, 255)
			local c = G.fxColor(item.fx, cS)
			local L = 4.6
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local M = S.ground(P - d * 7)
				local ok, mirror = pcall(S.model, item, { height = 5 })
				if not ok or not mirror then
					mirror = S.part({ size = Vector3.new(3, 5, 0.4), color = Color3.fromRGB(200, 205, 215), mat = "Metal" })
				end
				S.remove(mirror, L)
				local face = S.face(M + UP * 2.6, d)
				S.place(mirror, face)
				S.fx("spawn", { c = cS, pos = M, r = 2.5 })
				-- il fantasmino nel vetro: occhioni e bocca a "O"
				local front = face * CFrame.new(0, 0.6, -0.35)
				local eL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.75, 0.2), color = BLACK, life = L, cf = front * CFrame.new(-0.45, 0.4, 0) })
				local eR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.75, 0.2), color = BLACK, life = L, cf = front * CFrame.new(0.45, 0.4, 0) })
				local mouth = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.2), color = BLACK, life = L, cf = front * CFrame.new(0, -0.4, 0) })
				local fog = S.part({ size = Vector3.new(2.6, 3.6, 0.1), color = FOG, transp = 1, life = L, cf = face * CFrame.new(0, 0.2, -0.45) })
				S.say(mirror, "HHHAAA...", FOG, 0.9)
				S.anim(0.6, function(a)
					if fog.Parent then
						fog.Transparency = 1 - a * 0.6
					end
					if mouth.Parent then
						mouth.Size = Vector3.new(0.45, 0.45, 0.2) * (1 + a)
					end
				end)
				local mid = M + d * 4
				S.warn(mid, 3, 1.35, c)
				S.warn(P, 4, 1.35, c)
				local letters = { "B", "U", "!" }
				for i = 1, 3 do
					G.after(0.55 + (i - 1) * 0.3, function()
						if fog.Parent then
							S.show("label", M + UP * 3.4 + Vector3.new(-d.Z, 0, d.X) * (i - 2) * 0.9, { tx = letters[i], c = BLACK, size = 0.7 })
						end
					end, "specchio lettera")
				end
				local function blow(word, range, dmg, opts, big)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(mirror, word, cS, 0.8)
					S.fx("cone", { c = FOG, dir = d, from = M + UP * 2, range = range })
					S.show("smoke", M + d * (range * 0.5) + UP * 1.5, { c = FOG, n = big and 10 or 6 })
					S.fx("cloud", { c = FOG, pos = P, r = big and 4 or 3, time = 0.8 })
					S.cone(u, M, d, range, 50, dmg * k, opts)
				end
				S.seq({
					{ 1.6, function()
						blow("BUUUH!", 11, 6, { knock = 20, slow = 1.2, fx = item.fx, bag = rec }, true)
						if fog.Parent then
							fog.Transparency = 0.85
						end
					end },
					{ 2.0, function()
						if S.alive(rec) then
							S.say(mirror, "ANCORA!", cS, 0.6)
							S.warn(P, 4, 0.7, c)
							S.warn(mid, 3, 0.7, c)
						end
					end },
					{ 2.7, function()
						blow("BU-BUH!", 12, 4, { knock = 14, fx = item.fx, bag = rec }, false)
					end },
					{ 3.2, function()
						if not (S.alive(rec) and fog.Parent) then
							return
						end
						local cloth = S.part({ size = Vector3.new(1, 1, 0.2), color = CLOTH, mat = "Fabric", life = 1 })
						S.anim(0.7, function(a)
							if cloth.Parent then
								cloth.CFrame = face * CFrame.new(math.sin(a * math.pi * 3) * 1, 1.4 - a * 2.4, -0.55)
							end
						end)
						S.say(mirror, "CHE PULITO!", cS, 0.8)
					end },
					{ 4.0, function()
						for _, p in ipairs({ eL, eR, mouth, fog }) do
							if p.Parent then
								S.fade(p, 0.3)
							end
						end
						if mirror.Parent then
							S.fx("poof", { c = cS, pos = M + UP * 2, r = 2.5 })
							S.fade(mirror, 0.4)
						end
					end },
				})
			end, "specchio infestato")
		end,
	}
end
