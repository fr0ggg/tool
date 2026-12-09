-- PALLONCINO STROFINATO (stella O, throw): il palloncino che si appiccica e da' la scossa resta. In piu'
-- accanto a te spunta un PALLONCINO GIGANTE con la faccia che si strofina su un enorme gomitolo di lana,
-- "STROFINA STROFINA!", e si carica di scintille. Poi vola sopra il nemico: i pezzetti di carta velina
-- per terra saltano su e gli si attaccano addosso, "ATTIRA!", e anche il nemico viene tirato in aria (il
-- cerchio e' l'avviso). Quando e' tutto pieno, "ZAC!": la scarica fa cadere tutti, e lui si sgonfia: "FFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 170)
	local WOOL = Color3.fromRGB(235, 220, 190)
	local VOLT = Color3.fromRGB(255, 245, 110)
	local INK = Color3.fromRGB(30, 25, 35)
	local TISSUE = { Color3.fromRGB(120, 210, 255), Color3.fromRGB(255, 230, 90), Color3.fromRGB(150, 240, 140), Color3.fromRGB(255, 160, 200) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local c = G.fxColor(item.fx, VOLT)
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
				local W = S.ground(G.pos(u)) + side * 4 + d * 2
				local L = 3.3
				local wool = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = WOOL, mat = "Fabric", life = L, cf = CFrame.new(W + UP * 1.6) })
				local ball = S.part({ shape = "Ball", size = Vector3.new(3.4, 4, 3.4), color = cP, life = L })
				local knot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cP, life = L })
				local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.3), color = INK, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.3), color = INK, life = L }) }
				local bits = {}
				for i = 1, 8 do
					local an = i * math.pi / 4
					bits[i] = { p = S.part({ size = Vector3.new(0.7, 0.05, 0.7), color = TISSUE[(i % 4) + 1], transp = 0.2, life = L }), base = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 3.4 + UP * 0.1, a = 0 }
				end
				-- pos = centro del palloncino, rub = strofinata, sc = scala (sgonfiamento)
				local st = { pos = W + UP * 4.6, rub = 0, sc = 1 }
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					local p = st.pos + side * math.sin(t * 22) * 0.8 * st.rub
					local B = CFrame.lookAt(p, p - d)
					ball.Size = Vector3.new(3.4, 4, 3.4) * st.sc
					ball.CFrame = B
					knot.CFrame = B * CFrame.new(0, -2.1 * st.sc, 0)
					eyes[1].CFrame = B * CFrame.new(-0.55, 0.5, -1.6 * st.sc)
					eyes[2].CFrame = B * CFrame.new(0.55, 0.5, -1.6 * st.sc)
					for i = 1, 8 do
						local b = bits[i]
						local q = b.base:Lerp(p + Vector3.new(math.cos(i) * 1.7, math.sin(i * 2) * 1.2, math.sin(i) * 1.7), b.a)
						b.p.CFrame = CFrame.new(q) * CFrame.Angles(t * 3 + i, i, 0)
					end
					return true
				end, L)
				st.rub = 1
				S.say(ball, "STROFINA STROFINA!", cP, 0.6)
				S.show("meter", W + UP * 7.5, { tx = "STATICA", c = c, dur = 0.6 })
				S.show("sparkle", W + UP * 3, { c = VOLT, n = 10 })
				S.seq({
					{ 0.7, function()
						if not S.alive(rec) then
							return
						end
						st.rub = 0
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(P + UP * 8, S.ease.inOut(a))
						end)
						S.fade(wool, 0.4)
					end },
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 3.6, 0.75, c)
						S.say(ball, "ATTIRA!", c, 0.5)
						for i = 1, 8 do
							G.after(i * 0.04, function()
								S.anim(0.3, function(a)
									bits[i].a = a
								end)
							end, "palloncino carta")
						end
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "ATTACCATO!", c = cP, size = 1 })
						S.hit(u, P, 3.6, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
						S.warn(P, 3.8, 0.6, c)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("bolt", { c = c, from = st.pos, to = P + UP })
						S.show("label", P + UP * 6, { tx = "ZAC!", c = c, size = 1.4 })
						S.show("confetti", P + UP * 4, { n = 12 })
						S.hit(u, P, 3.8, 8 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = rec })
						for i = 1, 8 do
							S.fade(bits[i].p, 0.3)
						end
					end },
					{ 2.6, function()
						S.say(ball, "FFFF...", cP, 0.4)
						local from = st.pos
						S.anim(0.5, function(a)
							st.sc = 1 - 0.7 * a
							st.pos = from + UP * 6 * a + d * math.sin(a * 12) * 1.5
						end)
						for _, p in ipairs({ ball, knot, eyes[1], eyes[2] }) do
							G.after(0.4, function()
								S.fade(p, 0.2)
							end, "palloncino via")
						end
					end },
				})
			end, "palloncino_strofinato")
		end,
	}
end
