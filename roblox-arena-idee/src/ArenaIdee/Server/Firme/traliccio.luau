-- TRALICCIO (stella J, raggio): dietro di te sale da terra un traliccio d'acciaio e un secondo spunta oltre
-- il nemico; fra i due si tende il cavo dell'alta tensione e ci si posano sopra tre uccellini: "CIP CIP!".
-- Poi il cavo comincia a ronzare giallo, per terra si accende la sua ombra e gli uccellini scappano
-- spaventati, "CIP?!": e' l'avviso. "BZZZAP!": la scarica corre lungo il cavo e fulmina chi c'e' sotto.
-- Alla fine il cavo si spezza ("TAC!"), cade a terra sfrigolando e da' l'ultima frustata: "FRUSTATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CABLE = Color3.fromRGB(40, 40, 45)
	local ZAP = Color3.fromRGB(255, 240, 90)
	local BIRD = Color3.fromRGB(120, 90, 60)
	local SEG = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, ZAP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) - d * 3)
				local B = S.ground(P + d * 7)
				local tA = S.model(item, { height = 11 })
				local tB = S.model(item, { height = 8 })
				S.remove(tA, 3.6)
				S.remove(tB, 3.6)
				local TA, TB = A + UP * 10, B + UP * 7
				local st = { sag = 1.5, drop = 0, color = CABLE }
				local segs = {}
				for i = 1, SEG do
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.3, 0.3), color = CABLE, life = 3.6, transp = 1 })
				end
				local function pt(f)
					local p = TA:Lerp(TB, f) - UP * (st.sag * 4 * f * (1 - f))
					local g = A:Lerp(B, f) + UP * 0.3
					return p:Lerp(g, st.drop)
				end
				local function draw()
					for i = 1, SEG do
						local a, b = pt((i - 1) / SEG), pt(i / SEG)
						local s = segs[i]
						if s.Parent then
							s.Size = Vector3.new((b - a).Magnitude + 0.1, 0.3, 0.3)
							s.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
							s.Color = st.color
						end
					end
				end
				-- i tralicci salgono da terra
				S.anim(0.4, function(a)
					local y = -11 * (1 - S.ease.out(a))
					S.place(tA, S.face(A + UP * y, d))
					S.place(tB, S.face(B + UP * y, -d))
				end, function()
					for i = 1, SEG do
						segs[i].Transparency = 0
					end
					draw()
				end)
				local birds = {}
				S.seq({
					{ 0.45, function()
						for i = 1, 3 do
							local p = pt(0.3 + i * 0.12) + UP * 0.5
							birds[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = item.colors[2] or BIRD, life = 2, cf = CFrame.new(p) })
						end
						S.say(birds[2], "CIP CIP!", BIRD, 0.6)
					end },
					-- il cavo ronza: avviso
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local L = (B - A).Magnitude
						local lane = S.part({ size = Vector3.new(4, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.8,
							cf = S.face((A + B) / 2 + UP * 0.08, d), shadow = false })
						S.fade(lane, 0.75)
						S.anim(0.75, function(a)
							st.color = CABLE:Lerp(c, (0.5 + 0.5 * math.sin(a * 40)) * a)
							draw()
						end)
						for i = 1, #birds do
							if birds[i].Parent then
								local p = birds[i].Position
								S.fly(birds[i], p, p + UP * 14 + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), 0.8, 2)
								S.fade(birds[i], 0.8)
							end
						end
						S.say(TA:Lerp(TB, 0.5) + UP * 3, "CIP?!", BIRD, 0.6)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.color = c
						draw()
						for i = 1, SEG do
							S.fx("bolt", { c = c, from = pt((i - 1) / SEG), to = pt(i / SEG) })
						end
						S.fx("bolt", { big = true, c = c, from = pt(0.5), to = P })
						S.show("label", TA:Lerp(TB, 0.5) + UP * 3, { tx = "BZZZAP!", c = c, size = 1.4 })
						S.line(u, A, B, 2.6, 9 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
					end },
					-- il cavo si spezza e cade
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.color = CABLE
						S.show("label", pt(0.5) + UP * 2, { tx = "TAC!", c = CABLE, size = 1 })
						S.anim(0.3, function(a)
							st.drop = a * a
							draw()
						end)
						local M = A:Lerp(B, 0.5)
						S.warn(M, 5, 0.7, c)
						S.show("sparkle", M, { c = c, n = 10, dur = 0.7 })
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local M = A:Lerp(B, 0.5)
						S.show("label", M + UP * 4, { tx = "FRUSTATA!", c = c, size = 1.2 })
						S.fx("bolt", { c = c, from = M + UP * 4, to = M })
						S.hit(u, M, 5, 5 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						for i = 1, SEG do
							S.fade(segs[i], 0.4)
						end
						S.fade(tA, 0.4)
						S.fade(tB, 0.4)
					end },
				})
			end, "traliccio")
		end,
	}
end
