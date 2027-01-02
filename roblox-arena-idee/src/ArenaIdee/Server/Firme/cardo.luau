-- CARDO (stella N, throw): le palline spinose che si piantano restano. In piu' arriva un CARDO GIGANTE
-- sul suo gambo a molla e saltella verso il nemico come un canguro di spine: "BOING! BOING!" (un cerchio
-- dove atterra ogni volta). Al terzo salto gli piomba addosso: "PUNF!", il fiore si apre a stella e lui
-- resta incollato fra le spine. Poi la molla si ricarica e "SBOING!": il cardo rimbalza via e lo sbalza.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(165, 80, 200)
	local GREEN = Color3.fromRGB(85, 140, 70)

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
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cP = item.colors[1] or PURPLE
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local O = S.ground(G.pos(u) + d * 3)
				local L = 3.6
				local head = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6) * sz, color = cP, mat = "Fabric", life = L })
				local cup = S.part({ shape = "Ball", size = Vector3.new(2.3, 2, 2.3) * sz, color = cG, mat = "Grass", life = L })
				local rings, spikes = {}, {}
				for j = 1, 4 do
					rings[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), color = cG, mat = "Metal", life = L })
				end
				for j = 1, 8 do
					spikes[j] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.25, 0.25), color = cG:Lerp(Color3.new(1, 1, 0.8), 0.3), life = L })
				end
				local st = { pos = O, sq = 1, open = 0, spin = 0 }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					local base = st.pos
					for j = 1, 4 do
						rings[j].CFrame = CFrame.new(base + UP * (0.3 + j * 0.75 * st.sq)) * CFrame.Angles(0, t * 3, math.pi / 2)
					end
					local hc = base + UP * (0.6 + 3 * st.sq + 1.6 * sz)
					cup.CFrame = CFrame.new(hc - UP * 0.5 * sz)
					head.CFrame = CFrame.new(hc + UP * 0.5 * sz) * CFrame.Angles(0, st.spin, 0)
					for j = 1, 8 do
						local a = j * math.pi / 4 + st.spin
						local up = 0.7 - 0.9 * st.open
						local v = Vector3.new(math.cos(a), up, math.sin(a)).Unit
						local len = (1.6 + 1.4 * st.open) * sz
						spikes[j].Size = Vector3.new(len, 0.25, 0.25)
						local from = hc - UP * 0.4 * sz
						spikes[j].CFrame = CFrame.lookAt(from + v * (len / 2 + 0.8 * sz), from + v * 10) * CFrame.Angles(0, math.pi / 2, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(head, "BOING BOING!", cP, 0.7)
				local function hop(from, to, t0, last)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(to, last and 3.8 * sz or 3, 0.55, c)
						S.anim(0.12, function(a)
							st.sq = 1 - 0.5 * math.sin(a * math.pi)
						end)
						S.anim(0.55, function(a)
							st.pos = from:Lerp(to, a) + UP * (7 * 4 * a * (1 - a))
							st.spin = st.spin + 0.15
						end, function()
							st.pos = to
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = to, r = 2 })
							if last then
								S.show("label", to + UP * 7, { tx = "PUNF!", c = c, size = 1.3 })
								S.anim(0.2, function(a)
									st.open = S.ease.back(a)
									st.sq = 1 - 0.6 * a
								end)
								local _, list = S.hit(u, to, 3.8 * sz, 8 * k, { knock = 0, fx = item.fx, bag = rec })
								for i = 1, #list do
									S.status(list[i].u, "glue", 1, 1, u)
								end
							else
								S.show("label", to + UP * 6, { tx = "BOING!", c = cP, size = 0.9 })
								S.hit(u, to, 3, 4 * k, { knock = 10, bag = rec })
							end
						end)
					end, "cardo salto")
				end
				local L1 = O:Lerp(P, 0.35)
				local L2 = O:Lerp(P, 0.7)
				hop(O, L1, 0, false)
				hop(L1, L2, 0.6, false)
				G.after(1.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local T = S.ground(e and e.alive and G.pos(e) or P)
					P = T
					hop(L2, T, 0, true)
				end, "cardo mira")
				S.seq({
					{ 1.95, function()
						if S.alive(rec) and u.alive then
							S.say(head, "CARICA LA MOLLA...", cG, 0.8)
							S.warn(P, 3.8 * sz, 0.85, c)
						end
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SBOING!", c = cP, size = 1.3 })
						S.anim(0.1, function(a)
							st.sq = 0.4 + 0.8 * a
						end)
						S.hit(u, P, 3.8 * sz, 6 * k, { knock = 18, up = 30, fx = item.fx, bag = rec })
						local from = st.pos
						S.anim(0.6, function(a)
							st.pos = from:Lerp(from + d * 10, a) + UP * (14 * 4 * a * (1 - a))
							st.spin = st.spin + 0.3
						end)
					end },
					{ 3.2, function()
						S.fade(head, 0.3)
						S.fade(cup, 0.3)
						for j = 1, 4 do
							S.fade(rings[j], 0.3)
						end
						for j = 1, 8 do
							S.fade(spikes[j], 0.3)
						end
					end },
				})
			end, "cardo")
		end,
	}
end
