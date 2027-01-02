-- PIRAMIDE DI LATTINE (stella M, strike): la piramide che crolla in avanti resta. In piu' sul nemico
-- piovono dal cielo altre lattine che si impilano da sole ATTORNO A LUI, "TONC! TONC! TONC!", finche'
-- l'ultima gli si incastra in cima: "OFFERTA SPECIALE!", e lui resta murato in mezzo all'esposizione.
-- Ma sono lattine di bibita frizzante: tremano, "PSSST...", e tutte insieme partono come razzetti in
-- ogni direzione lasciando una fontana di schiuma: "FIZZ-BUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 215)
	local FOAM = Color3.fromRGB(250, 250, 240)
	local TAG = Color3.fromRGB(255, 220, 40)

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
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 50)
			local cW = item.colors[2] or TIN
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local L = 3.4
				-- 3 sotto, 3 in mezzo (girate), 1 in cima sopra la sua testa
				local slots = {}
				for i = 1, 3 do
					local a = (i / 3) * math.pi * 2
					slots[#slots + 1] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.6 + UP * 1.4
				end
				for i = 1, 3 do
					local a = (i / 3) * math.pi * 2 + math.pi / 3
					slots[#slots + 1] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.7 + UP * 4.2
				end
				slots[#slots + 1] = P + UP * 7
				local cans = {}
				local st = { shake = 0, live = true }
				for i = 1, #slots do
					local body = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = (i % 2 == 0) and cW or cR, mat = "Metal", life = L })
					local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.25, 2.25), color = TIN, mat = "Metal", life = L })
					cans[i] = { body = body, lid = lid, pos = slots[i] + UP * 30, flying = false }
				end
				S.loop(function(dt, t)
					if not (st.live and cans[1].body.Parent) then
						return false
					end
					for i = 1, #cans do
						local cn = cans[i]
						if not cn.flying then
							local w = math.sin(t * 45 + i) * 0.12 * st.shake
							local cf = CFrame.new(cn.pos) * CFrame.Angles(w, 0, math.pi / 2 + w)
							cn.body.CFrame = cf
							cn.lid.CFrame = cf * CFrame.new(1.25, 0, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.2, 1.25, c)
				S.say(P + UP * 10, "IN ARRIVO!", cR, 0.6)
				local function drop(i, at)
					G.after(at, function()
						if not S.alive(rec) then
							return
						end
						local cn = cans[i]
						local from = cn.pos
						S.anim(0.22, function(a)
							cn.pos = from:Lerp(slots[i], a * a)
						end, function()
							if i <= 3 or i == 7 then
								S.show("label", slots[i] + UP * 2, { tx = "TONC!", c = cW, size = 0.7 })
							end
						end)
					end, "lattina giu'")
				end
				for i = 1, 6 do
					drop(i, 0.1 + (i - 1) * 0.12)
				end
				drop(7, 1.25)
				S.seq({
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 10, { tx = "OFFERTA SPECIALE!", c = TAG, size = 1.2 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.2, 5 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
					end },
					{ 1.75, function()
						st.shake = 1
						S.say(P + UP * 9, "PSSST...", FOAM, 0.7)
						S.show("smoke", P + UP * 5, { c = FOAM, n = 6 })
						S.warn(P, 4.5, 0.8, c)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "FIZZ-BUM!", c = cR, size = 1.5 })
						S.fx("geyser", { c = FOAM, pos = P, r = 3.5 })
						S.show("sparkle", P + UP * 4, { c = FOAM, n = 12 })
						for i = 1, #cans do
							local cn = cans[i]
							cn.flying = true
							local a = (i / #cans) * math.pi * 2
							local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 16 + UP * (10 + (i % 3) * 4)
							S.fly(cn.body, cn.pos, to, 0.55, 3, nil, 2)
							S.fly(cn.lid, cn.pos, to, 0.55, 3, nil, 2)
							G.after(0.4, function()
								S.fade(cn.body, 0.3)
								S.fade(cn.lid, 0.3)
							end, "lattina via")
						end
						S.hit(u, P, 4.5, 9 * k, { knock = 18, up = 22, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						st.live = false
					end },
				})
			end, "piramide lattine")
		end,
	}
end
