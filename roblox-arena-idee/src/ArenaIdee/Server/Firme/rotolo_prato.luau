-- ROTOLO DI PRATO (stella Q, strike): lo strattone che fa inciampare tutti in fila resta. In piu' vicino al
-- nemico un secondo rotolo si srotola da solo in una striscia di prato fresco. In fondo alla striscia l'erba
-- si gonfia: c'e' un BOZZO che scappa sotto il prato e corre dritto verso il nemico ("CHI C'E' LA' SOTTO?",
-- il cerchio e' l'avviso) e gli sbuca sotto i piedi, "BUMP!". Poi il prato si riarrotola di colpo,
-- "STRAPPO!", e fa inciampare chi c'e' sopra. Dal rotolo salta fuori il colpevole, un pallone perso: "SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(90, 175, 70)
	local SOIL = Color3.fromRGB(120, 85, 55)
	local BALL = Color3.fromRGB(240, 70, 60)
	local HALF = 7
	local WIDE = 4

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
			local cG = item.colors[1] or GRASS
			local cS = item.colors[2] or SOIL
			local c = G.fxColor(item.fx, cG)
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
				-- la striscia va di traverso, da A a B, e passa sotto il nemico
				local s = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(P - s * HALF)
				local B = S.ground(P + s * HALF)
				local L = 3.7
				local strip = S.part({ size = Vector3.new(WIDE, 0.25, 0.1), color = cG, mat = "Grass", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(WIDE + 0.2, 2.2, 2.2), color = cG, mat = "Grass", life = L })
				local core = S.part({ shape = "Cylinder", size = Vector3.new(WIDE + 0.3, 1, 1), color = cS, life = L })
				local lump = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), color = cG, mat = "Grass", transp = 1, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = BALL, transp = 1, life = L })
				-- st.a / st.b = dove comincia e finisce il prato steso (0..1 da A a B); st.r = dov'e' il rotolo
				local st = { a = 0, b = 0, r = 0, dia = 2.2, lump = nil }
				S.loop(function(dt, t)
					if not strip.Parent then
						return false
					end
					local len = (st.b - st.a) * HALF * 2
					if len > 0.05 then
						local mid = A:Lerp(B, (st.a + st.b) / 2)
						strip.Transparency = 0
						strip.Size = Vector3.new(WIDE, 0.25, len)
						strip.CFrame = CFrame.lookAt(mid + UP * 0.12, mid + UP * 0.12 + s)
					else
						strip.Transparency = 1
					end
					local rp = A:Lerp(B, st.r) + UP * st.dia / 2
					local spin = st.r * 14
					local rcf = CFrame.lookAt(rp, rp + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(spin, 0, 0)
					roll.Size = Vector3.new(WIDE + 0.2, st.dia, st.dia)
					roll.CFrame = rcf
					core.Size = Vector3.new(WIDE + 0.3, st.dia * 0.45, st.dia * 0.45)
					core.CFrame = rcf
					if st.lump then
						lump.Transparency = 0
						lump.CFrame = CFrame.new(st.lump + UP * (0.3 + math.abs(math.sin(t * 16)) * 0.3))
					else
						lump.Transparency = 1
					end
					return true
				end, L)
				-- si srotola da A a B
				S.anim(0.6, function(a)
					st.b = a
					st.r = a
					st.dia = 2.2 - 1.2 * a
				end, function()
					roll.Transparency = 1
					core.Transparency = 1
				end)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.lump = B
						S.show("label", B + UP * 3, { tx = "?", c = cG, size = 1 })
						S.say(P + UP * 6, "CHI C'E' LA' SOTTO?", cG, 0.7)
						S.warn(P, 3, 0.8, c)
						S.anim(0.8, function(a)
							st.lump = B:Lerp(P, a) + d * math.sin(a * math.pi * 5) * 0.6
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "BUMP!", c = cG, size = 1.1 })
						S.hit(u, P, 3, 4 * k, { knock = 3, up = 18, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.2, 0.7, c)
						S.warn(A:Lerp(P, 0.5), 2.4, 0.7, c)
						S.warn(B:Lerp(P, 0.5), 2.4, 0.7, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						roll.Transparency = 0
						core.Transparency = 0
						S.show("label", P + UP * 6, { tx = "STRAPPO!", c = cG, size = 1.3 })
						local seen = {}
						local last = A
						S.anim(0.4, function(a)
							st.a = a
							st.r = a
							st.dia = 1 + 1.2 * a
							local q = A:Lerp(B, a)
							if st.lump and (q - A).Magnitude >= (st.lump - A).Magnitude then
								st.lump = nil
							end
							if u.alive then
								S.sweep(u, last + UP, q + UP, 2.6, 6 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = rec }, seen)
							end
							last = q
						end, function()
							-- il colpevole: un pallone perso che rimbalza fuori
							ball.Transparency = 0
							local b0 = B + UP * 1.5
							local b1 = S.ground(B + s * 5)
							S.anim(0.6, function(a)
								ball.CFrame = CFrame.new(b0:Lerp(b1, a) + UP * (math.abs(math.sin(a * math.pi * 2)) * 3 + 0.8))
							end)
							S.say(b1 + UP * 3, "SCUSATE!", BALL, 0.7)
						end)
					end },
					{ 3.3, function()
						for _, p in ipairs({ strip, roll, core, lump, ball }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "rotolo_prato")
		end,
	}
end
