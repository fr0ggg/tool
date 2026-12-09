-- USCITA DI SICUREZZA (stella Q, move): apri la porta verde e ricompari dall'altra parte, come sempre. In piu'
-- accanto al nemico si accende il cartello verde dell'uscita e l'OMINO BIANCO che corre... salta giu' dal
-- cartello! "DI QUA!": gli corre attorno a tutta velocita' finche' gli gira la testa (il cerchio e'
-- l'avviso), poi si ferma, indica la strada, "USCITA DA QUESTA PARTE!", e parte di scatto lungo la corsia
-- accesa travolgendolo. Alla fine risalta nel suo cartello e si rimette in posa: "CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(30, 170, 80)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SC = 1.5

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local s = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local SG = P - d * 7 + s * 3 + UP * 5
				local sign = S.part({ size = Vector3.new(5, 2.6, 0.4), color = cG, neon = true, cf = S.face(SG, -d), life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * SC, color = cW, life = L })
				local limbs = {}
				for i = 1, 5 do
					limbs[i] = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cW, life = L })
				end
				-- O: piedi dell'omino; f: dove guarda; run: passo (gira le gambe); point: braccio alzato
				local st = { O = SG - d * 0.5 - UP * 1.2, f = s, run = 0, spd = 0, point = 0, stop = false }
				S.loop(function(dt, t)
					if st.stop or not head.Parent then
						return false
					end
					st.run = st.run + dt * st.spd
					local O, f = st.O, st.f
					local hip = O + UP * 1.3 * SC
					local neck = hip + UP * 1.2 * SC + f * 0.35 * SC
					head.CFrame = CFrame.new(neck + UP * 0.55 * SC + f * 0.15 * SC)
					bar(limbs[1], hip, neck, 0.45 * SC)
					local sw = math.sin(st.run)
					bar(limbs[2], hip, O + f * sw * 0.8 * SC + UP * math.max(0, -sw) * 0.4 * SC, 0.38 * SC)
					bar(limbs[3], hip, O - f * sw * 0.8 * SC + UP * math.max(0, sw) * 0.4 * SC, 0.38 * SC)
					local sh = neck - f * 0.1 * SC
					bar(limbs[4], sh, sh - f * sw * 0.7 * SC - UP * 0.7 * SC, 0.32 * SC)
					local up = st.point
					bar(limbs[5], sh, sh + f * (sw * 0.7 * (1 - up) + up * 0.9) * SC + UP * (-0.7 + up * 1.4) * SC, 0.32 * SC)
					return u.alive
				end, L)
				S.say(sign, "DI QUA!", cW, 0.7)
				-- salta giu' dal cartello
				local from = st.O
				local land = P - d * 4
				S.anim(0.35, function(a)
					st.O = from:Lerp(land, a) + UP * math.sin(a * math.pi) * 2
				end)
				S.warn(P, 4.5, 0.75, c)
				S.seq({
					{ 0.35, function()
						st.spd = 26
						local ang0 = math.atan2(-d.Z, -d.X)
						S.anim(0.9, function(a)
							local an = ang0 + a * 4 * math.pi
							local o = Vector3.new(math.cos(an), 0, math.sin(an))
							st.O = P + o * 4
							st.f = Vector3.new(-o.Z, 0, o.X)
						end)
						S.show("ring", P, { c = cG, r = 4 })
						S.show("label", P + UP * 7, { tx = "ZOOM ZOOM!", c = cW, size = 0.8 })
					end },
					{ 0.8, function()
						if not u.alive then
							return
						end
						local n, list = S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "@", c = cW, mode = "orbit", n = 3, r = 2 })
					end },
					{ 1.25, function()
						st.spd = 0
						st.O = P - d * 4
						st.f = d
						S.anim(0.2, function(a)
							st.point = a
						end)
						S.say(head, "USCITA DA QUESTA PARTE!", cG, 0.8)
						local mid = P + d * 3 + UP * 0.1
						S.part({ size = Vector3.new(4, 0.1, 15), color = c, neon = true, transp = 0.6, cf = S.face(mid, d), life = 0.7 })
						S.warn(P, 3, 0.65, c)
					end },
					{ 1.9, function()
						if not u.alive then
							return
						end
						st.point = 0
						st.spd = 40
						local seen = {}
						local A, B = P - d * 4, P + d * 10
						local prev = A + UP * 2.5
						S.anim(0.35, function(a)
							st.O = A:Lerp(B, a)
							local now = st.O + UP * 2.5
							S.sweep(u, prev, now, 2.5, 7 * k, { knock = 24, up = 8, fx = item.fx, bag = bag }, seen)
							prev = now
						end)
						S.show("label", P + UP * 6, { tx = "SFRRR!", c = cW, size = 1.2 })
					end },
					{ 2.3, function()
						st.spd = 0
						local a0 = st.O
						S.anim(0.4, function(a)
							st.O = a0:Lerp(SG - d * 0.5 - UP * 1.2, a) + UP * math.sin(a * math.pi) * 4
						end)
					end },
					{ 2.75, function()
						st.f = s
						S.show("label", SG + UP * 2.5, { tx = "CLIC!", c = cG, size = 1 })
						S.show("sparkle", SG, { c = cW, n = 6 })
					end },
					{ 2.9, function()
						st.stop = true
						S.fade(sign, 0.3)
						S.fade(head, 0.3)
						for i = 1, 5 do
							S.fade(limbs[i], 0.3)
						end
					end },
				})
			end, "uscita_sicurezza")
		end,
	}
end
