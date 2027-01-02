-- PIROCINESI (stella K, strike): ti porti le dita alle tempie e sopra la testa si riempie la barra della
-- CONCENTRAZIONE. Sul nemico si accende il cerchio... ma al primo tentativo esce solo una fiammella:
-- "pff...?". Ci riprovi: una fiammata media, "FUH!". Allora pensi FORTISSIMO, ti fuma la testa ("NNNGH!"),
-- il cerchio si allarga e da terra esplode una colonna di fuoco gigante: "FWOOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 110, 30)
	local YEL = Color3.fromRGB(255, 215, 60)

	local function column(P, w, h, col, life)
		local p = S.part({ shape = "Cylinder", size = Vector3.new(0.2, w, w), color = col, neon = true, transp = 0.2, life = life })
		S.anim(0.2, function(a)
			if p.Parent then
				local hh = 0.2 + h * S.ease.out(a)
				p.Size = Vector3.new(hh, w, w)
				p.CFrame = CFrame.new(P + UP * (hh / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		G.after(life - 0.4, function()
			if p.Parent then
				S.fade(p, 0.35)
			end
		end, "pirocinesi colonna")
		return p
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or FIRE)
			local c2 = item.colors[2] or YEL
			local R = math.clamp(5 * (item.size or 1), 4, 7)
			local P
			local function target()
				local e = S.enemy(u, 55)
				return S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
			end
			S.say(u.model, "MI CONCENTRO...", c2, 0.8)
			S.show("meter", u.model, { tx = "CONCENTRAZIONE", c = c, dur = 2.3 })
			S.seq({
				-- primo tentativo: una fiammella
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = target()
					S.warn(P, 2.2, 0.6, c)
				end },
				{ 0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					column(P, 0.8, 1.5, c2, 0.8)
					S.say(P + UP * 3, "pff...?", c2, 0.6)
					S.show("smoke", P + UP, { c = Color3.fromRGB(90, 90, 90), n = 3 })
					S.hit(u, P, 2.2, 3 * k, { knock = 4, burn = 0.6, fx = item.fx, bag = rec })
				end },
				-- secondo: una fiammata media
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = target()
					S.warn(P, 3, 0.6, c)
				end },
				{ 1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					column(P, 2.6, 5, c, 0.9)
					S.show("label", P + UP * 6, { tx = "FUH!", c = c, size = 0.9 })
					S.hit(u, P, 3, 5 * k, { knock = 10, burn = 1, fx = item.fx, bag = rec })
				end },
				-- terzo: penso FORTISSIMO
				{ 1.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					P = target()
					S.warn(P, R, 0.9, c)
					S.say(u.model, "NNNGH!", c, 0.8)
					S.show("smoke", u.model, { c = Color3.fromRGB(230, 230, 230), n = 5 })
					S.show("ring", P + UP * 0.3, { c = c2, r = R, dur = 0.8 })
				end },
				{ 2.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					column(P, R * 1.3, 20, c, 1.3)
					column(P, R * 0.7, 24, c2, 1.3)
					S.show("label", P + UP * 10, { tx = "FWOOOM!", c = c, size = 1.6 })
					S.fx("geyser", { c = c, pos = P, r = R })
					S.shake(P, 1.2)
					S.hit(u, P, R, 12 * k, { knock = 20, up = 26, burn = 2, fx = item.fx, bag = rec })
				end },
				{ 3.2, function()
					if u.alive and P then
						S.show("glyphs", P + UP * 2, { tx = "*", c = c2, n = 6 })
						S.say(u.model, "...CI SONO RIUSCITO!", c2, 0.8)
					end
				end },
			})
		end,
	}
end
