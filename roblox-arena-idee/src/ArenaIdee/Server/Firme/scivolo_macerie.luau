-- SCIVOLO PER MACERIE (stella Q, strike): la pioggia di calcinacci resta. In piu' accanto al nemico si monta
-- da solo, pezzo dopo pezzo ("TAC! TAC! TAC!"), uno scivolo giallo e nero che scende dall'alto fino a lui.
-- In cima il caschetto del muratore avvisa: "ATTENZIONE, SCENDE!". Giu' per il tubo rotolano tre palle
-- morbide di macerie finte, "TUMB!", e gli rimbalzano addosso (il cerchio e' l'avviso). L'ultima e' enorme:
-- gonfia il tubo pezzo per pezzo mentre scende... e "PLOFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(250, 200, 30)
	local BLACK = Color3.fromRGB(35, 35, 38)
	local SOFT = { Color3.fromRGB(170, 160, 150), Color3.fromRGB(190, 150, 120), Color3.fromRGB(150, 150, 160) }
	local N = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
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
				local cY = item.colors[1] or YELLOW
				local cK = item.colors[2] or BLACK
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 40))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + side * 10 + UP * 12
				local B = P + side * 1.6 + UP * 3
				local axis = (B - A).Unit
				local L = 3.4
				local segs, frac = {}, {}
				local st = { bulge = -1 }
				for i = 1, N do
					local col = cY
					if i % 2 == 0 then
						col = cK
					end
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2, 2), color = col, life = L })
					frac[i] = (i - 0.5) / N
				end
				local hat = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.6), color = cY, life = L })
				hat.CFrame = CFrame.new(A + UP * 1.6)
				S.loop(function()
					if not hat.Parent then
						return false
					end
					for i = 1, N do
						local sg = segs[i]
						local p = A:Lerp(B, frac[i])
						local s = 2 + 1.4 * math.max(0, 1 - math.abs(st.bulge - frac[i]) * 5)
						sg.Size = Vector3.new(sg.Size.X, s, s)
						sg.CFrame = CFrame.lookAt(p, p + axis) * CFrame.Angles(0, math.pi / 2, 0)
					end
					return true
				end, L)
				local segLen = (B - A).Magnitude / N + 0.3
				for i = 1, N do
					S.seq({
						{ (i - 1) * 0.09, function()
							S.anim(0.12, function(a)
								segs[i].Size = Vector3.new(0.1 + (segLen - 0.1) * a, segs[i].Size.Y, segs[i].Size.Z)
							end)
						end },
					})
				end
				S.say(A + UP * 3, "TAC! TAC! TAC!", cK, 0.5)
				S.warn(P, 3.2, 2.1, c)
				local function roll(t0, size, col, dmg, last)
					S.seq({
						{ t0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local b = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = col, mat = "Fabric", life = 1.6 })
							S.anim(0.45, function(a)
								b.CFrame = CFrame.new(A:Lerp(B, a))
								if last then
									st.bulge = a
								end
							end, function()
								st.bulge = -1
								S.fly(b, B, P + UP * (size / 2), 0.15, 0.5, function()
									if not (S.alive(rec) and u.alive) then
										return
									end
									S.show("label", P + UP * (5 + size), { tx = last and "PLOFF!" or "TUMB!", c = col, size = 0.7 + size * 0.15 })
									S.hit(u, P, last and 4 or 3.2, dmg * k, { knock = last and 22 or 5, up = last and 8 or 2, fx = item.fx, bag = rec })
									S.fly(b, b.Position, S.ground(P - side * 6 + d * 2) + UP * (size / 2), 0.5, 3, function()
										S.fade(b, 0.3)
									end)
								end)
							end)
						end },
					})
				end
				S.seq({
					{ 0.5, function()
						S.say(hat, "ATTENZIONE, SCENDE!", cY, 0.8)
					end },
				})
				for i = 1, 3 do
					roll(0.6 + (i - 1) * 0.4, 1.4, SOFT[i], 3, false)
				end
				S.seq({
					{ 1.95, function()
						S.say(hat, "L'ULTIMA E' GROSSA!", cY, 0.7)
						S.warn(P, 4, 0.85, c)
					end },
				})
				roll(2.2, 2.6, c, 8, true)
				S.seq({
					{ 3.0, function()
						for i = 1, N do
							S.fade(segs[i], 0.4)
						end
						S.fade(hat, 0.4)
					end },
				})
			end, "scivolo_macerie")
		end,
	}
end
