-- COSTELLAZIONE (stella J, colpo dal cielo): attorno al nemico si accendono sette stelline una dopo l'altra:
-- quattro gli fanno un quadrato attorno ai piedi e tre si allungano verso di te come un manico. Fili di
-- luce le uniscono e il disegno diventa... un GRANDE MESTOLO di stelle! "SCOOP!": il mestolo si alza e lo
-- raccoglie da terra come una minestra, poi da' un colpo di polso e lo lancia lontano: "HOP-LA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STAR = Color3.fromRGB(255, 240, 170)
	local BLUE = Color3.fromRGB(120, 190, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or BLUE)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local B = 2.8 * sz
			local P, pivot
			local stars, lines, local0 = {}, {}, {}
			local st = { tilt = 0 }
			-- tutto il disegno ruota attorno alla punta del manico (il "polso")
			local function put()
				if not pivot then
					return
				end
				local cf = pivot * CFrame.Angles(st.tilt, 0, 0)
				for i = 1, #local0 do
					local it = local0[i]
					if it[1].Parent then
						it[1].CFrame = cf * it[2]
					end
				end
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					local d = G.flatDir(G.pos(u), P)
					local sd = Vector3.new(-d.Z, 0, d.X)
					local y = UP * 0.6
					local pts = {
						P + (d + sd) * B + y, P + (d - sd) * B + y, P + (-d - sd) * B + y, P + (-d + sd) * B + y,
						P - d * (B + 3) + sd * (B + 1.5) + y, P - d * (B + 6) + sd * (B + 2.5) + y, P - d * (B + 9) + sd * (B + 2.5) + y,
					}
					local H = pts[7]
					pivot = CFrame.lookAt(H, H + (P - H) * Vector3.new(1, 0, 1))
					S.warn(P, B + 1, 1.3, c)
					S.say(P + UP * 7, "UNISCI LE STELLE...", STAR, 1)
					local order = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 4, 5 }, { 5, 6 }, { 6, 7 } }
					for i = 1, 7 do
						G.after(i * 0.12, function()
							if not S.alive(rec) then
								return
							end
							local s = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = STAR, neon = true, life = 3.8,
								cf = CFrame.new(pts[i]) })
							stars[i] = s
							local0[#local0 + 1] = { s, pivot:ToObjectSpace(s.CFrame) }
							S.show("sparkle", pts[i], { c = STAR, n = 4 })
							local o = order[i]
							local a, b = pts[o[1]], pts[o[2]]
							local l = S.part({ size = Vector3.new(0.2, 0.2, (b - a).Magnitude), color = c, neon = true, transp = 0.2, life = 3.8,
								cf = CFrame.lookAt((a + b) / 2, b) })
							lines[i] = l
							local0[#local0 + 1] = { l, pivot:ToObjectSpace(l.CFrame) }
						end, "costellazione")
					end
				end },
				-- SCOOP: il mestolo si alza e raccoglie
				{ 1.5, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 7, { tx = "IL GRANDE MESTOLO!", c = STAR, size = 1.1 })
					S.anim(0.35, function(a)
						st.tilt = math.rad(28) * S.ease.out(a)
						put()
					end)
					S.show("label", P + UP * 4, { tx = "SCOOP!", c = c })
					S.hit(u, P, B + 1, 6 * k, { knock = 4, up = 30, fx = item.fx, bag = rec })
					S.warn(P, B + 2, 0.7, STAR)
				end },
				-- colpo di polso: lancio
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.anim(0.15, function(a)
						st.tilt = math.rad(28) + math.rad(50) * a
						put()
					end, function()
						S.show("label", P + UP * 8, { tx = "HOP-LA'!", c = STAR, size = 1.3 })
						S.fx("nova", { pos = P + UP * 2, r = B + 2, c = c })
						S.hit(u, P, B + 2, 8 * k, { knock = 36, up = 10, stun = 0.5, fx = item.fx, bag = rec })
						for i = 1, #local0 do
							S.fade(local0[i][1], 0.6)
						end
						S.show("sparkle", P + UP * 3, { c = STAR, n = 14 })
					end)
				end },
			})
		end,
	}
end
