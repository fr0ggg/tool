-- SECCHIO DI VERNICE (stella L, bomb): la pozza di colore che acceca resta. In piu' sopra il nemico cala
-- dal cielo un SECCHIO appeso a una corda che dondola in tondo come un pendolo da pittore: gira, gira,
-- sempre piu' stretto, e sgocciola a terra una spirale di macchie colorate (il cerchio e' l'avviso). Alla
-- fine si ferma in mezzo, si rovescia: "SPLASH!" e chi c'e' sotto resta lento e impiastricciato. Attorno
-- alla macchia spunta una cornice dorata: "CAPOLAVORO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local ROPE = Color3.fromRGB(150, 120, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cols = { item.colors[1] or Color3.new(1, 1, 1), item.colors[2] or Color3.fromRGB(40, 90, 230), item.colors[3] or Color3.fromRGB(250, 210, 40) }
			local c = G.fxColor(item.fx, cols[2])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local R = 6 * sz
				local hook = P + UP * 16
				local bucket = S.model(item, { height = 2 * sz })
				local rope = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = 3.4 })
				S.remove(bucket, 3.4)
				local st = { ang = 0, rad = R, h = 16, tip = 0, drip = 0, n = 0 }
				S.warn(P, R, 1.7, c)
				S.say(P + UP * 9, "UN PO' DI COLORE?", cols[2], 0.9)
				S.loop(function(dt)
					if not (bucket.Parent and rope.Parent) then
						return false
					end
					dt = dt or 0.03
					local b = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.rad + UP * (2.5 + st.h)
					local out = (b - (P + UP * b.Y)).Magnitude > 0.1 and (b - (P + UP * b.Y)).Unit or Vector3.new(1, 0, 0)
					S.place(bucket, CFrame.lookAt(b, b + out) * CFrame.Angles(st.tip, 0, 0))
					local top = b + UP * sz
					rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, (hook - top).Magnitude))
					rope.CFrame = CFrame.lookAt((hook + top) / 2, hook)
					st.drip = st.drip + dt
					if st.h < 1 and st.tip == 0 and st.drip > 0.13 and st.n < 12 then
						st.drip = 0
						st.n = st.n + 1
						local g = S.ground(b)
						S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.4 * sz, 1.4 * sz), color = cols[(st.n % 3) + 1], cf = CFrame.new(g + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), life = 3.6 - st.n * 0.12 })
					end
					return S.alive(rec)
				end, 3.4)
				-- cala, poi gira in tondo sempre piu' stretto
				S.anim(0.35, function(a)
					st.h = 16 * (1 - S.ease.out(a))
				end)
				S.anim(1.5, function(a)
					st.ang = a * a * math.pi * 6
					st.rad = R * (1 - 0.9 * a)
				end)
				S.seq({
					{ 1.55, function()
						S.say(bucket, "E... GIU'!", cols[3], 0.5)
						S.anim(0.25, function(a)
							st.tip = 2.6 * a
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLASH!", c = cols[2], size = 1.4 })
						S.fx("pop", { c = cols[2], pos = P + UP * 1.5, r = R * 0.8 })
						S.show("props", P + UP, { c = cols[1], c2 = cols[3], n = 10, mode = "ball" })
						S.part({ shape = "Cylinder", size = Vector3.new(0.14, R * 1.5, R * 1.5), color = cols[2], cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = 1.8 })
						local _, list = S.hit(u, P, R, 12 * k, { knock = 8, slow = 2.5, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.show("tint", list[i].u.model, { c = cols[2], dur = 1.5 })
						end
						S.fade(bucket, 0.4)
						S.fade(rope, 0.3)
					end },
					{ 2.15, function()
						if not S.alive(rec) then
							return
						end
						-- la cornice dorata attorno al quadro
						local w = R * 1.6
						for i = 1, 4 do
							local side = (i <= 2) and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
							local sign = (i % 2 == 0) and 1 or -1
							local len = w + 0.8
							local sizeV = (i <= 2) and Vector3.new(0.6, 0.5, len) or Vector3.new(len, 0.5, 0.6)
							local fr = S.part({ size = sizeV, color = GOLD, mat = "Metal", life = 1.4, cf = CFrame.new(P + side:Cross(UP) * 0 + (i <= 2 and Vector3.new(sign * w / 2, 0.3, 0) or Vector3.new(0, 0.3, sign * w / 2))) })
							S.fade(fr, 1.3)
						end
						S.show("label", P + UP * 5, { tx = "CAPOLAVORO!", c = GOLD, size = 1.1 })
						S.show("sparkle", P + UP * 2, { c = GOLD, n = 10 })
					end },
				})
			end, "secchio_vernice")
		end,
	}
end
