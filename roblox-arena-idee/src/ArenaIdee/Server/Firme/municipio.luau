-- MUNICIPIO (stella T, uproot): strappi il palazzo del comune e glielo tiri, come sempre. In piu' attorno al
-- nemico spuntano dal selciato tre porte d'ufficio con la targhetta: "UFFICIO A", "B" e "C". Si apre la prima:
-- "NON E' QUI: UFFICIO B!" e la porta lo spinge verso l'altra (ogni spinta ha il suo cerchio). La seconda:
-- "SERVE UN MODULO: UFFICIO C!". La terza si spalanca piu' forte di tutte: "TORNI DOMANI!", e lo spedisce
-- lontano. Poi le tre porte si chiudono insieme, "SBAM SBAM SBAM!", e tornano sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(225, 205, 160)
	local RED = Color3.fromRGB(170, 50, 45)
	local DARK = Color3.fromRGB(45, 35, 30)
	local BRASS = Color3.fromRGB(230, 190, 70)
	local NAMES = { "UFFICIO A", "UFFICIO B", "UFFICIO C" }
	local LINES = { "NON E' QUI: UFFICIO B!", "SERVE UN MODULO: UFFICIO C!", "TORNI DOMANI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BEIGE
				local cR = item.colors[2] or RED
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local doors = {}
				for i = 1, 3 do
					local an = (i - 1) * math.pi * 2 / 3
					local o = d * math.cos(an) + Vector3.new(-d.Z, 0, d.X) * math.sin(an)
					doors[i] = {
						o = o,
						pos = P + o * 6,
						frame = S.part({ size = Vector3.new(3.8, 5.8, 0.4), color = DARK, life = L }),
						panel = S.part({ size = Vector3.new(3, 5, 0.3), color = cR, mat = "Wood", life = L }),
						knob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BRASS, mat = "Metal", life = L }),
						sign = S.part({ size = Vector3.new(2.6, 0.7, 0.2), color = cB, life = L }),
						open = 0,
					}
				end
				local st = { y = -6.5, gone = false }
				S.loop(function(dt, tt)
					if st.gone or not doors[1].frame.Parent then
						return false
					end
					for i = 1, 3 do
						local dr = doors[i]
						local cf = S.face(dr.pos + UP * (2.6 + st.y), -dr.o)
						dr.frame.CFrame = cf * CFrame.new(0, 0.3, 0.3)
						local pc = cf * CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, dr.open, 0) * CFrame.new(1.5, 0, 0)
						dr.panel.CFrame = pc
						dr.knob.CFrame = pc * CFrame.new(1.1, 0, -0.3)
						dr.sign.CFrame = cf * CFrame.new(0, 3.4, 0.1)
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.y = -6.5 * (1 - S.ease.back(a))
				end, function()
					for i = 1, 3 do
						S.say(doors[i].sign, NAMES[i], cB, 0.8)
					end
				end)
				-- una porta per volta: avviso dove sta il nemico adesso, poi la porta si spalanca e lo spinge via
				local function office(i, delay, dmg, knock, up)
					local lk = { Q = P }
					G.after(delay, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						lk.Q = P
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 14 then
							lk.Q = S.ground(G.pos(e))
						end
						S.warn(lk.Q, 3.5, 0.6, c)
						local dr = doors[i]
						S.anim(0.12, function(a)
							dr.open = 0.15 * a
						end)
						G.after(0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.anim(0.15, function(a)
								dr.open = 0.15 + 1.4 * S.ease.out(a)
							end)
							S.say(dr.sign, LINES[i], cB, 0.8)
							local tow = G.flatDir(lk.Q, dr.pos)
							S.hit(u, lk.Q + tow * 1.5, 3.5, dmg * k, { knock = knock, up = up, fx = item.fx, bag = rec })
						end, "municipio porta")
					end, "municipio ufficio")
				end
				office(1, 0.15, 4, 22, 0)
				office(2, 0.95, 4, 22, 0)
				office(3, 1.75, 7, 32, 20)
				S.seq({
					{ 2.6, function()
						S.show("label", P + UP * 8, { tx = "SBAM SBAM SBAM!", c = cR, size = 1.1 })
						S.anim(0.15, function(a)
							for i = 1, 3 do
								doors[i].open = doors[i].open * (1 - a)
							end
						end)
					end },
					{ 2.85, function()
						S.anim(0.4, function(a)
							st.y = -6.5 * a * a
						end)
					end },
					{ 3.3, function()
						st.gone = true
						for i = 1, 3 do
							local dr = doors[i]
							S.remove(dr.frame)
							S.remove(dr.panel)
							S.remove(dr.knob)
							S.remove(dr.sign)
						end
					end },
				})
			end, "municipio")
		end,
	}
end
