-- SORTILEGIO (stella J, strike): la fattura che rimpicciolisce colpisce come sempre. In piu' "ABRA-CRA-
-- DABRA!": sopra il nemico scende girando una CORONCINA d'oro da principe-ranocchio e gli si posa in testa
-- ("PLINK!"): diventa piccolo piccolo. Da quel momento salta come un ranocchio: sotto di lui spunta una
-- ninfea (l'avviso) e "CRA!" lo fa rimbalzare in aria, poi un'altra, "CRA!", e l'ultima, grandissima:
-- "CRAAA!". Alla fine la coroncina vola via in uno sbuffo di stelline verdi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local PAD = Color3.fromRGB(70, 170, 70)
	local LIME = Color3.fromRGB(170, 255, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local green = item.colors[1] or PAD
			local c = G.fxColor(item.fx, item.colors[2] or LIME)
			S.say(u.model, "ABRA-CRA-DABRA!", c, 0.8)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				-- la coroncina: un anello e cinque punte
				local crown = { S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), color = GOLD, mat = "Metal", life = 3.4 }) }
				for i = 1, 5 do
					crown[i + 1] = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.8, 0.5), color = GOLD, mat = "Metal", life = 3.4 })
				end
				local st = { at = P + UP * 10, spin = 0, ride = nil }
				S.loop(function(dt, tt)
					if not crown[1].Parent then
						return false
					end
					if st.ride and st.ride.alive then
						st.at = G.pos(st.ride) + UP * 2.6
					end
					st.spin = st.spin + dt * 3
					local base = CFrame.new(st.at) * CFrame.Angles(0, st.spin, 0)
					crown[1].CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 5 do
						local a = (i - 1) / 5 * math.pi * 2
						crown[i + 1].CFrame = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.65, -1) * CFrame.Angles(0, math.pi / 2, 0)
					end
					return true
				end, 3.4)
				S.warn(P, 3, 0.6, c)
				local from = st.at
				S.anim(0.6, function(a)
					st.at = from:Lerp(P + UP * 5.5, S.ease.out(a))
				end)
				local pads = {}
				S.seq({
					-- PLINK! in testa, e diventa piccolo
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PLINK!", c = GOLD, size = 0.9 })
						local _, list = S.hit(u, P, 3, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						if list and list[1] then
							st.ride = list[1].u
							for j = 1, #list do
								S.status(list[j].u, "shrink", 3, 1, u)
							end
						end
					end },
				})
				-- tre ninfee: ognuna sotto il nemico 0,6 s prima del salto
				local hops = { { 0.6, 2.8, 4, 26, "CRA!" }, { 1.2, 2.8, 4, 30, "CRA!" }, { 1.8, 3.4, 6, 40, "CRAAA!" } }
				for i = 1, #hops do
					local h = hops[i]
					S.seq({
						{ h[1], function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local tgt = (st.ride and st.ride.alive) and st.ride or S.enemy(u, 60)
							local L = S.ground(tgt and G.pos(tgt) or P)
							pads[i] = L
							local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.5, 0.5), color = green, life = 1.4, cf = CFrame.new(L + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
							S.anim(0.25, function(a)
								local r = 0.5 + h[2] * 2 * S.ease.back(a)
								pad.Size = Vector3.new(0.2, r, r)
							end)
							S.warn(L, h[2], 0.6, c)
						end },
						{ h[1] + 0.6, function()
							local L = pads[i]
							if not (L and S.alive(rec) and u.alive) then
								return
							end
							S.show("label", L + UP * 5, { tx = h[5], c = c, size = 0.8 + i * 0.2 })
							S.hit(u, L, h[2], h[3] * k, { knock = 8, up = h[4], fx = item.fx, bag = rec })
							S.fx("pop", { c = green, pos = L + UP * 0.5, r = h[2] })
						end },
					})
				end
				-- la coroncina vola via
				S.seq({ { 2.8, function()
					st.ride = nil
					S.show("sparkle", st.at, { c = c, c2 = GOLD, n = 10 })
					S.show("smoke", st.at, { c = c, n = 3 })
					local p0 = st.at
					S.anim(0.4, function(a)
						st.at = p0 + UP * 8 * a
					end, function()
						for i = 1, #crown do
							S.remove(crown[i])
						end
					end)
				end } })
			end, "sortilegio")
		end,
	}
end
