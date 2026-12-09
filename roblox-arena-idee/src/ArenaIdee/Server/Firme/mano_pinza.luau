-- MANO A PINZA (stella S, throw): lanci la pinza che torna indietro col nemico stretto dentro, come sempre.
-- In piu' accanto al nemico spunta da terra una PINZA d'ottone su un collo a molla e gli tende la mano:
-- "PIACERE!". Lo afferra (il cerchio e' l'avviso) e gli da' la stretta di mano piu' entusiasta del mondo:
-- su e giu', "PIACERE! PIACERE!! PIACEREEE!!!", e a ogni scossa lui saltella. Alla fine la pinza lo
-- saluta con un ultimo strattone e lo lascia volare lontano: "ARRIVEDERCI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(210, 165, 70)
	local STEEL = Color3.fromRGB(150, 155, 165)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or BRASS
			local cS = item.colors[1] or STEEL
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(P + side * 4)
				local L = 3.2
				local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = cS, mat = "Metal", cf = CFrame.new(B + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2), life = L })
				local coils = {}
				for i = 1, 5 do
					coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = cB, mat = "Metal", life = L })
				end
				local palm = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cB, mat = "Metal", life = L })
				local jawA = S.part({ size = Vector3.new(0.35, 0.5, 1.8), color = cS, mat = "Metal", life = L })
				local jawB = S.part({ size = Vector3.new(0.35, 0.5, 1.8), color = cS, mat = "Metal", life = L })
				local st = { h = 0, reach = 0, shake = 0, open = 0.7 }
				S.loop(function(dt, t)
					if not (palm.Parent and S.alive(rec)) then
						return false
					end
					local head = B:Lerp(P, st.reach) + UP * (0.4 + st.h + st.shake)
					for i = 1, 5 do
						local q = B:Lerp(head, i / 6) + UP * (i / 6) * 0.2
						coils[i].CFrame = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local cf = CFrame.lookAt(head, head - side)
					palm.CFrame = cf
					jawA.CFrame = cf * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -1.1)
					jawB.CFrame = cf * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0, -1.1)
					return true
				end, L)
				S.fx("uproot", { pos = B, r = 2 })
				S.anim(0.4, function(a)
					st.h = 3.4 * S.ease.back(a)
				end)
				S.say(B + UP * 6, "PIACERE!", cB, 0.7)
				S.warn(P, 3.5, 0.8, c)
				local function shakeAt(t0, n, txt)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.24, function(a)
							st.shake = math.sin(a * math.pi) * 1.6
						end)
						S.show("label", P + UP * (5 + n * 0.6), { tx = txt, c = cB, size = 0.8 + n * 0.2 })
						S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 7, stun = 0.6, fx = item.fx, bag = rec })
					end, "mano_pinza scossa")
				end
				S.seq({
					{ 0.45, function()
						S.anim(0.35, function(a)
							st.reach = 0.88 * S.ease.out(a)
							st.h = 3.4 - 1.4 * a
						end)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.open = 0.08
						S.show("label", P + UP * 5, { tx = "CLIC!", c = cS, size = 1 })
						S.hit(u, P, 3.5, 3 * k, { knock = 0, stun = 1.5, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 1.3, c)
					end },
				})
				shakeAt(1.15, 1, "PIACERE!")
				shakeAt(1.45, 2, "PIACERE!!")
				shakeAt(1.75, 3, "PIACEREEE!!!")
				S.seq({
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.open = 0.9
						S.anim(0.2, function(a)
							st.shake = 2.5 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 7, { tx = "ARRIVEDERCI!", c = c, size = 1.3 })
						S.fx("pulse", { c = cB, pos = P + UP * 2, r = 4 })
						S.hit(u, P, 3.8, 8 * k, { knock = 42, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.anim(0.4, function(a)
							st.reach = 0.88 * (1 - a)
							st.h = 2 * (1 - a) - 0.8 * a
						end, function()
							S.fade(palm, 0.2)
							S.fade(jawA, 0.2)
							S.fade(jawB, 0.2)
							S.fade(plate, 0.2)
							for i = 1, 5 do
								S.fade(coils[i], 0.2)
							end
						end)
					end },
				})
			end, "mano_pinza")
		end,
	}
end
