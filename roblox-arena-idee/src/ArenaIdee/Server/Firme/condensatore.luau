-- CONDENSATORE (stella L, bomb): un condensatore gigante, un barattolo con due gambette di filo, trotterella
-- verso il nemico: "CARICO... CARICO...". Si pianta li' vicino, la sua finestrella si riempie di luce
-- mentre lui si gonfia e ronza (il cerchio e la barra sono l'avviso). Al 100% fa un saltello e "SCARICA!":
-- un anello di fulmini stordisce chi e' vicino. Poi crolla a terra afflosciato, a pancia all'aria: "...SCARICO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 110, 230)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local SPARK = Color3.fromRGB(140, 230, 255)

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
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cS = item.colors[2] or SILVER
			local c = G.fxColor(item.fx, SPARK)
			local H = 3.6 * z
			local LEG = 1.6 * z
			local ok, m = pcall(S.model, item, { height = H })
			local body = ok and m or S.part({ shape = "Cylinder", size = Vector3.new(H, 2.4 * z, 2.4 * z), color = item.colors[1] or BLUE })
			S.remove(body, 4)
			local win = S.part({ size = Vector3.new(0.9 * z, 0.1, 0.25), color = c, neon = true, life = 4 })
			local legs = {}
			for i = 1, 2 do
				legs[i] = S.part({ shape = "Cylinder", size = Vector3.new(LEG, 0.22, 0.22), color = cS, mat = "Metal", life = 4 })
			end
			local start = S.ground(G.pos(u) + S.dir(u) * 4)
			local st = { pos = start, face = S.dir(u), swing = 0, charge = 0, puff = 1, tilt = 0, hop = 0, on = true }
			local function bodyCF()
				return CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.new(0, st.hop, 0) * CFrame.Angles(st.tilt, 0, 0)
			end
			S.loop(function(dt, t)
				if not (st.on and body.Parent) then
					return false
				end
				local cf = bodyCF()
				local hum = (st.charge > 0) and math.sin(t * 70) * 0.06 * st.charge or 0
				S.place(body, cf * CFrame.new(hum, LEG, 0))
				for i = 1, 2 do
					local sx = (i == 1) and -0.55 or 0.55
					local sw = st.swing * ((i == 1) and 1 or -1)
					legs[i].CFrame = cf * CFrame.new(sx * z, LEG, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -LEG / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				-- la finestrella si riempie dal basso
				local h = 0.1 + (H * 0.7) * st.charge
				win.Size = Vector3.new(0.9 * z, h, 0.25)
				win.CFrame = cf * CFrame.new(0, LEG + H * 0.15 + h / 2, -1.25 * z)
				return t < 4
			end, 4)
			S.say(body, "CARICO... CARICO...", c, 0.9)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and body.Parent) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(st.pos, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				st.face = d
				local Q = S.ground(P - d * 2.5)
				local from = st.pos
				local T = math.clamp((Q - from).Magnitude / 28, 0.5, 1.1)
				local R = math.clamp(((item.p and item.p.radius) or 10) * 0.8, 6, 9) * z
				S.anim(T, function(a)
					st.pos = from:Lerp(Q, a)
					st.swing = math.sin(a * T * 22) * 0.7
					st.hop = math.abs(math.sin(a * T * 22)) * 0.3
				end, function()
					st.swing = 0
					st.hop = 0
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, R, 1.0, c)
					S.show("meter", Q + UP * (H + 6), { tx = "CARICA", c = c, dur = 0.95 })
					S.say(body, "BZZZZ...", c, 0.8)
					S.anim(0.95, function(a)
						st.charge = a
					end)
					if body:IsA("Model") then
						S.grow(body, 1, 1.25, 0.95)
					end
					S.seq({
						{ 0.5, function()
							S.show("sparkle", Q + UP * (H + 2), { c = c, n = 8 })
						end },
						{ 0.85, function()
							S.anim(0.15, function(a)
								st.hop = math.sin(a * math.pi) * 2.5
							end)
						end },
						{ 1.0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 8, { tx = "SCARICA!", c = c, size = 1.4 })
							S.show("ring", P + UP, { c = c, r = R, n = 2 })
							S.show("flash", P, { c = c, r = R + 8 })
							for i = 1, 6 do
								local a = i * math.pi / 3
								S.fx("bolt", { c = c, from = Q + UP * (H + LEG), to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R })
							end
							S.hit(u, P, R, 13 * k, { knock = 18, up = 6, stun = 1, fx = item.fx, bag = rec })
							st.charge = 0
						end },
						{ 1.25, function()
							S.say(body, "...SCARICO.", cS, 1)
							S.anim(0.35, function(a)
								st.tilt = S.ease.bounce(a) * (math.pi / 2)
							end)
						end },
						{ 2.3, function()
							S.fade(body, 0.4)
							S.fade(win, 0.3)
							S.fade(legs[1], 0.3)
							S.fade(legs[2], 0.3)
						end },
						{ 2.8, function()
							st.on = false
						end },
					})
				end)
			end, "condensatore")
		end,
	}
end
