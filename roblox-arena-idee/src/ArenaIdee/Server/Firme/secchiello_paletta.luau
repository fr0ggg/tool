-- SECCHIELLO E PALETTA (stella P, throw): il lancio del secchiello resta. In piu' la paletta vola davanti
-- al nemico e batte la sabbia, "PAT! PAT! PAT!", tirando su una montagnola; il secchiello ci si posa sopra a
-- bocca in giu' come un guscio e spuntano testa e zampe: una TARTARUGA DI SABBIA! Fa due passi "PIANO...
-- PIANO..." (il cerchio e' l'avviso) e poi, a sorpresa, "ZOOM!": scatta come un razzo e travolge il nemico.
-- Alla fine si sbriciola e torna sabbia: "...ERA SOLO SABBIA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 200, 140)
	local WET = Color3.fromRGB(200, 165, 110)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(230, 50, 50)
			local cP = item.colors[2] or Color3.fromRGB(250, 210, 50)
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Tp = P - d * 6 + side * 1.5
				local L = 3.4
				local stick = S.part({ size = Vector3.new(0.4, 3, 0.4), color = cP, life = L })
				local blade = S.part({ size = Vector3.new(1.8, 0.25, 2), color = cP, life = L })
				local mound = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.3, 0.5), color = SAND, mat = "Sand", life = L })
				local body = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 3, 3), color = cB, life = L, transp = 1 })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.4, 3.4), color = cB, life = L, transp = 1 })
				local bits = {}
				local BITS = {
					{ Vector3.new(1.2, 1.1, 1.3), Vector3.new(0, 0.9, -2.4), "Ball" },
					{ Vector3.new(1.3, 0.4, 0.8), Vector3.new(-1.8, 0.3, -1.1), nil },
					{ Vector3.new(1.3, 0.4, 0.8), Vector3.new(1.8, 0.3, -1.1), nil },
					{ Vector3.new(1.1, 0.4, 0.7), Vector3.new(-1.6, 0.3, 1.2), nil },
					{ Vector3.new(1.1, 0.4, 0.7), Vector3.new(1.6, 0.3, 1.2), nil },
				}
				for i = 1, #BITS do
					bits[i] = S.part({ size = BITS[i][1], shape = BITS[i][3], color = WET, mat = "Sand", life = L, transp = 1 })
				end
				local eyes = {}
				for j = 1, 2 do
					eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.fromRGB(20, 20, 20), life = L, transp = 1 })
				end
				-- pat = colpo di paletta, m = montagnola (0..1), shell = secchiello posato, legs = zampe
				local st = { pos = Tp, sp = G.pos(u) + UP * 4, pat = 0, m = 0, shell = -1, legs = 0, step = 0 }
				local look = d
				S.loop(function(dt, t)
					if not stick.Parent then
						return false
					end
					local scf = CFrame.lookAt(st.sp, st.sp + look) * CFrame.Angles(-0.6 - st.pat, 0, 0)
					stick.CFrame = scf * CFrame.new(0, 1.5, 0)
					blade.CFrame = scf * CFrame.new(0, -0.1, 0)
					local m = st.m
					local base = CFrame.lookAt(st.pos, st.pos + look) * CFrame.Angles(0, 0, math.sin(st.step) * 0.08)
					mound.Size = Vector3.new(4 * m + 0.3, 2.2 * m + 0.2, 4.4 * m + 0.3)
					mound.CFrame = base * CFrame.new(0, 0.6 * m, 0)
					if st.shell >= 0 then
						local y = 1.5 + 6 * (1 - st.shell)
						local bcf = base * CFrame.new(0, y, 0) * CFrame.Angles(math.pi, 0, 0)
						body.CFrame = bcf * CFrame.Angles(0, 0, math.pi / 2)
						rim.CFrame = bcf * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					for i = 1, #BITS do
						local o = BITS[i][2] * st.legs
						local sw = (i > 1) and math.sin(st.step + i * 1.7) * 0.4 or 0
						bits[i].CFrame = base * CFrame.new(o) * CFrame.Angles(0, sw, 0)
						bits[i].Transparency = (st.legs > 0.05) and 0 or 1
					end
					for j = 1, 2 do
						eyes[j].CFrame = base * CFrame.new((j - 1.5) * 0.6 * st.legs, 1.2 * st.legs, -2.9 * st.legs)
						eyes[j].Transparency = (st.legs > 0.5) and 0 or 1
					end
					return S.alive(rec)
				end, L)
				-- la paletta vola li' e batte la sabbia
				local from = st.sp
				S.anim(0.25, function(a)
					st.sp = from:Lerp(Tp + UP * 2.5 - d * 1.5, a)
				end)
				for n = 1, 3 do
					G.after(0.25 + (n - 1) * 0.22, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.pat = math.sin(a * math.pi) * 0.9
						end)
						S.anim(0.18, function(a)
							st.m = math.min(1, (n - 1 + a) / 3)
						end)
						S.show("label", Tp + UP * 3.5, { tx = "PAT!", c = cP, size = 0.6 })
						S.show("props", Tp + UP, { mode = "ball", c = SAND, n = 3, size = 0.3 })
					end, "secchiello pat")
				end
				S.seq({
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il secchiello cala a bocca in giu': il guscio
						body.Transparency = 0
						rim.Transparency = 0
						S.anim(0.25, function(a)
							st.shell = S.ease.bounce(a)
						end)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.legs = S.ease.back(a)
						end)
						S.say(Tp + UP * 5, "PIANO... PIANO...", cB, 0.6)
						S.warn(P, 3.6, 0.85, c)
						S.fade(stick, 0.3)
						S.fade(blade, 0.3)
						local p0 = st.pos
						S.anim(0.5, function(a)
							st.pos = p0 + d * (1.2 * a)
							st.step = a * 10
						end)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.pos + UP * 5, { tx = "ZOOM!", c = cB, size = 1.1 })
						S.show("smoke", st.pos, { c = SAND, n = 4 })
						local p0 = st.pos
						S.anim(0.3, function(a)
							st.pos = p0:Lerp(P - d * 0.5, a * a)
							st.step = 10 + a * 30
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "TUM!", c = cB, size = 1.3 })
							S.shake(P, 0.6)
							S.hit(u, P, 3.6, 9 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.5, function()
						if not S.alive(rec) then
							return
						end
						S.say(st.pos + UP * 4, "...ERA SOLO SABBIA", SAND, 0.6)
						S.show("props", st.pos + UP, { mode = "ball", c = SAND, n = 10, size = 0.4 })
						S.fx("poof", { c = SAND, pos = st.pos + UP, r = 2.5 })
						S.fade(mound, 0.4)
						S.fade(body, 0.5)
						S.fade(rim, 0.5)
						S.anim(0.4, function(a)
							st.legs = 1 - a
						end)
					end },
				})
			end, "secchiello_paletta")
		end,
	}
end
