-- LANCIA DI LUCE (stella M, throw): la lancia dorata che trapassa i mostri resta. In piu' accanto a te
-- si accende un OMINO DI LUCE, quello stilizzato dei cartelli, che afferra una seconda lancia come
-- un'asta: "PRONTI... VIA!". Corre verso il nemico (il cerchio dorato e' dove atterrera'), pianta la punta,
-- l'asta si piega e lui vola in alto con una capriola: SALTO CON L'ASTA! Ricade di sedere sul nemico,
-- "TONF!", in un lampo di luce, e saluta a braccia alzate. Poi l'asta gli cade dietro: "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 90)
	local LIGHT = Color3.fromRGB(255, 250, 220)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cL = item.colors[1] or LIGHT
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local O = S.ground(G.pos(u) + side * 3)
				local B = S.ground(P - d * 5)
				local L = 3
				local function limb(w, h)
					return S.part({ size = Vector3.new(w, h, w), color = cL, neon = true, life = L })
				end
				local man = { head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cL, neon = true, life = L }),
					body = limb(0.5, 2), armL = limb(0.3, 1.5), armR = limb(0.3, 1.5), legL = limb(0.35, 1.7), legR = limb(0.35, 1.7) }
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.3, 0.3), color = cG, neon = true, life = L })
				-- st.pos = piedi dell'omino; st.run = fase della corsa; st.flip = capriola; st.arms = braccia alzate
				local st = { pos = O, run = 0, flip = 0, arms = 0, pole = "carry", poleAng = 0 }
				S.loop(function(dt, t)
					if not man.head.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, 2.2, 0) * CFrame.Angles(-st.flip, 0, 0)
					local sw = math.sin(st.run * 14) * 0.8
					man.body.CFrame = cf * CFrame.new(0, 0.8, 0)
					man.head.CFrame = cf * CFrame.new(0, 2.4, 0)
					local up = st.arms * 2.6
					man.armL.CFrame = cf * CFrame.new(-0.5, 1.6, 0) * CFrame.Angles(sw + up, 0, 0.3) * CFrame.new(0, -0.7, 0)
					man.armR.CFrame = cf * CFrame.new(0.5, 1.6, 0) * CFrame.Angles(-sw + up, 0, -0.3) * CFrame.new(0, -0.7, 0)
					man.legL.CFrame = cf * CFrame.new(-0.3, -0.2, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -0.85, 0)
					man.legR.CFrame = cf * CFrame.new(0.3, -0.2, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -0.85, 0)
					if st.pole == "carry" then
						pole.CFrame = CFrame.lookAt(st.pos + UP * 3 + d * 1.5, st.pos + UP * 3.6 + d * 5) * CFrame.Angles(0, math.pi / 2, 0)
					elseif st.pole == "plant" then
						-- la punta resta in B, l'asta ruota dall'indietro all'avanti
						local axis = CFrame.lookAt(B, B + d) * CFrame.Angles(st.poleAng, 0, 0)
						pole.CFrame = axis * CFrame.new(0, 4.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.say(O + UP * 6, "PRONTI... VIA!", cG, 0.7)
				S.warn(P, 4, 1.5, c)
				-- la corsa
				S.anim(0.6, function(a)
					st.pos = O:Lerp(B - d * 1.5, a)
					st.run = a * 3
				end, function()
					st.pole = "plant"
					st.poleAng = 0.9
					S.fx("thud", { pos = B, r = 1.5 })
					local from = st.pos
					-- il salto: arco alto, capriola, asta che si raddrizza
					S.anim(0.75, function(a)
						st.pos = from:Lerp(P, a) + UP * (11 * 4 * a * (1 - a))
						st.flip = a * math.pi * 2
						st.poleAng = 0.9 - 1.9 * math.min(1, a * 1.4)
					end, function()
						st.flip = 0
						st.pole = "drop"
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TONF!", c = cG, size = 1.4 })
						S.show("spot", P, { c = c, r = 4 })
						S.flash(P + UP * 2, c, 7)
						S.hit(u, P, 4, 10 * k, { knock = 14, up = 10, stun = 0.4, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.arms = a
						end)
						S.say(man.head, "TA-DA!", cG, 0.7)
						S.warn(P + d * 2, 2.5, 0.55, c)
						local pf = pole.CFrame
						S.anim(0.55, function(a)
							pole.CFrame = pf:Lerp(CFrame.new(P + d * 2 + UP * 0.4) * CFrame.lookAt(Vector3.new(), side).Rotation, a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + d * 2 + UP * 3, { tx = "TOC!", c = cG, size = 0.9 })
							S.hit(u, P + d * 2, 2.5, 3 * k, { knock = 8, fx = item.fx, bag = rec })
						end)
					end)
				end)
				G.after(2.3, function()
					S.show("sparkle", st.pos + UP * 2, { c = cL, n = 10 })
					for _, p in pairs(man) do
						S.fade(p, 0.4)
					end
					S.fade(pole, 0.4)
				end, "omino fine")
			end, "salto con l'asta")
		end,
	}
end
