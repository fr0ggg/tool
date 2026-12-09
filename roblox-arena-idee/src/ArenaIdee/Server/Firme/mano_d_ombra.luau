-- MANO D'OMBRA (stella M, trap): le mani nere che afferrano chi passa restano. In piu' dietro al nemico sale
-- dal suo stesso buio una grossa MANO D'OMBRA che gli fa lo scherzo della spalla: "TAP TAP" sulla spalla
-- destra... lui si gira e non c'e' nessuno ("CHI E' STATO?!"), e intanto la mano gli bussa sulla sinistra.
-- Confuso! Poi la mano sale sopra la sua testa e si apre a palmo in giu' (il cerchio e' l'avviso):
-- "PAT!", una pacca enorme che lo schiaccia, e altre due piu' piccole, "PAT! PAT!". Poi saluta e sprofonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(20, 15, 30)
	local GLOW = Color3.fromRGB(170, 120, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local ink = item.colors[1] or INK
			local c = G.fxColor(item.fx, GLOW)
			local s = 1.4 * math.clamp(item.size or 1, 0.8, 1.6)
			-- la mano: palmo, quattro dita e pollice (posizioni rispetto al polso)
			local bits = {}
			local function add(size, off, finger)
				bits[#bits + 1] = { p = S.part({ size = size * s, color = ink, transp = 0.1, life = 4.4 }), off = off, finger = finger }
			end
			add(Vector3.new(1.8, 2, 0.5), CFrame.new(0, 1 * s, 0))
			for i = 1, 4 do
				add(Vector3.new(0.38, 1.2, 0.38), CFrame.new((-0.66 + (i - 1) * 0.44) * s, 2.6 * s, 0), i == 1)
			end
			add(Vector3.new(0.38, 1, 0.38), CFrame.new(1.15 * s, 1.1 * s, 0) * CFrame.Angles(0, 0, -0.7))
			local st = { cf = CFrame.new(spot - UP * 8), tap = 0 }
			S.loop(function()
				if not (S.alive(rec) and bits[1].p.Parent) then
					return false
				end
				for i = 1, #bits do
					local b = bits[i]
					local off = b.off
					if b.finger then
						off = off * CFrame.new(0, -0.6 * s, 0) * CFrame.Angles(-st.tap, 0, 0) * CFrame.new(0, 0.6 * s, 0)
					end
					b.p.CFrame = st.cf * off
				end
				return true
			end, 4.4)
			local function moveTo(cf, t)
				local c0 = st.cf
				S.anim(t, function(a)
					st.cf = c0:Lerp(cf, S.ease.out(a))
				end)
			end
			local function tap(n)
				S.anim(0.36, function(a)
					st.tap = 0.9 * math.abs(math.sin(a * math.pi * n))
				end)
			end
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local back = P + d * 2.2
				local function shoulder(sg)
					return S.face(back + side * (1.6 * sg) + UP * 2.2, -d)
				end
				st.cf = shoulder(1) - UP * 6
				S.fx("poof", { c = ink, pos = back, r = 2 })
				moveTo(shoulder(1), 0.3)
				S.seq({
					{ 0.35, function()
						tap(2)
						S.show("label", back + side * 2 + UP * 6, { tx = "TAP TAP", c = c, size = 0.7 })
					end },
					{ 0.75, function()
						moveTo(shoulder(-1), 0.2)
						if e and e.alive then
							S.status(e, "confuse", 1.4)
							S.say(P + UP * 6, "CHI E' STATO?!", Color3.new(1, 1, 1), 0.8)
						end
					end },
					{ 1.0, function()
						tap(2)
						S.show("glyphs", P + UP * 4, { tx = "?", c = c, n = 4 })
					end },
					-- palmo in giu' sopra la testa
					{ 1.35, function()
						moveTo(S.face(P + d * (1.4 * s) + UP * 9, -d) * CFrame.Angles(math.pi / 2, 0, 0), 0.3)
						S.warn(P, 3.6, 0.75, c)
						S.say(P + UP * 11, "ADESSO...", c, 0.6)
					end },
				})
				local function pat(i, t, dmg, h)
					S.seq({
						{ t, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local top = S.face(P + d * (1.4 * s) + UP * h, -d) * CFrame.Angles(math.pi / 2, 0, 0)
							local low = S.face(P + d * (1.4 * s) + UP * 1, -d) * CFrame.Angles(math.pi / 2, 0, 0)
							st.cf = low
							S.show("label", P + UP * 6, { tx = "PAT!", c = c, size = 1.4 - i * 0.25 })
							S.fx("thud", { pos = P, r = 3 })
							S.hit(u, P, 3.6, dmg * k, { knock = 4, stun = (i == 1) and 0.8 or nil, fx = item.fx, bag = rec })
							moveTo(top, 0.15)
						end },
					})
				end
				pat(1, 2.1, 8, 4)
				pat(2, 2.4, 3, 4)
				pat(3, 2.7, 3, 6)
				S.seq({
					{ 3.0, function()
						moveTo(S.face(back + UP * 2, -d), 0.25)
					end },
					{ 3.3, function()
						if bits[1].p.Parent then
							S.say(bits[1].p, "CIAO CIAO!", c, 0.7)
						end
						S.anim(0.9, function(a)
							st.cf = S.face(back + UP * (2 - 7 * a * a), -d) * CFrame.Angles(0, 0, 0.4 * math.sin(a * 12))
						end)
					end },
				})
			end, "mano d'ombra")
		end,
	}
end
