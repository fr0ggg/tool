-- ASCIUGAMANO ARROTOLATO (stella N, melee): lo schiocco che gira attorno resta. Al primo colpo e poi ogni
-- quarto dietro al nemico spunta dal pavimento un PORTASCIUGAMANI cromato con tre asciugamani appesi:
-- "ASCIUGAMANI IN SERVIZIO!". Uno alla volta si arrotolano da soli, girano e fanno lo scherzo dello
-- spogliatoio: "SCHIOCC!", "SCHIOCC!" e il terzo "SCHIOCCONE!" (i cerchi avvisano), tutto scintille e
-- nessun livido. Poi si ripiegano in ordine sulla sbarra, "PIEGATI!", e il portasciugamani riaffonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHROME = Color3.fromRGB(205, 210, 220)
	local SPARK = Color3.fromRGB(255, 245, 170)

	local function rack(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.rackT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or Color3.fromRGB(90, 180, 240), item.colors[2] or Color3.fromRGB(250, 250, 250), item.colors[3] or Color3.fromRGB(255, 160, 200) }
		local c = G.fxColor(item.fx, cols[1])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = S.ground(P + d * 4.5)
		local L = 3.2
		local posts = {
			S.part({ size = Vector3.new(0.35, 6, 0.35), color = CHROME, mat = "Metal", life = L }),
			S.part({ size = Vector3.new(0.35, 6, 0.35), color = CHROME, mat = "Metal", life = L }),
		}
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.3, 0.3), color = CHROME, mat = "Metal", life = L })
		local towels = {}
		local tst = {}
		for i = 1, 3 do
			towels[i] = S.part({ size = Vector3.new(1.8, 3, 0.2), color = cols[i], mat = "Fabric", life = L })
			tst[i] = { mode = "hang", spin = 0, len = 3 }
		end
		local st = { sink = 6 }
		S.loop(function(dt, t)
			if not bar.Parent then
				return false
			end
			local top = R + UP * (5.6 - st.sink)
			local face = CFrame.lookAt(top, top - d)
			posts[1].CFrame = CFrame.new(R + side * 3.2 + UP * (3 - st.sink))
			posts[2].CFrame = CFrame.new(R - side * 3.2 + UP * (3 - st.sink))
			bar.CFrame = CFrame.lookAt(top, top + side) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 3 do
				local s, tw = tst[i], towels[i]
				local hook = top + side * (i - 2) * 2.1
				if tw.Parent then
					if s.mode == "hang" then
						tw.Size = Vector3.new(1.8, 3, 0.2)
						tw.CFrame = CFrame.lookAt(hook, hook - d) * CFrame.Angles(math.sin(t * 3 + i) * 0.1, 0, 0) * CFrame.new(0, -1.5, 0)
					elseif s.mode == "twirl" then
						s.spin = s.spin + 30 * (dt or 0.03)
						tw.Size = Vector3.new(0.5, 0.5, s.len)
						local aim = (P + UP * 2 - hook)
						tw.CFrame = CFrame.lookAt(hook, hook + aim) * CFrame.Angles(0, 0, s.spin) * CFrame.new(0, 0, -s.len / 2)
					else
						tw.Size = Vector3.new(1.8, 0.4, 1)
						tw.CFrame = face * CFrame.new((i - 2) * 2.1, 0.3, 0)
					end
				end
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.sink = 6 * (1 - S.ease.back(a))
		end)
		S.say(R + UP * 8, "ASCIUGAMANI IN SERVIZIO!", cols[1], 0.8)
		-- tre schiocchi: tempo del colpo, raggio, danno, testo, spinta
		local snaps = { { 0.95, 4, 3, "SCHIOCC!", 6 }, { 1.55, 4, 3, "SCHIOCC!", 6 }, { 2.2, 5.5, 6, "SCHIOCCONE!", 22 } }
		for i = 1, 3 do
			local sn = snaps[i]
			local wt = (i == 3) and 0.65 or 0.6
			S.seq({
				{ sn[1] - wt, function()
					if not (u.alive and bar.Parent) then
						return
					end
					tst[i].mode = "twirl"
					tst[i].len = 3
					S.warn(P, sn[2], wt, c)
				end },
				{ sn[1], function()
					if not (u.alive and bar.Parent) then
						return
					end
					local s = tst[i]
					local full = (P + UP * 2 - (R + UP * 5.6)).Magnitude
					S.anim(0.12, function(a)
						s.len = 3 + (full - 3) * a
					end, function()
						S.anim(0.25, function(a)
							s.len = full - (full - 3) * a
						end, function()
							s.mode = "fold"
						end)
					end)
					S.show("label", P + UP * (5 + i), { tx = sn[4], c = cols[i], size = 0.8 + 0.25 * i })
					S.show("sparkle", P + UP * 2, { c = SPARK, n = 6 + 4 * i })
					S.hit(u, P, sn[2], sn[3] * k, { knock = sn[5], up = (i == 3) and 10 or 2, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.6, function()
				S.say(R + UP * 7, "PIEGATI!", CHROME, 0.5)
			end },
			{ 2.75, function()
				S.anim(0.4, function(a)
					st.sink = 6 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.rackT or 0) then
				return
			end
			rack(ps, item, w)
		end,
	}
end
