-- LUCINE DI NATALE (stella L, trap): i grovigli di lucine che danno la scossa restano. In piu' un filo di
-- lucine si srotola in cerchio attorno al nemico e le lampadine si rincorrono, rosse, verdi e gialle (il
-- cerchio e' l'avviso). Una spina gigante saltella fino alla presa: "CLIC!", tutto si accende a mille e
-- "ZZZAP!". Poi le lampadine scoppiano una dopo l'altra, "PLIN PLIN PLIN"... "SALTATA LA CORRENTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIRE = Color3.fromRGB(30, 60, 35)
	local PLUG = Color3.fromRGB(235, 235, 225)
	local WHITE = Color3.fromRGB(255, 255, 230)
	local N = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or Color3.fromRGB(255, 220, 60), item.colors[2] or Color3.fromRGB(240, 50, 50), item.colors[3] or Color3.fromRGB(60, 220, 90) }
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local bulbs, wires = {}, {}
				for i = 1, N do
					local a = i * 2 * math.pi / N
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.6
					bulbs[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.9, 0.7), cf = CFrame.new(q), color = cols[(i % 3) + 1], transp = 1, life = 3.6 })
					local a2 = (i + 1) * 2 * math.pi / N
					local q2 = P + Vector3.new(math.cos(a2), 0, math.sin(a2)) * R + UP * 0.3
					wires[i] = S.part({ size = Vector3.new(0.15, 0.15, (q2 - q).Magnitude), cf = CFrame.lookAt((q + q2) / 2 - UP * 0.3, q2), color = WIRE, transp = 1, life = 3.6 })
				end
				-- la presa a lato del cerchio e la spina che ci saltella dentro
				local sockAt = P - d * (R + 1.5)
				local sock = S.part({ size = Vector3.new(1.6, 1.6, 0.6), cf = S.face(sockAt + UP * 0.8, d), color = PLUG, life = 3.6 })
				local plug = S.part({ size = Vector3.new(1.2, 1, 1.4), color = PLUG, life = 3.6 })
				local st = { n = 0, run = 0, all = false, plug = 0 }
				local from = P + Vector3.new(1, 0, 0) * R
				S.loop(function(dt, t)
					if not plug.Parent then
						return false
					end
					local step = math.floor(t * 12)
					for i = 1, N do
						local b = bulbs[i]
						if b.Parent then
							b.Transparency = (i <= st.n) and 0 or 1
							wires[i].Transparency = (i <= st.n) and 0 or 1
							local on = st.all or ((i + step) % 3 == 0)
							b.Material = on and Enum.Material.Neon or Enum.Material.Glass
							b.Color = st.all and WHITE or cols[(i % 3) + 1]
						end
					end
					local hop = math.abs(math.sin(st.plug * math.pi * 3)) * 2
					plug.CFrame = S.face(from:Lerp(sockAt + d * 0.9, st.plug) + UP * (0.8 + hop), d)
					return S.alive(rec)
				end, 3.6)
				S.say(u.model, "ACCENDIAMO!", cols[1], 0.7)
				S.anim(0.4, function(a)
					st.n = math.floor(a * N + 0.5)
				end)
				S.warn(P, R, 1.3, c)
				S.seq({
					{ 0.4, function()
						S.say(plug, "ATTACCO LA SPINA!", PLUG, 0.8)
						S.anim(0.85, function(a)
							st.plug = a
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.all = true
						S.show("label", sockAt + UP * 3, { tx = "CLIC!", c = PLUG, size = 0.8 })
						S.show("label", P + UP * 5, { tx = "ZZZAP!", c = c, size = 1.3 })
						S.show("bolt", P, { c = c })
						S.flash(P, WHITE, R + 2)
						S.hit(u, P, R, 8 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(P, R + 1, 0.65, c)
					end },
					-- le lampadine scoppiano una alla volta
					{ 1.5, function()
						for i = 1, N do
							G.after(i * 0.04, function()
								local b = bulbs[i]
								if b and b.Parent then
									S.fx("pop", { c = cols[(i % 3) + 1], pos = b.Position, r = 1 })
									S.remove(b)
									S.fade(wires[i], 0.3)
								end
							end, "lucine plin")
						end
						S.show("label", P + UP * 6, { tx = "PLIN PLIN PLIN", c = cols[1], size = 0.8 })
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(sock, "SALTATA LA CORRENTE!", Color3.fromRGB(160, 160, 160), 1.2)
						S.show("smoke", sockAt + UP * 1.5, { c = Color3.fromRGB(60, 60, 60), r = 2 })
						local _, list = S.hit(u, P, R + 1, 5 * k, { knock = 10, up = 6, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
						S.fade(plug, 0.5)
						S.fade(sock, 0.5)
					end },
				})
			end, "lucine_di_natale")
		end,
	}
end
