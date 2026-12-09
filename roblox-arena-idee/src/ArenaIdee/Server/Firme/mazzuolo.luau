-- MAZZUOLO (stella I, melee): i colpi gommosi che fanno rimbalzare restano. Al primo colpo e poi ogni quarto
-- il mazzuolo diventa gigante e picchia il nemico, "TOC!"... ma la gomma e' cosi' molla che RIMBALZA: vola
-- all'indietro sopra la tua testa, sbatte per terra dietro di te, "BOING!", e torna giu' dall'altra parte
-- ancora piu' grosso, "TOOC!". Rimbalza di nuovo, "BOOOING!", e il terzo colpo e' enorme (ogni volta il
-- cerchio avvisa): "TOOOC!!". "NON SI FERMA PIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function whack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		local k = S.mul(item)
		local rubber = item.colors[1] or Color3.fromRGB(35, 35, 40)
		local wood = item.colors[2] or Color3.fromRGB(210, 180, 130)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local me = G.pos(u)
		local tgt = e and G.pos(e) or S.aim(u, ps.aim, 14)
		local d = G.flatDir(me, tgt)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local flat = Vector3.new(tgt.X - me.X, 0, tgt.Z - me.Z).Magnitude
		local R = math.clamp(flat, 5, 18)
		local P = S.ground(me + d * R)
		local pivot = me + UP * 1.5
		-- angolo del colpo davanti (phi0) e del rimbalzo dietro (pi - phi0)
		local hy = (P.Y + 1.3) - pivot.Y
		local Rm = math.sqrt(R * R + hy * hy)
		local phi0 = math.atan2(hy, R)
		local back = math.pi - phi0
		local L = 3.6
		local head = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.4, 2.4), color = rubber, life = L })
		local stick = S.part({ size = Vector3.new(0.5, 0.5, 1), color = wood, mat = "Wood", life = L })
		local st = { phi = math.pi / 2, s = 1 }
		local function hpos()
			return pivot + (d * math.cos(st.phi) + UP * math.sin(st.phi)) * Rm
		end
		S.loop(function(dt, t)
			if not (head.Parent and u.alive) then
				return false
			end
			local h = hpos()
			local tan = -d * math.sin(st.phi) + UP * math.cos(st.phi)
			head.Size = Vector3.new(3 * st.s, 2.4 * st.s, 2.4 * st.s)
			head.CFrame = CFrame.fromMatrix(h, tan, side)
			local a = pivot + (h - pivot).Unit * 0.5
			local b = h - (h - pivot).Unit * (1.1 * st.s)
			stick.Size = Vector3.new(0.5, 0.5, math.max(0.2, (b - a).Magnitude))
			stick.CFrame = CFrame.lookAt((a + b) / 2, b)
			return true
		end, L)
		S.say(u.model, "MAZZUOLO DI GOMMA!", wood, 0.7)
		-- colpi: { quando arriva giu', raggio, danno, spinta, su, scritta, misura dopo il rimbalzo }
		local hits = {
			{ 0.75, 3, 3 * k, 6, 4, "TOC!", 1.3, "BOING!" },
			{ 1.9, 3.6, 4 * k, 8, 6, "TOOC!", 1.7, "BOOOING!" },
			{ 3.05, 4.4, 9 * k, 22, 12, "TOOOC!!", nil, nil },
		}
		local function swing(i, from)
			local h = hits[i]
			local dur = (i == 1) and 0.15 or 0.55
			G.after(h[1] - 0.65, function()
				if not (head.Parent and u.alive) then
					return
				end
				S.warn(P, h[2], 0.65, (i == 3) and c or wood)
			end, "mazzuolo avviso")
			G.after(h[1] - dur, function()
				if not (head.Parent and u.alive) then
					return
				end
				S.anim(dur, function(a)
					st.phi = from + (phi0 - from) * a * a
				end, function()
					if not (head.Parent and u.alive) then
						return
					end
					S.fx("thud", { pos = P, r = h[2] })
					S.show("label", P + UP * (4 + i), { tx = h[6], c = (i == 3) and c or wood, size = 0.8 + i * 0.25 })
					S.hit(u, P, h[2], h[3], { knock = h[4], up = h[5], fx = item.fx, bag = w })
					if i == 3 then
						S.show("ring", P, { c = c, r = 6 })
						S.shake(P, 0.6)
						S.say(u.model, "NON SI FERMA PIU'!", c, 0.8)
						S.anim(0.3, function(a)
							st.phi = phi0 + 0.5 * math.sin(a * math.pi)
						end)
						G.after(0.35, function()
							S.fade(head, 0.4)
							S.fade(stick, 0.4)
						end, "mazzuolo via")
						return
					end
					-- il rimbalzo: vola all'indietro sopra la tua testa e sbatte dietro di te
					S.anim(0.45, function(a)
						st.phi = phi0 + (back - phi0) * S.ease.out(a)
						st.s = 1 + (h[7] - 1 - (i - 1) * 0.3) * a + (i - 1) * 0.3
					end, function()
						if not (head.Parent and u.alive) then
							return
						end
						local behind = S.ground(me - d * R)
						S.fx("thud", { pos = behind, r = 2 })
						S.show("label", behind + UP * 5, { tx = h[8], c = rubber, size = 1 })
					end)
				end)
			end, "mazzuolo colpo")
		end
		swing(1, math.pi / 2)
		swing(2, back)
		swing(3, back)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tileBusy or 0) then
				return
			end
			w.tileBusy = G.now() + 3.6
			whack(ps, item, w)
		end,
	}
end
