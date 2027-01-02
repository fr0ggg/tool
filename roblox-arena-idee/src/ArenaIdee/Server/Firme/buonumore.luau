-- BUONUMORE (stella K, aura): il tuo buonumore contagioso cura chi ti sta vicino, come sempre. In piu' ti
-- salta fuori SORRISINO, una pallina gialla tutta sorriso: "CHE BELLA GIORNATA!". Saltella fino al nemico,
-- gli si mette accanto e lo vuole tirare su di morale: "PAT PAT", due pacchette leggere sulla spalla. Poi
-- "SU CON LA VITA!": il suo braccino diventa lunghissimo, si carica all'indietro (cerchio = avviso) e gli
-- molla una PACCA SULLA SPALLA cosi' affettuosa che lo spedisce in aria tra i coriandoli: "PAT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local BLACK = Color3.fromRGB(35, 30, 30)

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
		local life = 3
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
			local hand = mk({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cO })
			-- st.len = lunghezza del braccio destro, st.ang = angolo del braccio (negativo = in avanti verso il nemico)
			local spotS = S.ground(P + side * 3)
			local st = { at = G.pos(u) + side * 2.5, look = d, len = 1.2, ang = -0.4 }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local cf = S.face(st.at + UP * 1.3, st.look)
				body.CFrame = cf
				for i = 1, #bits do
					bits[i][1].CFrame = cf * bits[i][2]
				end
				local wig = math.sin(t * 10) * 0.3
				armL.CFrame = cf * CFrame.new(-1.15, 0, 0) * CFrame.Angles(0, 0, -0.6 + wig) * CFrame.new(0, 0.5, 0)
				-- braccio destro: ruota attorno alla spalla verso il nemico
				local sh = cf * CFrame.new(1.15, 0.3, 0)
				local arm = CFrame.lookAt(sh.Position, sh.Position + st.look) * CFrame.Angles(st.ang, 0, 0)
				armR.Size = Vector3.new(0.3, st.len, 0.3)
				armR.CFrame = arm * CFrame.new(0, st.len / 2, 0)
				hand.Size = Vector3.new(0.6, 0.6, 0.6) * (0.6 + st.len * 0.25)
				hand.CFrame = arm * CFrame.new(0, st.len, 0)
				return t < life
			end, life)
			S.say(body, "CHE BELLA GIORNATA!", cY, 0.8)
			-- saltella fino al fianco del nemico
			local from = st.at
			S.anim(0.6, function(a)
				local hop = math.abs(math.sin(a * math.pi * 3)) * 1.8
				st.at = from:Lerp(spotS, a) + UP * hop
			end, function()
				st.look = G.flatDir(spotS, P).Magnitude > 0.1 and G.flatDir(spotS, P) or d
			end)
			S.warn(P, 3.2, 0.9, c)
			S.seq({
				{ 0.65, function()
					S.say(body, "TUTTO BENE?", cO, 0.4)
					for i = 1, 2 do
						G.after(0.12 + (i - 1) * 0.12, function()
							S.anim(0.1, function(a)
								st.ang = -0.4 - 0.8 * math.sin(a * math.pi)
							end)
						end, "buonumore pat pat")
					end
				end },
				{ 0.9, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PAT PAT", c = cY, size = 0.8 })
					S.hit(u, P, 3.2, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end },
				{ 1.1, function()
					S.say(body, "SU CON LA VITA!", cO, 0.7)
					S.warn(P, 4, 0.75, c)
					S.anim(0.55, function(a)
						st.len = 1.2 + 2.8 * S.ease.out(a)
						st.ang = -0.4 + 1.8 * S.ease.out(a)
					end)
				end },
				{ 1.7, function()
					S.anim(0.15, function(a)
						st.ang = 1.4 - 3.4 * a
					end)
				end },
				{ 1.85, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PAT!", c = cO, size = 1.5 })
					S.show("confetti", P + UP * 3, { c = cY, c2 = cO, n = 14 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 9 * k, { knock = 20, up = 16, fx = item.fx, bag = bag })
					S.anim(0.4, function(a)
						st.len = 4 - 2.8 * a
						st.ang = -2 + 1.6 * a
					end)
				end },
				{ 2.3, function()
					S.say(body, "VISTO? GIA' MEGLIO!", cY, 0.5)
					S.show("sparkle", body, { c = cY, n = 10 })
				end },
				{ 2.7, function()
					S.fade(body, 0.25)
					for i = 1, #bits do
						S.fade(bits[i][1], 0.25)
					end
					S.fade(armL, 0.25)
					S.fade(armR, 0.25)
					S.fade(hand, 0.25)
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
