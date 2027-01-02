-- RIMA (stella K, strike): i due colpi che fanno rima cadono come sempre. In piu' ai due lati del nemico
-- piombano due grossi blocchi di lettere: il primo dice una parola ("GATTO!"), il secondo le risponde in
-- rima ("PIATTO!") e fa l'eco. Si guardano, tremano... e corrono uno contro l'altro con il nemico nel
-- mezzo: "RIMA BACIATA!", uno schiocco di cuoricini che lo fa saltare. Poi rimbalzano via contenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 80, 220)
	local PINK = Color3.fromRGB(245, 120, 180)
	local PAIRS = {
		{ "GATTO!", "PIATTO!" }, { "STELLA!", "BELLA!" }, { "LUNA!", "FORTUNA!" },
		{ "TORTA!", "PORTA!" }, { "PANE!", "RANE!" }, { "SOLE!", "VIOLE!" },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or VIOLET
			local c2 = item.colors[2] or PINK
			local c = G.fxColor(item.fx, c2)
			local pair = PAIRS[math.random(1, #PAIRS)]
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local blocks = {}
				local st = { gap = 7, tilt = 0, y = { 14, 14 } }
				for i = 1, 2 do
					blocks[i] = S.part({ size = Vector3.new(3.2, 3.2, 1.4), color = (i == 1) and c1 or c2, mat = "SmoothPlastic", life = 3.2 })
				end
				S.loop(function(dt, t)
					if not blocks[1].Parent then
						return false
					end
					for i = 1, 2 do
						local s = (i == 1) and -1 or 1
						local p = P + side * s * st.gap + UP * (1.8 + st.y[i])
						blocks[i].CFrame = CFrame.lookAt(p, p - side * s) * CFrame.Angles(0, 0, st.tilt * s * math.sin(t * 30))
					end
					return S.alive(rec)
				end, 3.2)
				S.warn(P, 3.5, 1.15, c)
				local function drop(i, word)
					S.anim(0.25, function(a)
						st.y[i] = 14 * (1 - S.ease.bounce(a))
					end)
					S.say(blocks[i], word, (i == 1) and c1 or c2, 1.1)
					S.fx("thud", { pos = P + side * ((i == 1) and -1 or 1) * 7, r = 2 })
				end
				S.seq({
					{ 0, function()
						drop(1, pair[1])
					end },
					{ 0.4, function()
						drop(2, pair[2])
						S.show("label", P + side * 7 + UP * 6, { tx = "...ECO!", c = c2, size = 0.6 })
					end },
					{ 0.8, function()
						st.tilt = 0.08
						S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 4, mode = "orbit" })
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tilt = 0
						S.anim(0.15, function(a)
							st.gap = 7 - 5.3 * a * a
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "RIMA BACIATA!", c = c, size = 1.2 })
						S.fx("pop", { c = c2, pos = P + UP * 2, r = 4 })
						S.show("glyphs", P + UP * 4, { tx = "♥", c = c2, n = 6, mode = "burst" })
						S.shake(P, 0.4)
						S.hit(u, P, 3.5, 9 * k, { knock = 6, up = 22, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 1.7, function()
						S.anim(0.4, function(a)
							st.gap = 1.7 + 6 * a
							st.y[1] = 3 * math.sin(a * math.pi)
							st.y[2] = st.y[1]
						end)
						S.say(blocks[1], "FA RIMA!", c1, 0.8)
					end },
					{ 2.4, function()
						S.fade(blocks[1], 0.4)
						S.fade(blocks[2], 0.4)
					end },
				})
			end, "rima")
		end,
	}
end
