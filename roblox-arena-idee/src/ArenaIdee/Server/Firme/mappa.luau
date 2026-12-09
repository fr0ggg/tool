-- MAPPA (stella R, strike): il getto di terra che schizza su dal punto segnato resta. In piu' sotto il nemico si
-- srotola una mappa inventata, l'ISOLA DEGLI SCARABOCCHI, col mare a onde disegnate e nell'angolo il
-- MOSTRICIATTOLO di carta della legenda. Lui si stacca dal foglio: tre gobbe di carta nuotano in cerchio attorno al nemico (il bordo del mare
-- e' l'avviso), "BLUB BLUB", sempre piu' strette, e gli pizzicano i piedi. Poi la testa spunta proprio sotto di
-- lui con uno spruzzo di carta, "SPLASH!", e lo lancia in aria. Il mostriciattolo saluta e torna nella legenda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 225, 185)
	local SEA = Color3.fromRGB(120, 190, 230)
	local LAND = Color3.fromRGB(150, 200, 110)
	local MONSTER = Color3.fromRGB(90, 200, 170)
	local EYE = Color3.fromRGB(255, 255, 255)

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
			local k = S.mul(item)
			local cP = item.colors[1] or PAPER
			local cM = MONSTER
			local c = G.fxColor(item.fx, SEA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local sheet = S.part({ size = Vector3.new(13, 0.12, 0.2), color = cP, life = L })
				local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1, 1), color = SEA, life = L })
				local isle = S.part({ size = Vector3.new(2.2, 0.16, 1.6), color = LAND, life = L })
				local humps = {}
				for i = 1, 3 do
					humps[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cM, transp = 1, life = L })
				end
				local neck = S.part({ size = Vector3.new(1.4, 4, 1.4), color = cM, transp = 1, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 2.6), color = cM, transp = 1, life = L })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = EYE, transp = 1, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = EYE, transp = 1, life = L })
				local st = { roll = 0, sea = 1, swim = false, r = 5, ang = 0, head = -5 }
				local F = CFrame.lookAt(P + UP * 0.06, P + UP * 0.06 + d)
				S.loop(function(dt, t)
					if not sheet.Parent then
						return false
					end
					sheet.Size = Vector3.new(13, 0.12, 0.2 + 12.8 * st.roll)
					sheet.CFrame = F * CFrame.new(0, 0, 6.5 * (1 - st.roll))
					sea.Size = Vector3.new(0.14, st.sea, st.sea)
					sea.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
					isle.CFrame = F * CFrame.new(4.6, 0.1, 4.6) * CFrame.Angles(0, 0.4, 0)
					if st.swim then
						st.ang = st.ang + dt * 3.2
						for i = 1, 3 do
							local a = st.ang - i * 0.55
							local o = Vector3.new(math.cos(a), 0, math.sin(a))
							humps[i].Transparency = 0
							humps[i].CFrame = CFrame.new(P + o * st.r + UP * (0.1 + 0.25 * math.sin(t * 9 + i)))
						end
					end
					local H = P + UP * st.head
					neck.CFrame = CFrame.new(H + UP * 2)
					head.CFrame = CFrame.lookAt(H + UP * 4.6, H + UP * 4.6 - d)
					eyeL.CFrame = head.CFrame * CFrame.new(-0.6, 0.5, -1)
					eyeR.CFrame = head.CFrame * CFrame.new(0.6, 0.5, -1)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.roll = S.ease.out(a)
				end, function()
					S.anim(0.25, function(a)
						st.sea = 1 + 9.5 * a
					end)
				end)
				S.say(P + UP * 6, "ISOLA DEGLI SCARABOCCHI", cP, 0.9)
				S.warn(P, 5, 1.0, c)
				S.seq({
					{ 0.45, function()
						st.swim = true
						S.say(P + side * 5 + UP * 3, "BLUB BLUB", cM, 0.8)
						S.anim(0.9, function(a)
							st.r = 5 - 3.5 * a
						end)
					end },
					{ 1.05, function()
						if S.alive(rec) and u.alive then
							S.show("smoke", P, { c = SEA, n = 4 })
							S.hit(u, P, 5, 3 * k, { knock = 2, slow = 1, fx = item.fx, bag = rec })
						end
					end },
					{ 1.45, function()
						st.swim = false
						for i = 1, 3 do
							S.fade(humps[i], 0.2)
						end
						S.warn(P, 3, 0.65, c)
						S.show("label", P + UP * 4, { tx = "!", c = cM, size = 1.2 })
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for _, p in ipairs({ neck, head, eyeL, eyeR }) do
							p.Transparency = 0
						end
						S.anim(0.2, function(a)
							st.head = -5 + 5 * S.ease.back(a)
						end)
						S.show("label", P + UP * 8, { tx = "SPLASH!", c = SEA, size = 1.3 })
						S.show("confetti", P + UP * 2, { c = SEA, c2 = Color3.new(1, 1, 1), n = 10 })
						S.fx("geyser", { c = SEA, pos = P, r = 3 })
						S.hit(u, P, 3, 8 * k, { knock = 4, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.55, function()
						S.say(head, "TORNO NELLA LEGENDA!", cM, 0.6)
						S.anim(0.4, function(a)
							st.head = -5 * a
						end)
					end },
					{ 3.0, function()
						for _, p in ipairs({ sheet, sea, isle, neck, head, eyeL, eyeR }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "mappa")
		end,
	}
end
