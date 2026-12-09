-- PUPAZZO A MOLLA (stella H, trap): le scatole a sorpresa si posano come sempre. In piu' una scatola
-- gigante saltella verso il nemico mentre la manovella gira da sola ("TIN... TIN... TIN..."), e a terra
-- si accende la corsia. Poi il coperchio salta: "SORPRESA!" e il pagliaccio parte di lato sulla molla
-- come un pugno, colpisce e confonde. Resta li' a dondolare ridendo ("IH IH IH!") e torna nella scatola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 230, 210)
	local NOSE = Color3.fromRGB(230, 40, 40)
	local INK = Color3.fromRGB(25, 25, 30)
	local STEEL = Color3.fromRGB(190, 195, 205)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c1 = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c2 = item.colors[2] or Color3.fromRGB(255, 210, 40)
			local c = G.fxColor(item.fx, c2)
			local B = 2.6 * sz
			local st = { pos = S.ground(G.pos(u) + dir * 4), d = dir, h = 0, ext = 0, wob = 0, crank = 0 }
			local box = S.part({ size = Vector3.new(B, B, B), color = c1, life = 3.6 })
			local crank = S.part({ size = Vector3.new(0.3, 0.3, 1.2) * sz, color = c2, mat = "Metal", life = 3.6 })
			local lid = S.lid(box, { size = Vector3.new(B, 0.3, B), pos = Vector3.new(0, B / 2 + 0.15, 0), hinge = Vector3.new(0, 0, B / 2), color = c2 })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = SKIN, life = 3.6 })
			local nose = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * sz, color = NOSE, life = 3.6 })
			local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3) * sz, color = INK, life = 3.6 })
			local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3) * sz, color = INK, life = 3.6 })
			local coil = {}
			for i = 1, 4 do
				coil[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.3, 0.3), color = STEEL, mat = "Metal", life = 3.6 })
			end
			S.loop(function(dt, t)
				if not box.Parent then
					return false
				end
				local cf = S.face(st.pos + UP * (B / 2 + st.h), st.d)
				box.CFrame = cf
				st.crank = st.crank + dt * 8
				crank.CFrame = cf * CFrame.new(B / 2 + 0.2, 0, 0) * CFrame.Angles(st.crank, 0, 0) * CFrame.new(0, 0, 0.4 * sz)
				local top = cf.Position + UP * (B / 2 - 0.6)
				local tip = top - UP * 1.2
				if st.out then
					tip = top:Lerp(st.P + UP * 2.2, st.ext) + UP * (0.9 * (1 - st.ext))
				end
				local side = cf.RightVector * math.sin(t * 18) * 1.3 * st.wob
				tip = tip + side
				local prev = top
				for i = 1, 4 do
					local p = top:Lerp(tip, i / 4) + cf.RightVector * ((i % 2 == 0) and 0.35 or -0.35) * (1 - st.ext * 0.5)
					local len = (p - prev).Magnitude
					if len > 0.05 then
						coil[i].Size = Vector3.new(len, 0.3, 0.3)
						coil[i].CFrame = CFrame.lookAt((p + prev) / 2, p) * CFrame.Angles(0, math.rad(90), 0)
					end
					prev = p
				end
				local hc = S.face(tip + UP * 0.6 * sz, st.d)
				head.CFrame = hc
				nose.CFrame = hc * CFrame.new(0, 0, -0.9 * sz)
				eyeL.CFrame = hc * CFrame.new(-0.4 * sz, 0.35 * sz, -0.75 * sz)
				eyeR.CFrame = hc * CFrame.new(0.4 * sz, 0.35 * sz, -0.75 * sz)
				if math.floor(t * 10) ~= math.floor((t - dt) * 10) then
					local e3 = S.enemy(u, 80)
					print("DBGT", string.format("%.2f", t), tostring(G.pos(u)), e3 and tostring(G.pos(e3)) or "nil")
				end
				return t < 3.5
			end, 3.6)
			S.seq({
				-- la scatola saltella verso il nemico (lo insegue), la manovella suona
				{ 0.2, function()
					for i = 1, 3 do
						G.after((i - 1) * 0.27, function()
							if not (S.alive(rec) and u.alive and box.Parent) then
								return
							end
							local e = S.enemy(u, 60)
							local P = S.ground(e and G.pos(e) or (st.pos + st.d * 16))
							local d = G.flatDir(st.pos, P)
							if d.Magnitude > 0.1 then
								st.d = d
							end
							local a0 = st.pos
							local a1 = a0
							if (P - a0).Magnitude > 8 then
								a1 = a0:Lerp(P - st.d * 6, 0.5 + 0.25 * (i - 1))
							end
							S.show("label", box.Position + UP * 3, { tx = "TIN", c = c2, size = 0.5 + i * 0.15 })
							S.anim(0.25, function(a)
								st.pos = a0:Lerp(a1, a)
								st.h = 3 * 4 * a * (1 - a)
							end)
						end, "pupazzo salto")
					end
				end },
				-- mira bloccata: corsia e cerchio
				{ 1.0, function()
					if not (S.alive(rec) and u.alive and box.Parent) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (st.pos + st.d * 10))
					local d = G.flatDir(st.pos, P)
					if d.Magnitude > 0.1 then
						st.d = d
					end
					st.P = P
					print("DBGL", G.now(), tostring(P), tostring(st.pos), tostring(G.pos(u)))
					S.warn(P, 3.5 * sz, 0.65, c)
					local len = (P - st.pos).Magnitude + 3
					S.part({ size = Vector3.new(2.4 * sz, 0.1, len), color = c, neon = true, transp = 0.55, life = 0.65,
						cf = S.face(st.pos + st.d * (len / 2) + UP * 0.08, st.d) })
				end },
				-- SORPRESA!
				{ 1.65, function()
					if not (st.P and S.alive(rec) and u.alive and box.Parent) then
						return
					end
					lid:open(0.15, 160)
					st.out = true
					S.show("label", st.P + UP * 6, { tx = "SORPRESA!", c = c, size = 1.3 })
					S.anim(0.12, function(a)
						st.ext = a
					end, function()
						local top = box.Position + UP * (B / 2 - 0.6)
						local e2 = S.enemy(u, 80)
						print("DBG", G.now(), tostring(st.P), tostring(top), e2 and tostring(G.pos(e2)) or "nil", tostring(G.pos(u)))
						local hits = S.sweep(u, top, st.P + UP * 2.2, 3 * sz, 9 * k, { knock = 45, up = 20, fx = item.fx, bag = rec }, {})
						for i = 1, #hits do
							S.status(hits[i], "confuse", 1.5)
						end
						S.fx("pop", { c = c2, pos = st.P + UP * 2, r = 3 })
						st.wob = 1
						S.say(head, "IH IH IH!", c1, 0.9)
					end)
				end },
				{ 2.7, function()
					if not box.Parent then
						return
					end
					st.wob = 0
					S.anim(0.2, function(a)
						st.ext = 1 - a
					end, function()
						lid:close(0.12)
					end)
				end },
				{ 3.05, function()
					if box.Parent then
						S.fx("poof", { c = c1, pos = box.Position, r = 3 })
						S.fade(box, 0.4)
					end
				end },
			})
		end,
	}
end
