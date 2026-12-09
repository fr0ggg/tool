-- ESTINZIONE (stella R, strike): dal cielo scende piano piano un METEORITE gigante... con una faccia
-- imbarazzata: "OPS!". Sotto, attorno al nemico, tre dinosauri cuccioli alzano la testa, "?!", si guardano,
-- salutano tutti insieme, "NOI NON CI ESTINGUIAMO!", e se ne vanno saltellando fuori dal grande cerchio d'avviso.
-- Il meteorite atterra sul nemico come una palla di gomma, "BOING!", rimbalza ancora una volta poco piu'
-- in la' ("BOING!", altro cerchio), poi arrossisce, "OPS! SCUSATE!", e torna su in cielo tutto mortificato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(110, 95, 90)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(30, 30, 35)
	local BLUSH = Color3.fromRGB(255, 130, 140)
	local DINOS = {
		{ "brachio", Color3.fromRGB(120, 200, 120) },
		{ "triceratops", Color3.fromRGB(240, 170, 90) },
		{ "stego", Color3.fromRGB(130, 170, 240) },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[2] or ROCK
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 160, 80))
				local e = S.enemy(u, 60)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 3.5 * math.clamp(item.size or 1, 0.7, 1.6)
				local L = 4.2
				local rock = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cR, mat = "Slate", life = L })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.4, 0.6), color = WHITE, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.4, 0.6), color = WHITE, life = L })
				local pupL = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.6, 0.4), color = INK, life = L })
				local pupR = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.6, 0.4), color = INK, life = L })
				local mouth = S.part({ size = Vector3.new(1.2, 0.25, 0.3), color = INK, life = L })
				local st = { pos = P + UP * 60 - d * 25, squash = 1, blush = 0 }
				local look = -d
				S.loop(function(dt, t)
					if not rock.Parent then
						return false
					end
					local sq = st.squash
					rock.Size = Vector3.new(R * 2 / math.sqrt(sq), R * 2 * sq, R * 2 / math.sqrt(sq))
					local cf = CFrame.lookAt(st.pos, st.pos + look)
					rock.CFrame = cf
					local fy = R * 0.25 * sq
					eyeL.CFrame = cf * CFrame.new(-0.8, fy, -R * 0.85)
					eyeR.CFrame = cf * CFrame.new(0.8, fy, -R * 0.85)
					local wob = math.sin(t * 7) * 0.15
					pupL.CFrame = cf * CFrame.new(-0.8 + wob, fy + 0.3, -R * 0.85 - 0.3)
					pupR.CFrame = cf * CFrame.new(0.8 + wob, fy + 0.3, -R * 0.85 - 0.3)
					mouth.CFrame = cf * CFrame.new(0, -R * 0.3 * sq, -R * 0.9) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.2)
					mouth.Color = INK:Lerp(BLUSH, st.blush)
					return S.alive(rec)
				end, L)
				S.warn(P, R + 3, 1.7, c)
				S.show("spot", P, { c = c, r = R + 3, dur = 1.7 })
				local top = st.pos
				S.anim(1.6, function(a)
					st.pos = top:Lerp(P + UP * R, a * a)
				end)
				S.say(rock, "OPS!", WHITE, 0.9)
				-- i dinosauri cuccioli salutano e se ne vanno saltellando
				for i = 1, 3 do
					local ang = i * 2 * math.pi / 3 + 0.4
					local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local A = P + out * (R + 1.5)
					local dino = S.prop("dino", DINOS[i][1], { DINOS[i][2], WHITE }, 2.6)
					S.remove(dino, 3)
					S.place(dino, CFrame.lookAt(A, A - out))
					S.seq({
						{ 0.2, function()
							S.say(dino, "?!", WHITE, 0.4)
						end },
						{ 0.55 + i * 0.05, function()
							S.say(dino, "NOI NON CI ESTINGUIAMO!", DINOS[i][2], 0.7)
							S.pose(dino, "Tail", CFrame.Angles(0, 0.6, 0), 0.15)
						end },
						{ 0.95, function()
							if not dino.Parent then
								return
							end
							local B = A + out * 6
							S.place(dino, CFrame.lookAt(A, A + out))
							S.fly(dino, A, B, 0.4, 3, function()
								if dino.Parent then
									S.fly(dino, B, B + out * 6, 0.4, 3, function()
										if dino.Parent then
											S.fade(dino, 0.4)
										end
									end)
								end
							end)
						end },
					})
				end
				local P2 = P + d * 7
				S.seq({
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (R * 2 + 3), { tx = "BOING!", c = WHITE, size = 1.5 })
						S.fx("quake", { big = true, pos = P, r = R + 4 })
						S.show("ring", P, { c = c, r = R + 3 })
						S.show("smoke", P, { c = Color3.fromRGB(200, 190, 180), n = 10 })
						S.hit(u, P, R + 3, 14 * k, { knock = 20, up = 10, stun = 0.5, fx = item.fx, bag = rec })
						S.anim(0.12, function(a)
							st.squash = 1 - 0.45 * a
						end, function()
							S.anim(0.15, function(a)
								st.squash = 0.55 + 0.45 * a
							end)
						end)
						S.warn(P2, R + 1.5, 0.75, c)
					end },
					{ 1.85, function()
						if not rock.Parent then
							return
						end
						local from = st.pos
						S.anim(0.55, function(a)
							st.pos = from:Lerp(P2 + UP * R, a) + UP * (8 * 4 * a * (1 - a))
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P2 + UP * (R * 2 + 3), { tx = "BOING!", c = WHITE, size = 1.1 })
						S.fx("thud", { pos = P2, r = R })
						S.hit(u, P2, R + 1.5, 7 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
					end },
					{ 2.75, function()
						st.blush = 1
						look = G.flatDir(P2, O)
						S.say(rock, "OPS! SCUSATE!", BLUSH, 0.9)
						S.show("glyphs", rock, { tx = "!", c = BLUSH, n = 3, mode = "burst" })
					end },
					{ 3.3, function()
						if not rock.Parent then
							return
						end
						local from = st.pos
						S.show("sparkle", rock, { c = WHITE, n = 8 })
						S.anim(0.8, function(a)
							st.pos = from + UP * 60 * a * a
						end, function()
							for _, p in ipairs({ rock, eyeL, eyeR, pupL, pupR, mouth }) do
								if p.Parent then
									p:Destroy()
								end
							end
						end)
					end },
				})
			end, "estinzione")
		end,
	}
end
