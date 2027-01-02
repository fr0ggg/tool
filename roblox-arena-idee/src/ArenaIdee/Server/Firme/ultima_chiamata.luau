-- ULTIMA CHIAMATA (stella P, build): l'altoparlante che stordisce a ogni annuncio resta. In piu' accanto a
-- te sale su un palo una TROMBA da aeroporto e sopra il nemico si apre un fumetto: "DIN DON! IL PASSEGGERO
-- QUI SOTTO E' ATTESO AL GATE!". Dalla tromba partono anelli di suono AL CONTRARIO, che si stringono attorno
-- a lui e lo tirano verso il gate. Poi la tromba si gonfia, "DIN... DON..." (i cerchi davanti avvisano), e
-- "DAAAN!": un'ondata a ventaglio lo spara dall'altra parte della sala.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(205, 210, 220)
	local BLUE = Color3.fromRGB(40, 90, 210)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			local L = 3.8
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(G.pos(u) + side * 4)
				local aim = G.flatDir(A, P)
				local st = { y = -8, puff = 1 }
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.5, 0.5), color = cG, mat = "Metal", life = L })
				local box = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = cB, life = L })
				local horn1 = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.6, 1.6), color = cG, life = L })
				local horn2 = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = cG, life = L })
				local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.6, 2.6), color = cB, neon = true, life = L })
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = c, neon = true, transp = 1, life = L })
				end
				S.loop(function(dt, t)
					if not (pole.Parent and S.alive(rec)) then
						return false
					end
					local top = A + UP * (8 + st.y)
					pole.CFrame = CFrame.new(top - UP * 4) * CFrame.Angles(0, 0, math.pi / 2)
					local f = S.face(top, aim)
					box.CFrame = f
					local p = st.puff
					horn1.Size = Vector3.new(1.2, 1.6 * p, 1.6 * p)
					horn2.Size = Vector3.new(0.6, 3 * p, 3 * p)
					mouth.Size = Vector3.new(0.1, 2.6 * p, 2.6 * p)
					horn1.CFrame = f * CFrame.new(0, 0, -1.3) * CFrame.Angles(0, math.pi / 2, 0)
					horn2.CFrame = f * CFrame.new(0, 0, -2.1) * CFrame.Angles(0, math.pi / 2, 0)
					mouth.CFrame = f * CFrame.new(0, 0, -2.45) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.y = -8 + 8 * S.ease.back(a)
				end)
				S.show("bubble", P + UP * 6, { tx = "DIN DON! IL PASSEGGERO QUI SOTTO E' ATTESO AL GATE!", c = cB })
				S.warn(P, 5, 0.9, c)
				-- anelli al contrario: dal nemico verso la tromba, sempre piu' stretti; chi c'e' dentro viene tirato
				G.after(0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local mouthPos = A + UP * 8 + aim * 2.5
					for i = 1, 3 do
						local rg = rings[i]
						G.after((i - 1) * 0.25, function()
							rg.Transparency = 0.3
							S.anim(0.6, function(a)
								if not rg.Parent then
									return
								end
								local pos = (P + UP * 3):Lerp(mouthPos, a)
								local r = 10 * (1 - a) + 1.5
								rg.Size = Vector3.new(0.15, r, r)
								rg.CFrame = S.face(pos, aim) * CFrame.Angles(0, math.pi / 2, 0)
							end, function()
								rg.Transparency = 1
							end)
						end, "chiamata anello")
					end
					S.anim(0.9, function(a, dt)
						if math.floor(a * 6) ~= math.floor((a - dt / 0.9) * 6) then
							local list = S.targets(u.team, P, 5.5)
							for j = 1, #list do
								G.knock(list[j].u, G.flatDir(G.pos(list[j].u), A) * 14)
							end
						end
					end)
				end, "chiamata anelli")
				S.seq({
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", A + UP * 11, { tx = "DIN...", c = cB, size = 0.8 })
						S.anim(0.9, function(a)
							st.puff = 1 + 0.8 * a + math.sin(a * 20) * 0.05
						end)
						for i = 1, 3 do
							S.warn(A + aim * (5 + (i - 1) * 6), 3 + i, 0.95, Color3.fromRGB(255, 70, 50))
						end
					end },
					{ 1.9, function()
						S.show("label", A + UP * 12, { tx = "DON...", c = cB, size = 0.95 })
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.puff = 1.8 - 0.8 * a
						end)
						S.show("label", A + aim * 10 + UP * 7, { tx = "DAAAN!", c = c, size = 1.5 })
						S.fx("cone", { c = c, dir = aim, from = A + UP * 2, range = 20 })
						S.show("ring", A + aim * 8, { c = c, r = 8, n = 3 })
						S.cone(u, A, aim, 20, 50, 11 * k, { knock = 42, up = 10, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						for _, p in ipairs({ pole, box, horn1, horn2, mouth }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "ultima chiamata")
		end,
	}
end
