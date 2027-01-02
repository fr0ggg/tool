-- GIULLARE (stella J, strike): lo scherzo di corte che fa girare tutti resta. In piu' accanto al nemico spunta
-- dal prato la MAROTTA del buffone, il bastone con la testina a sonagli, e gli fa un INDOVINELLO: "COSA HA I
-- DENTI MA NON MORDE?". Sopra di lui scoppiano le sue risposte sbagliate, "UN CANE?" "UNO SQUALO?", e ogni
-- bolla lo confonde un po'. "SBAGLIATO! ERA IL PETTINE!": la marotta si piega e gli da' una testata a sonagli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(220, 40, 50), Color3.fromRGB(40, 170, 70), Color3.fromRGB(250, 200, 40) }
	local SKIN = Color3.fromRGB(250, 215, 180)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local BELL = Color3.fromRGB(255, 215, 90)
	local GUESS = { "UN CANE?", "UNO SQUALO?", "LA NONNA?" }
	local LH = 5.4

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3] }
			local c = G.fxColor(item.fx, BELL)
			local L = 4
			local stick = S.part({ shape = "Cylinder", size = Vector3.new(LH, 0.35, 0.35), color = WOOD, mat = "Wood", transp = 1, life = L })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = SKIN, transp = 1, life = L })
			local nose = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cols[1], transp = 1, life = L })
			local tips, bells = {}, {}
			for i = 1, 3 do
				tips[i] = S.part({ size = Vector3.new(0.45, 1.4, 0.45), color = cols[i], mat = "Fabric", transp = 1, life = L })
				bells[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BELL, mat = "Metal", transp = 1, life = L })
			end
			local all = { stick, head, nose, tips[1], tips[2], tips[3], bells[1], bells[2], bells[3] }
			-- sw = quanto si piega verso il nemico, grow = quanto e' spuntata da terra
			local st = { sw = 0, grow = 0, B = nil, v = nil }
			S.loop(function(dt, t)
				if not stick.Parent then
					return false
				end
				if not st.B then
					return true
				end
				local len = LH * st.grow
				local wob = math.sin(t * 6) * 0.08
				local sw = st.sw + wob
				local axis = UP * math.cos(sw) + st.v * math.sin(sw)
				local tip = st.B + axis * len
				stick.CFrame = CFrame.lookAt((st.B + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
				local hc = CFrame.lookAt(tip + axis * 0.7, tip + axis * 0.7 + (st.v - axis * st.v:Dot(axis)))
				head.CFrame = hc
				nose.CFrame = hc * CFrame.new(0, 0, -0.8)
				for i = 1, 3 do
					local cf = CFrame.lookAt(hc.Position, hc.Position + axis) * CFrame.Angles(0, 0, i * math.pi * 2 / 3 + t)
						* CFrame.new(0, 0.6, -0.6) * CFrame.Angles(-0.7, 0, 0)
					tips[i].CFrame = cf * CFrame.Angles(math.pi / 2, 0, 0)
					bells[i].CFrame = cf * CFrame.new(0, 0, -0.9)
				end
				return true
			end, L)
			local P
			S.seq({
				{ 0.2, function()
					local e = u.alive and S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 12))
					local f = G.flatDir(G.pos(u), P)
					if f.Magnitude < 0.1 then
						f = dir
					end
					local side = Vector3.new(-f.Z, 0, f.X)
					st.B = S.ground(P + side * 5)
					st.v = G.flatDir(st.B, P)
					for i = 1, #all do
						all[i].Transparency = 0
					end
					S.fx("uproot", { pos = st.B, r = 2 })
					S.anim(0.35, function(a)
						st.grow = S.ease.back(a)
					end)
					S.say(st.B + UP * 7, "INDOVINELLO!", cols[1], 0.7)
				end },
				{ 0.75, function()
					if P then
						S.show("bubble", st.B + UP * 7, { tx = "COSA HA I DENTI MA NON MORDE?", c = cols[3], dur = 1.2 })
					end
				end },
			})
			-- le tre risposte sbagliate scoppiano sopra di lui
			for i = 1, 3 do
				S.seq({
					{ 0.9 + i * 0.4, function()
						if not (P and u.alive and S.alive(rec)) then
							return
						end
						if i < 3 then
							S.warn(P, 3, 0.5, cols[i])
						end
						S.show("label", P + UP * (5 + i * 0.6), { tx = GUESS[i], c = cols[i], size = 0.7 })
						S.show("glyphs", P + UP * 3, { tx = "?", c = cols[i], n = 3, mode = "orbit", r = 2 })
						if i > 1 then
							local _, list = S.hit(u, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.status(list[j].u, "confuse", 0.7, 1, u)
							end
						end
					end },
				})
			end
			S.seq({
				{ 2.35, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					S.say(st.B + UP * 7, "SBAGLIATO! ERA IL PETTINE!", cols[2], 0.8)
					S.warn(P, 3.6, 0.65, c)
					S.anim(0.4, function(a)
						st.sw = -0.35 * math.sin(a * math.pi * 0.5)
					end)
				end },
				{ 2.8, function()
					S.anim(0.2, function(a)
						st.sw = -0.35 + (math.asin(5 / LH) + 0.35) * a * a
					end)
				end },
				{ 3.0, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 5, { tx = "DLIN-DLON-BONK!", c = BELL, size = 1.2 })
					S.show("confetti", P + UP * 2, { c = cols[1], c2 = cols[3], n = 14 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.6, 7 * k, { knock = 22, up = 14, stun = 0.4, fx = item.fx, bag = rec })
				end },
				{ 3.35, function()
					S.anim(0.4, function(a)
						st.sw = math.asin(5 / LH) * (1 - a)
						st.grow = 1 - a
					end, function()
						for i = 1, #all do
							S.fade(all[i], 0.15)
						end
					end)
				end },
			})
		end,
	}
end
