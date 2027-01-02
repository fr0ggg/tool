-- SCATOLA DELLA PIZZA (stella R, throw): la scatola lanciata come un frisbee resta. In piu' un cartone
-- gigante atterra accanto al nemico, "TUMP!", e alza piano il coperchio: "...VUOTA?!". Offeso, salta
-- verso di lui e chiude il coperchio come una bocca, "CLAP!", due volte (ogni salto ha il suo cerchio).
-- Alla fine si spalanca, "CHI HA MANGIATO LA PIZZA?!", e gli tira addosso l'unica cosa rimasta: la crosta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(200, 160, 105)
	local CRUST = Color3.fromRGB(225, 170, 90)
	local W = 4.6

	-- niente scottature: la pizza qui dentro e' gia' fredda (togli "fire" dagli effetti)
	local function cool(item)
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		c.fx = fx
		return c
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = cool(rec.item)
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or CARD
				local cR = item.colors[2] or Color3.fromRGB(210, 40, 40)
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local box = S.part({ size = Vector3.new(W, 0.7, W), color = cB, mat = "Cardboard", life = L })
				local lid = S.part({ size = Vector3.new(W, 0.2, W), color = cB, mat = "Cardboard", life = L })
				local band = S.part({ size = Vector3.new(W + 0.05, 0.25, 0.6), color = cR, life = L })
				local st = { pos = G.pos(u) + UP * 4, face = P, open = 0 }
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					local fd = G.flatDir(st.pos, st.face)
					if fd.Magnitude < 0.1 then
						fd = d
					end
					local f = CFrame.lookAt(st.pos, st.pos + fd)
					box.CFrame = f
					local lf = f * CFrame.new(0, 0.4, W / 2) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 0, -W / 2)
					lid.CFrame = lf
					band.CFrame = lf * CFrame.new(0, 0.05, 0)
					return S.alive(rec)
				end, L)
				local Q = S.ground(P + side * 5) + UP * 0.35
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(Q, a) + UP * math.sin(a * math.pi) * 5
				end, function()
					S.show("label", Q + UP * 3, { tx = "TUMP!", c = cB, size = 0.8 })
				end)
				-- un salto con morso: avviso, balzo, coperchio che si chiude
				local function chomp(t0)
					local T = P
					S.seq({
						{ t0, function()
							if e and e.alive then
								T = S.ground(G.pos(e))
							end
							S.warn(T, 3.2, 0.6, c)
							st.face = T
							S.anim(0.3, function(a)
								st.open = 1.6 * a
							end)
						end },
						{ t0 + 0.4, function()
							local p0 = st.pos
							S.anim(0.2, function(a)
								st.pos = p0:Lerp(T + UP * 0.35, a) + UP * math.sin(a * math.pi) * 3
							end)
						end },
						{ t0 + 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							st.open = 0
							S.show("label", T + UP * 5, { tx = "CLAP!", c = cR, size = 1.1 })
							S.hit(u, T, 3.2, 5 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = rec })
						end },
					})
				end
				S.seq({
					{ 0.5, function()
						st.face = P
						S.anim(0.4, function(a)
							st.open = 0.5 * a
						end)
						S.show("glyphs", Q + UP * 3, { tx = "?", c = cB, n = 3, dur = 0.8 })
						S.say(Q + UP * 2, "...VUOTA?!", cB, 0.7)
					end },
				})
				chomp(0.95)
				chomp(1.75)
				local crust = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.7, 2.4), color = CRUST, life = L, cf = CFrame.new(P - UP * 30) })
				S.seq({
					{ 2.45, function()
						S.anim(0.2, function(a)
							st.open = 2.1 * a
						end)
						S.say(st.pos + UP * 4, "CHI HA MANGIATO LA PIZZA?!", cR, 0.9)
						local T = P
						if e and e.alive then
							T = S.ground(G.pos(e))
						end
						S.warn(T, 3, 0.65, CRUST)
						G.after(0.25, function()
							if not (S.alive(rec) and u.alive and crust.Parent) then
								return
							end
							S.fly(crust, st.pos + UP * 1.5, T + UP * 2.5, 0.4, 4, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", T + UP * 5, { tx = "TOC!", c = CRUST, size = 1.2 })
								S.hit(u, T, 3, 6 * k, { knock = 10, up = 10, fx = item.fx, bag = rec })
								S.fly(crust, crust.Position, S.ground(T + d * 3) + UP * 0.3, 0.35, 2, function()
									S.fade(crust, 0.4)
								end, 2)
							end, 3)
						end, "scatola crosta")
					end },
					{ 3.3, function()
						st.open = 0
						S.fade(box, 0.4)
						S.fade(lid, 0.4)
						S.fade(band, 0.4)
					end },
				})
			end, "scatola_pizza")
		end,
	}
end
