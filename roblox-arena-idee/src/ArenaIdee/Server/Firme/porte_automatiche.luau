-- PORTE AUTOMATICHE (stella M, trap): la porta che si chiude di colpo resta. In piu' attorno al nemico
-- spunta da terra l'ingresso di un negozio con le porte di vetro aperte: "BENVENUTI!". Il sensore rosso
-- lo cerca col raggio ma non lo vede: "BIP... C'E' QUALCUNO?" e le porte si chiudono su di lui, "SGNACK!",
-- due volte. Poi "ORA TI VEDO!": la griglia sopra la porta si accende arancione e la LAMA D'ARIA CALDA
-- dei negozi lo soffia via: "FUUUH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 220, 240)
	local FRAME = Color3.fromRGB(120, 125, 135)
	local RED = Color3.fromRGB(255, 50, 50)
	local HOT = Color3.fromRGB(255, 150, 50)
	local GREEN = Color3.fromRGB(80, 230, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[2] or FRAME
			local c = G.fxColor(item.fx, RED)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				local look = S.face(P, d)
				local postA = S.part({ size = Vector3.new(0.7, 6.4, 0.9), color = cF, mat = "Metal", life = L })
				local postB = S.part({ size = Vector3.new(0.7, 6.4, 0.9), color = cF, mat = "Metal", life = L })
				local header = S.part({ size = Vector3.new(8.4, 1, 1.2), color = cF, mat = "Metal", life = L })
				local grille = S.part({ size = Vector3.new(7, 0.25, 0.8), color = Color3.fromRGB(70, 70, 75), life = L })
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = RED, neon = true, life = L })
				local beam = S.part({ size = Vector3.new(0.12, 0.12, 6), color = RED, neon = true, transp = 0.3, life = L })
				local doorA = S.part({ size = Vector3.new(3.5, 5.8, 0.3), color = GLASS, mat = "Glass", transp = 0.45, life = L })
				local doorB = S.part({ size = Vector3.new(3.5, 5.8, 0.3), color = GLASS, mat = "Glass", transp = 0.45, life = L })
				local st = { rise = 0, open = 1, scan = true }
				S.loop(function(dt, t)
					if not header.Parent then
						return false
					end
					local base = look * CFrame.new(0, -7 * (1 - st.rise), 0)
					postA.CFrame = base * CFrame.new(3.85, 3.2, 0)
					postB.CFrame = base * CFrame.new(-3.85, 3.2, 0)
					header.CFrame = base * CFrame.new(0, 6.6, 0)
					grille.CFrame = base * CFrame.new(0, 6, 0)
					local ep = base * CFrame.new(0, 6.1, 0.7)
					eye.CFrame = ep
					local x = st.scan and math.sin(t * 5) * 3.5 or 0
					local target = (base * CFrame.new(x, 0, 1.5)).Position
					beam.Size = Vector3.new(0.12, 0.12, (target - ep.Position).Magnitude)
					beam.CFrame = CFrame.lookAt((ep.Position + target) / 2, target)
					local off = 1.75 + 3.3 * st.open
					doorA.CFrame = base * CFrame.new(off, 2.95, 0)
					doorB.CFrame = base * CFrame.new(-off, 2.95, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("build", { c = GLASS, pos = P, r = 4 })
				S.say(header, "BENVENUTI!", GREEN, 0.6)
				S.warn(P, 3, 0.95, c)
				local function slam(dmg, stun, txt)
					S.anim(0.1, function(a)
						st.open = 1 - a
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = txt, c = GLASS, size = 1.3 })
						S.shake(P, 0.4)
						S.hit(u, P, 3, dmg * k, { knock = 0, stun = stun, fx = item.fx, bag = rec })
						G.after(0.2, function()
							S.anim(0.2, function(a)
								st.open = a
							end)
						end, "porte riapri")
					end)
				end
				S.seq({
					{ 0.4, function()
						S.show("bubble", P + UP * 8, { tx = "BIP... C'E' QUALCUNO?", c = RED, dur = 0.8 })
					end },
					{ 0.85, function() slam(6, 0.9, "SGNACK!") end },
					{ 1.0, function() S.warn(P, 3, 0.55, c) end },
					{ 1.5, function() slam(3, 0.5, "SGNACK!!") end },
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.scan = false
						eye.Color = GREEN
						beam.Color = GREEN
						grille.Color = HOT
						grille.Material = Enum.Material.Neon
						S.say(header, "ORA TI VEDO!", GREEN, 0.7)
						S.warn(P, 4, 0.7, HOT)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "FUUUH!", c = HOT, size = 1.4 })
						S.fx("cone", { c = HOT, dir = d, from = P - d * 1.5 + UP * 5, range = 10 })
						S.show("smoke", P + UP * 3, { c = HOT, n = 8 })
						S.hit(u, P - d * 2.5, 6.5, 8 * k, { knock = 26, up = 12, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for _, p in ipairs({ postA, postB, header, grille, eye, beam, doorA, doorB }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "porte automatiche")
		end,
	}
end
