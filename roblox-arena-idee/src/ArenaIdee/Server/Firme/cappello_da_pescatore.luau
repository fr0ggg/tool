-- CAPPELLO DA PESCATORE (stella Q, throw): lanci il cappello come un amo e tiri a te chi prende, come
-- sempre. In piu' arriva la solita storia del pescatore: ai lati del nemico spuntano due MANONE coi guanti di
-- gomma, col metro giallo teso in mezzo: "ERA LUNGO COSI'!", "...ANZI, COSI'!", "...ANZI, COSIII'!" e si
-- allargano sempre di piu' (il cerchio e' l'avviso). Poi "CIAF!": si chiudono di colpo su di lui, il metro
-- dice la verita', "3 CM!", e le manone lo ributtano lontano: "SOTTOMISURA!".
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
				local L = 3.5
				local hands = {}
				for i = 1, 2 do
					hands[i] = {
						palm = S.part({ size = Vector3.new(2.8, 3.6, 0.9), color = cG, mat = "Fabric", life = L }),
						thumb = S.part({ size = Vector3.new(0.8, 1.6, 0.8), color = cG, mat = "Fabric", life = L }),
						cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.6, 2.6), color = cG, life = L }),
					}
				end
				local tape = S.part({ size = Vector3.new(0.6, 0.12, 1), color = TAPE, life = L })
				-- w: mezza apertura delle mani; y: altezza; tip: inclinazione delle mani (per ributtarlo)
				local st = { w = 0.5, y = 4, tip = 0 }
				S.loop(function()
					if not tape.Parent then
						return false
					end
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						local h = hands[i]
						local p = P + UP * st.y + side * s * st.w
						local cf = CFrame.lookAt(p, p - side * s) * CFrame.Angles(st.tip, 0, 0)
						h.palm.CFrame = cf
						h.thumb.CFrame = cf * CFrame.new(-1.7, 0.4, -0.2) * CFrame.Angles(0, 0, 0.4)
						h.cuff.CFrame = cf * CFrame.new(0, -2.4, 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					end
					tape.Size = Vector3.new(math.max(0.2, st.w * 2 - 1), 0.12, 0.9)
					local T = P + UP * (st.y - 1.4)
					tape.CFrame = CFrame.lookAt(T, T + d)
					return S.alive(rec)
				end, L)
				-- tre esagerazioni, sempre piu' larghe
				local tales = { { 0, "ERA LUNGO COSI'!", 4.5 }, { 0.45, "...ANZI, COSI'!", 7 }, { 0.9, "...ANZI, COSIII'!", 10 } }
				for i = 1, #tales do
					local t = tales[i]
					G.after(t[1] + 0.01, function()
						local from = st.w
						S.say(P + UP * (8 + i), t[2], cB, 0.5)
						S.anim(0.3, function(a)
							st.w = from + (t[3] - from) * S.ease.back(a)
						end)
					end, "pescatore")
				end
				S.warn(P, 3.6, 1.55, c)
				S.seq({
					{ 1.4, function()
						S.anim(0.15, function(a)
							st.w = 10 - 9.1 * a * a
						end)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CIAF!", c = cG, size = 1.4 })
						S.shake(P, 0.3)
						S.hit(u, P, 3.6, 9 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
						tape.Size = Vector3.new(0.2, 0.12, 0.9)
						S.show("label", P + UP * 4.5, { tx = "3 CM!", c = TAPE, size = 0.9 })
						-- le mani si girano per ributtarlo: avviso davanti a te
						S.warn(P, 4, 0.7, c)
						S.say(u.model, "SOTTOMISURA!", cB, 0.7)
					end },
					{ 2.0, function()
						S.anim(0.25, function(a)
							st.tip = -0.9 * a
							st.w = 0.9 + 0.6 * a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLASH!", c = Color3.fromRGB(90, 170, 230), size = 1.1 })
						S.show("props", P + UP, { mode = "ball", c = Color3.fromRGB(90, 170, 230), n = 8, size = 0.4 })
						S.hit(u, P - d * 1.5, 4, 5 * k, { knock = 40, up = 12, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for i = 1, 2 do
							S.fade(hands[i].palm, 0.4)
							S.fade(hands[i].thumb, 0.4)
							S.fade(hands[i].cuff, 0.4)
						end
						S.fade(tape, 0.4)
						if u.alive then
							S.say(u.model, "PAROLA DI PESCATORE!", cB, 0.7)
						end
					end },
				})
			end, "cappello_da_pescatore")
		end,
	}
end
