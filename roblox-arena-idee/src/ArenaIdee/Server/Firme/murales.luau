-- MURALES (stella I, build): il muro dipinto che confonde resta. In piu' una pennellata arcobaleno parte
-- dal muro e sotto i piedi del nemico DIPINGE UN BUCO nero, cosi' vero che sembra profondo ("ATTENTO AL
-- BUCO!", il cerchio e' l'avviso). Dal buco dipinto spunta una molla a colori: "BOING!" e il nemico vola
-- in aria tutto confuso. Poi il buco si scioglie in uno schizzo di pittura fresca che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(15, 10, 25)
	local RAINBOW = {
		Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 235, 60),
		Color3.fromRGB(80, 220, 90), Color3.fromRGB(70, 140, 255),
	}

	local function disc(pos, r, c, life)
		return S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = c, life = life,
			cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2) })
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local W = S.ground(spot or S.front(u, 8))
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or RAINBOW[3])
			local R = 3.6 * math.clamp(item.size or 1, 0.8, 1.4)
			local P, rim, hole
			local coils = {}
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(W + dir * 10)
					S.fx("line", { c = c, from = W + UP * 4, to = P + UP * 0.3, w = 0.8 })
					S.warn(P, R + 0.3, 1.2, c)
					S.say(W + UP * 8, "E' SOLO DIPINTO...", c, 0.9)
					rim = disc(P + UP * 0.08, R + 0.5, item.colors[1] or RAINBOW[1], 3)
					hole = disc(P + UP * 0.12, R, BLACK, 3)
					S.anim(0.4, function(a)
						local s = S.ease.back(a)
						if rim.Parent then
							rim.Size = Vector3.new(0.12, (R + 0.5) * 2 * s, (R + 0.5) * 2 * s)
							hole.Size = Vector3.new(0.14, R * 2 * s, R * 2 * s)
						end
					end)
				end },
				{ 0.8, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.show("label", P + UP * 5, { tx = "ATTENTO AL BUCO!", c = c, size = 0.9 })
					-- la molla dipinta, ancora schiacciata nel buco
					for i = 1, 5 do
						coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = RAINBOW[i], neon = true, life = 2.2,
							cf = CFrame.new(P + UP * (0.2 + i * 0.12)) * CFrame.Angles(0, 0, math.pi / 2) })
					end
					S.show("glyphs", P + UP, { tx = "?", c = c, n = 3, mode = "rise" })
				end },
				-- BOING! la molla si allunga di colpo
				{ 1.5, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 8, { tx = "BOING!", c = RAINBOW[5], size = 1.3 })
					S.anim(0.25, function(a)
						local s = S.ease.elastic(a)
						for i = 1, #coils do
							if coils[i].Parent then
								coils[i].CFrame = CFrame.new(P + UP * (0.2 + i * (0.12 + 1.6 * s))) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end
					end)
					local n, list = S.hit(u, P, R + 0.3, 8 * k, { knock = 5, up = 35, fx = item.fx, bag = rec })
					for i = 1, #list do
						if list[i].u.alive then
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
					end
					S.warn(P, R + 1.5, 0.7, c)
				end },
				-- il buco si scioglie in pittura fresca
				{ 2.2, function()
					for i = 1, #coils do
						S.fade(coils[i], 0.3)
					end
					if hole then
						hole.Color = c
						S.fade(hole, 0.6)
						S.fade(rim, 0.6)
					end
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("confetti", P + UP, { c = RAINBOW[1], c2 = RAINBOW[5] })
					S.say(P + UP * 3, "PITTURA FRESCA!", c, 0.8)
					S.hit(u, P, R + 1.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
