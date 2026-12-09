-- SCAFFALATURA (stella S, build): lo scaffale di ferro su cui ti arrampichi resta. In piu' accanto a te sale
-- uno SCAFFALE DA GARAGE con quattro ripiani e in cima il vecchio pallone dimenticato. "CHI L'HA LASCIATO
-- LI'?": i ripiani si inclinano a zig-zag e il pallone scende rotolando da un ripiano all'altro, "TOC! TOC!
-- TOC!", sempre piu' veloce. Per strada urta un barattolo di bulloni che vola sul nemico, "TONK!"; poi esce
-- dal ripiano piu' basso, rimbalza e gli arriva addosso (i cerchi sono l'avviso). Infine torna in cima a
-- rimbalzi: "AL SUO POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(150, 155, 165)
	local ORANGE = Color3.fromRGB(240, 130, 40)
	local BALL = Color3.fromRGB(230, 90, 60)
	local TIN = Color3.fromRGB(190, 200, 210)
	local YS = { 1, 3.4, 5.8, 8.2 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or IRON
			local cO = item.colors[2] or ORANGE
			local c = G.fxColor(item.fx, BALL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local en = S.enemy(u, 55)
				local P = S.ground(en and G.pos(en) or spot)
				local d0 = G.flatDir(G.pos(u), P)
				if d0.Magnitude < 0.1 then
					d0 = dir
				end
				local Q = S.ground(G.pos(u) + Vector3.new(-d0.Z, 0, d0.X) * 4.5)
				local e = G.flatDir(Q, P)
				if e.Magnitude < 0.1 then
					e = d0
				end
				local F = CFrame.lookAt(Q, Q + e)
				local L = 4.1
				local posts, shelves = {}, {}
				for i = 1, 4 do
					posts[i] = S.part({ size = Vector3.new(0.3, 9, 0.3), color = cO, mat = "Metal", life = L })
					shelves[i] = S.part({ size = Vector3.new(2.2, 0.25, 6.4), color = cI, mat = "DiamondPlate", life = L })
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = c, life = L })
				local tin = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = TIN, mat = "Metal", life = L })
				-- rise: fuori da terra; tilt[i]: inclinazione dei ripiani; bc: pallone (CFrame) o nil; tc: barattolo
				local st = { rise = 0, tilt = { 0, 0, 0, 0 }, bc = nil, roll = 0, tc = nil }
				local function shelfCF(i)
					return CFrame.new(UP * (-10 * (1 - st.rise))) * F * CFrame.new(0, YS[i], 0) * CFrame.Angles(st.tilt[i], 0, 0)
				end
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					local low = CFrame.new(UP * (-10 * (1 - st.rise))) * F
					for i = 1, 4 do
						local sx = (i <= 2) and -1 or 1
						local sz = (i % 2 == 0) and -1 or 1
						posts[i].CFrame = low * CFrame.new(sx * 1.05, 4.5, sz * 3.1)
						shelves[i].CFrame = shelfCF(i)
					end
					ball.CFrame = st.bc or (shelfCF(4) * CFrame.new(0, 0.95, -2.4))
					tin.CFrame = st.tc or (shelfCF(2) * CFrame.new(0, 0.6, -2.5) * CFrame.Angles(0, 0, math.pi / 2))
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.out(a)
				end)
				S.say(ball, "CHI L'HA LASCIATO LI'?", cO, 0.6)
				-- ripiano i: il pallone rotola da z0 a z1 (z locale: -Z verso il nemico)
				local plan = { { 4, -2.4, 2.6 }, { 3, 2.6, -2.6 }, { 2, -2.6, 2.6 }, { 1, 2.6, -2.6 } }
				local function corri(j)
					if j > 4 or not ball.Parent then
						return
					end
					local i, z0, z1 = plan[j][1], plan[j][2], plan[j][3]
					st.tilt[i] = (z1 < z0) and -0.18 or 0.18
					local t = 0.34 - j * 0.04
					S.show("label", (shelfCF(i) * CFrame.new(0, 1.5, z0)).Position, { tx = "TOC!", c = cO, size = 0.6 })
					S.anim(t, function(a)
						local z = z0 + (z1 - z0) * a
						st.roll = st.roll + 0.3
						st.bc = shelfCF(i) * CFrame.new(0, 0.95, z) * CFrame.Angles(st.roll, 0, 0)
					end, function()
						st.tilt[i] = 0
						if j < 4 then
							corri(j + 1)
						end
					end)
				end
				local out = (F * CFrame.new(0, 0.8, -3.5)).Position
				-- il bersaglio si fissa quando compare l'avviso (punto in cui sta il nemico in quel momento)
				local function lock()
					if en and en.alive then
						return G.pos(en)
					end
					return P + UP * 2
				end
				local T1, T2 = P + UP * 2, P + UP * 2
				S.seq({
					{ 0.45, function()
						corri(1)
					end },
					{ 0.75, function()
						T1 = lock()
						S.warn(S.ground(T1), 3.4, 0.7, c)
					end },
					{ 1.0, function()
						if not u.alive then
							return
						end
						S.say(tin, "BULLONI!", TIN, 0.4)
						local a0 = tin.Position
						S.anim(0.45, function(a)
							local p = a0:Lerp(T1, a) + UP * (5 * 4 * a * (1 - a))
							st.tc = CFrame.new(p) * CFrame.Angles(a * 9, 0, a * 5)
						end, function()
							if not u.alive then
								return
							end
							S.show("label", T1 + UP * 3, { tx = "TONK!", c = TIN, size = 0.9 })
							S.hit(u, T1, 3.4, 3 * k, { knock = 6, fx = item.fx, bag = rec })
							S.fade(tin, 0.3)
						end)
					end },
					{ 1.45, function()
						T2 = lock()
						local G2 = S.ground(T2)
						S.warn(G2, 3.6, 0.8, c)
						S.warn(S.ground((out + G2) / 2), 2.4, 0.8, c)
						S.say(ball, "PIU' VELOCE!", c, 0.5)
					end },
					{ 1.85, function()
						if not (u.alive and ball.Parent) then
							return
						end
						local seen = {}
						local from = ball.Position
						local last = from
						-- esce dal ripiano, rimbalza una volta per terra a meta' strada e arriva dritto addosso
						local e2 = G.flatDir(out, T2)
						if e2.Magnitude < 0.1 then
							e2 = e
						end
						local bp = S.ground((out + T2) / 2) + UP * 0.8
						local far = T2 + e2 * 3
						S.anim(0.4, function(a)
							local p
							if a < 0.25 then
								p = from:Lerp(out, a * 4)
							elseif a < 0.55 then
								p = out:Lerp(bp, (a - 0.25) / 0.3)
							else
								p = bp:Lerp(far, (a - 0.55) / 0.45)
							end
							st.roll = st.roll + 0.5
							st.bc = CFrame.new(p) * CFrame.Angles(st.roll, 0, 0)
							if en and a > 0.7 and not st.dbg then st.dbg = true G.report("dbg", tostring(p) .. " | " .. tostring(G.pos(en)) .. " | T2 " .. tostring(T2) .. " | " .. tostring(G.hitDist(en, last, p))) end
							S.sweep(u, last, p, 2.2, 9 * k, { knock = 22, up = 6, fx = item.fx, bag = rec }, seen)
							last = p
						end, function()
							S.show("label", T2 + UP * 3, { tx = "SBONK!", c = c, size = 1.2 })
						end)
					end },
					{ 2.5, function()
						if not ball.Parent then
							return
						end
						local from = ball.Position
						local to = (shelfCF(4) * CFrame.new(0, 0.95, -2.4)).Position
						S.anim(0.75, function(a)
							local p = from:Lerp(to, a) + UP * (4 * math.abs(math.sin(a * math.pi * 2.5)))
							st.bc = CFrame.new(p)
						end, function()
							st.bc = nil
							S.say(ball, "AL SUO POSTO!", cO, 0.6)
						end)
					end },
					{ 3.55, function()
						for i = 1, 4 do
							S.fade(posts[i], 0.35)
							S.fade(shelves[i], 0.35)
						end
						S.fade(ball, 0.35)
					end },
				})
			end, "scaffalatura")
		end,
	}
end
