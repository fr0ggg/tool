-- CARROPONTE (stella N, strike): il gancio molla le sue tre casse pesantissime come sempre. In piu' sopra
-- il nemico si monta un carroponte giallo a cavalletto: il carrello corre sulla trave "VRRR...", il gancio
-- scende (il cerchio e' l'avviso) e "PER LA COLLOTTOLA!" lo solleva per la collottola. Sotto di lui cala una
-- cassa aperta con scritto FRAGILE, il gancio molla la presa, lui ci cade dentro e il coperchio si chiude
-- di colpo: "SPEDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 30)
	local STEEL = Color3.fromRGB(140, 145, 155)
	local WOOD = Color3.fromRGB(180, 130, 80)
	local H = 13

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cS = item.colors[2] or STEEL
			local c = G.fxColor(item.fx, cY)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local f = S.face(P, side)
				for i = -1, 1, 2 do
					S.part({ size = Vector3.new(0.8, H, 0.8), color = cY, mat = "Metal", life = L, cf = f * CFrame.new(0, H / 2, i * 7) })
				end
				S.part({ size = Vector3.new(1.2, 1.2, 15), color = cY, mat = "Metal", life = L, cf = f * CFrame.new(0, H, 0) })
				local trolley = S.part({ size = Vector3.new(2, 1, 2), color = cS, mat = "Metal", life = L })
				local cable = S.part({ size = Vector3.new(0.15, 1, 0.15), color = Color3.fromRGB(40, 40, 45), life = L })
				local hook = S.part({ size = Vector3.new(1.2, 0.5, 0.4), color = cS, mat = "Metal", life = L })
				local hookTip = S.part({ size = Vector3.new(0.4, 1.2, 0.4), color = cS, mat = "Metal", life = L })
				local st = { z = -6.5, drop = 1.5 }
				S.loop(function()
					if not hook.Parent then
						return false
					end
					local top = f * CFrame.new(0, H - 1, st.z)
					trolley.CFrame = top
					cable.Size = Vector3.new(0.15, st.drop, 0.15)
					cable.CFrame = top * CFrame.new(0, -st.drop / 2, 0)
					hook.CFrame = top * CFrame.new(0, -st.drop - 0.2, 0)
					hookTip.CFrame = top * CFrame.new(0.4, -st.drop - 0.6, 0)
					return true
				end, L)
				S.say(trolley, "VRRR...", cS, 0.6)
				S.warn(P, 3, 1.1, c)
				S.anim(0.5, function(a)
					st.z = -6.5 + 6.5 * S.ease.inOut(a)
				end, function()
					S.anim(0.55, function(a)
						st.drop = 1.5 + (H - 5.5) * S.ease.out(a)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PER LA COLLOTTOLA!", c = cY, size = 1.1 })
						S.hit(u, P, 3, 3 * k, { knock = 0, stun = 1.6, up = 10, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.drop = (H - 4) - 4 * a
						end)
					end)
				end)
				-- la cassa aperta che cala sotto di lui
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 2.6, 0.9, cY)
					local walls = {}
					local offs = { { 0, 1.6 }, { 0, -1.6 }, { 1.6, 0 }, { -1.6, 0 } }
					for i = 1, 4 do
						local sz = (offs[i][1] == 0) and Vector3.new(3.4, 2.4, 0.2) or Vector3.new(0.2, 2.4, 3.4)
						walls[i] = S.part({ size = sz, color = WOOD, mat = "Wood", life = 2.1 })
					end
					local lid = S.part({ size = Vector3.new(3.6, 0.3, 3.6), color = WOOD, mat = "Wood", life = 2.1 })
					S.say(walls[1], "FRAGILE", Color3.fromRGB(220, 40, 40), 1.6)
					local base = S.face(P, d)
					S.anim(0.4, function(a)
						local y = 1.2 + 6 * (1 - S.ease.bounce(a))
						for i = 1, 4 do
							walls[i].CFrame = base * CFrame.new(offs[i][1], y, offs[i][2])
						end
						lid.CFrame = base * CFrame.new(0, y + 1.2, 1.7) * CFrame.Angles(-1.4, 0, 0) * CFrame.new(0, 0, -1.8)
					end)
					G.after(0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(hook, "MOLLA!", cS, 0.5)
						S.anim(0.2, function(a)
							lid.CFrame = base * CFrame.new(0, 2.4, 1.7) * CFrame.Angles(-1.4 * (1 - a), 0, 0) * CFrame.new(0, 0, -1.7)
						end, function()
							S.show("label", P + UP * 5, { tx = "SPEDITO!", c = cY, size = 1.3 })
							S.fx("thud", { pos = P, r = 3 })
							S.hit(u, P, 2.8, 7 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
							G.after(0.5, function()
								for i = 1, 4 do
									if walls[i].Parent then
										S.fade(walls[i], 0.4)
									end
								end
								if lid.Parent then
									S.fade(lid, 0.4)
								end
							end, "carroponte via")
						end)
					end, "carroponte coperchio")
				end, "carroponte cassa")
			end, "carroponte mira")
		end,
	}
end
