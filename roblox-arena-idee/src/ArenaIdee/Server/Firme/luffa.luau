-- LUFFA (stella S, throw): la spugna vegetale che si strizza in volo e schizza acqua saponata resta. In piu'
-- arriva una LUFFA GIGANTE che rotola sul pavimento come un tronco lungo la corsia accesa, "ROTOLA!", e
-- passa sotto i piedi del nemico facendolo ballare in aria: "OPLA'!". Poi si rizza in piedi accanto a lui e
-- si STRIZZA da sola, attorcigliandosi come un asciugamano bagnato, "STRIZZ... STRIZZ..." (il cerchio
-- avvisa), finche' "SPLASH!": una fontana di acqua saponata lo spara in alto e lo lascia lento e scivoloso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(225, 200, 150)
	local SAND = Color3.fromRGB(180, 150, 100)
	local SOAP = Color3.fromRGB(200, 235, 255)
	local LEN = 6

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEIGE
				local cS = item.colors[2] or SAND
				local c = G.fxColor(item.fx, SOAP)
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = O + d * 3
				local len = math.max(4, (Vector3.new(P.X, 0, P.Z) - Vector3.new(A.X, 0, A.Z)).Magnitude)
				local L = 3.4
				local body = S.part({ shape = "Cylinder", size = Vector3.new(LEN, 2.6, 2.6), color = cB, mat = "Fabric", life = L })
				local bands = {}
				for i = 1, 3 do
					bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.75, 2.75), color = cS, mat = "Fabric", life = L })
				end
				S.part({ size = Vector3.new(3, 0.1, len), color = c, neon = true, transp = 0.6, life = 1.1, cf = CFrame.lookAt(A + d * (len / 2) + UP * 0.1, A + d * len + UP * 0.1) })
				-- pos = centro, roll = rotolamento, up = 0 sdraiata .. 1 in piedi, twist = attorcigliamento, sq = schiacciata
				local st = { pos = A, roll = 0, up = 0, twist = 0, sq = 1 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local lying = CFrame.lookAt(st.pos + UP * 1.3, st.pos + UP * 1.3 + d)
					local base = lying * CFrame.Angles(0, 0, st.up * math.pi / 2) * CFrame.new(st.up * (LEN * st.sq / 2 - 1.3), 0, 0)
					body.Size = Vector3.new(LEN * st.sq, 2.6 + (1 - st.sq) * 1.5, 2.6 + (1 - st.sq) * 1.5)
					body.CFrame = base * CFrame.Angles(st.roll, 0, 0)
					for i = 1, 3 do
						local off = (i - 2) * LEN * st.sq * 0.3
						bands[i].CFrame = base * CFrame.new(off, 0, 0) * CFrame.Angles(st.roll + st.twist * (i - 2), 0, 0) * CFrame.Angles(0, 0.25 * math.sin(st.twist + i), 0)
					end
					return S.alive(rec)
				end, L)
				S.show("label", A + UP * 5, { tx = "ROTOLA!", c = cB, size = 0.9 })
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.9, function(a)
					st.pos = A:Lerp(P, a)
					st.roll = -a * len / 1.3
				end)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "OPLA'!", c = cS, size = 1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 6, up = 16, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.up = S.ease.back(a)
							st.pos = P:Lerp(P + side * 2.5, a)
						end)
					end },
					{ 1.25, function()
						S.warn(P, 5, 0.75, c)
						S.say(P + UP * 8, "STRIZZ... STRIZZ...", cB, 0.7)
						S.anim(0.7, function(a)
							st.twist = a * 6
							st.sq = 1 - 0.35 * a
						end)
						S.show("props", P + side * 2.5 + UP * 3, { c = SOAP, n = 6, mode = "ball" })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.sq = 1.05
						S.show("label", P + UP * 8, { tx = "SPLASH!", c = c, size = 1.4 })
						S.fx("geyser", { c = SOAP, pos = P, r = 4 })
						S.show("props", P + UP * 2, { c = SOAP, c2 = Color3.new(1, 1, 1), n = 12, mode = "ball" })
						S.hit(u, P, 5, 9 * k, { knock = 12, up = 22, slow = 1.5, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.anim(0.4, function(a)
							st.twist = 6 * (1 - a)
							st.up = 1 - S.ease.bounce(a)
						end)
					end },
					{ 2.9, function()
						S.fade(body, 0.4)
						for i = 1, 3 do
							S.fade(bands[i], 0.4)
						end
					end },
				})
			end, "luffa")
		end,
	}
end
