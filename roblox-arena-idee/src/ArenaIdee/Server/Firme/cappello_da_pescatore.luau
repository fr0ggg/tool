-- CAPPELLO DA PESCATORE (stella Q, throw): lanci il cappello come un amo e tiri a te chi prende, come
-- sempre. In piu' arriva la solita storia del pescatore: ai lati del nemico spuntano due MANONE coi guanti di
-- gomma, con il metro giallo teso in mezzo: "ERA LUNGO COSI'!" (il cerchio e' l'avviso). Ci ripensano e si
-- allargano ancora: "...ANZI, COSI'!". Poi "CIAF!": si chiudono di colpo su di lui battendo le mani, e il
-- cappello gigante gli cade in testa con la tesa sugli occhi: "ABBOCCATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(215, 195, 150)
	local GREEN = Color3.fromRGB(50, 110, 60)
	local TAPE = Color3.fromRGB(255, 215, 40)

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEIGE
				local cG = item.colors[2] or GREEN
				local c = G.fxColor(item.fx, TAPE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local hands = {}
				for i = 1, 2 do
					hands[i] = {
						palm = S.part({ size = Vector3.new(2.8, 3.6, 0.9), color = cG, mat = "Fabric", life = L }),
						thumb = S.part({ size = Vector3.new(0.8, 1.6, 0.8), color = cG, mat = "Fabric", life = L }),
						cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.6, 2.6), color = cG, life = L }),
					}
				end
				local tape = S.part({ size = Vector3.new(0.6, 0.12, 1), color = TAPE, life = L })
				-- w: mezza apertura delle mani; y: altezza
				local st = { w = 0.5, y = 4 }
				S.loop(function(dt, t)
					if not tape.Parent then
						return false
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						local h = hands[i]
						local p = P + UP * st.y + side * s * st.w
						local cf = CFrame.lookAt(p, p - side * s)
						h.palm.CFrame = cf
						h.thumb.CFrame = cf * CFrame.new(-1.7, 0.4, -0.2) * CFrame.Angles(0, 0, 0.4)
						h.cuff.CFrame = cf * CFrame.new(0, -2.4, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local wide = math.max(0.2, st.w * 2 - 1)
					tape.Size = Vector3.new(wide, 0.12, 0.9)
					local T = P + UP * (st.y - 1.4)
					tape.CFrame = CFrame.lookAt(T, T + d)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.w = 0.5 + 5 * S.ease.back(a)
				end)
				S.say(P + UP * 8, "ERA LUNGO COSI'!", cB, 0.7)
				S.warn(P, 3.6, 1.45, c)
				S.seq({
					{ 0.7, function()
						S.say(P + UP * 9, "...ANZI, COSI'!", cB, 0.7)
						S.anim(0.35, function(a)
							st.w = 5.5 + 3 * S.ease.back(a)
						end)
					end },
					{ 1.3, function()
						S.anim(0.15, function(a)
							st.w = 8.5 - 7.6 * a * a
						end)
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CIAF!", c = cG, size = 1.4 })
						S.shake(P, 0.3)
						S.hit(u, P, 3.6, 9 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						S.warn(P, 3.2, 0.7, c)
					end },
					{ 1.6, function()
						S.anim(0.3, function(a)
							st.w = 0.9 + 4 * a
							st.y = 4 - 3 * a
						end)
						for i = 1, 2 do
							S.fade(hands[i].palm, 0.4)
							S.fade(hands[i].thumb, 0.4)
							S.fade(hands[i].cuff, 0.4)
						end
						S.fade(tape, 0.4)
					end },
					{ 1.65, function()
						local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.2, 5.2), color = cB, mat = "Fabric", life = 2 })
						local crown = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 3.4, 3.4), color = cB, mat = "Fabric", life = 2 })
						local band = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.5, 3.5), color = cG, life = 2 })
						S.anim(0.5, function(a)
							local head = (e and e.alive and G.pos(e) or P) + UP * (2.3 + 9 * (1 - a * a))
							local cf = CFrame.new(head) * CFrame.Angles(0, a * 8, 0.2 * (1 - a))
							brim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
							crown.CFrame = cf * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
							band.CFrame = cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 7, { tx = "ABBOCCATO!", c = cB, size = 1.1 })
								S.hit(u, P, 3.2, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
							end
							S.fade(brim, 0.8)
							S.fade(crown, 0.8)
							S.fade(band, 0.8)
						end)
					end },
				})
			end, "cappello_da_pescatore")
		end,
	}
end
