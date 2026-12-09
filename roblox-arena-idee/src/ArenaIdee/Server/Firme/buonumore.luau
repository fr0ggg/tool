-- BUONUMORE (stella K, aura): il tuo buonumore contagioso cura chi ti sta vicino, come sempre. In piu' ti
-- salta fuori SORRISINO, una pallina gialla tutta sorriso: "CHE BELLA GIORNATA!". Saltella fino al nemico,
-- gli balla il girotondo attorno fischiettando ("FIU FIU!") e gli fa girare la testa. Poi alza la mano:
-- "BATTI CINQUE!", sopra il nemico scende una manona aperta (cerchio d'avviso) e... "CIAK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local BLACK = Color3.fromRGB(35, 30, 30)
	local SKIN = Color3.fromRGB(255, 230, 150)

	local function smiley(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local life = 3.2
		G.after(0.2, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local function mk(spec)
				spec.life = life
				return S.part(spec)
			end
			-- Sorrisino: corpo, occhi, sorriso in tre pezzi, braccine
			local body = mk({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cY })
			local bits = {
				{ mk({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK }), CFrame.new(-0.4, 0.35, -1) },
				{ mk({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK }), CFrame.new(0.4, 0.35, -1) },
				{ mk({ size = Vector3.new(0.5, 0.15, 0.1), color = BLACK }), CFrame.new(0, -0.38, -1.05) },
				{ mk({ size = Vector3.new(0.35, 0.15, 0.1), color = BLACK }), CFrame.new(-0.4, -0.25, -1.02) * CFrame.Angles(0, 0, -0.6) },
				{ mk({ size = Vector3.new(0.35, 0.15, 0.1), color = BLACK }), CFrame.new(0.4, -0.25, -1.02) * CFrame.Angles(0, 0, 0.6) },
			}
			local armL = mk({ size = Vector3.new(0.3, 1.2, 0.3), color = cO })
			local armR = mk({ size = Vector3.new(0.3, 1.2, 0.3), color = cO })
			-- st.at = dove sta Sorrisino, st.look = verso dove guarda, st.wave = braccia in alto
			local st = { at = G.pos(u) + side * 2.5, look = d, wave = 0 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local cf = S.face(st.at + UP * 1.3, st.look)
				body.CFrame = cf
				for i = 1, #bits do
					bits[i][1].CFrame = cf * bits[i][2]
				end
				local sw = math.sin(t * 10) * 0.4
				armL.CFrame = cf * CFrame.new(-1.15, 0, 0) * CFrame.Angles(0, 0, -0.6 - st.wave * 1.8 + sw) * CFrame.new(0, 0.5, 0)
				armR.CFrame = cf * CFrame.new(1.15, 0, 0) * CFrame.Angles(0, 0, 0.6 + st.wave * 1.8 - sw) * CFrame.new(0, 0.5, 0)
				return t < life
			end, life)
			S.say(body, "CHE BELLA GIORNATA!", cY, 0.9)
			-- saltella fino al nemico
			local from = st.at
			local stop = S.ground(P - d * 3.2)
			S.anim(0.6, function(a)
				local hop = math.abs(math.sin(a * math.pi * 3)) * 1.8
				st.at = from:Lerp(stop, a) + UP * hop
			end)
			S.warn(P, 3.5, 0.95, c)
			S.seq({
				{ 0.6, function()
					S.say(body, "FIU FIU!", cO, 0.6)
					S.show("glyphs", P + UP * 3, { tx = "~", c = cY, n = 6, mode = "spin", dur = 0.6 })
					S.anim(0.55, function(a)
						local ang = a * math.pi * 2
						local off = -d * math.cos(ang) * 3.2 + side * math.sin(ang) * 3.2
						st.at = P + off + UP * math.abs(math.sin(a * math.pi * 4)) * 0.8
						st.look = G.flatDir(st.at, P)
						if st.look.Magnitude < 0.1 then
							st.look = d
						end
					end)
				end },
				{ 0.95, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "GIROTONDO!", c = cY, size = 0.9 })
					local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1)
					end
				end },
				{ 1.2, function()
					st.wave = 1
					S.say(body, "BATTI CINQUE!", cO, 0.8)
					S.warn(P, 4, 0.75, c)
					-- la manona aperta sopra il nemico
					local hand = {}
					local function hk(size, off)
						hand[#hand + 1] = { p = mk({ size = size, color = SKIN }), off = off }
					end
					hk(Vector3.new(3.2, 0.8, 3.2), CFrame.new())
					for i = 1, 4 do
						hk(Vector3.new(0.65, 0.6, 2.2), CFrame.new(-1.2 + (i - 1) * 0.8, 0, -2.6))
					end
					hk(Vector3.new(2, 0.6, 0.7), CFrame.new(-2.4, 0, 0.3) * CFrame.Angles(0, -0.6, 0))
					local face = S.face(P, d)
					local hs = { y = 14 }
					S.loop(function(dt, t)
						if not hand[1].p.Parent then
							return false
						end
						local cf = face * CFrame.new(0, hs.y, 0) * CFrame.Angles(0, math.sin(t * 8) * 0.08, 0)
						for i = 1, #hand do
							hand[i].p.CFrame = cf * hand[i].off
						end
						return t < 1.9
					end, 2)
					S.anim(0.4, function(a)
						hs.y = 14 - 5 * S.ease.out(a)
					end)
					G.after(0.65, function()
						S.anim(0.1, function(a)
							hs.y = 9 - 8 * a
						end)
					end, "buonumore mano")
					G.after(0.75, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = "CIAK!", c = cO, size = 1.4 })
						S.show("props", P + UP * 2, { c = cY, c2 = cO, n = 10, mode = "ball" })
						S.shake(P, 0.6)
						S.hit(u, P, 4, 7 * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
					end, "buonumore ciak")
					G.after(1.3, function()
						for i = 1, #hand do
							S.fade(hand[i].p, 0.3)
						end
					end, "buonumore via")
				end },
				{ 2.3, function()
					S.say(body, "EVVIVA!", cY, 0.6)
					S.show("sparkle", body, { c = cY, n = 10 })
				end },
				{ 2.8, function()
					S.fade(body, 0.3)
					for i = 1, #bits do
						S.fade(bits[i][1], 0.3)
					end
					S.fade(armL, 0.3)
					S.fade(armR, 0.3)
				end },
			})
		end, "buonumore")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			smiley(ps, item)
		end,
	}
end
