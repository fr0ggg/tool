-- CIBO ALIENO (stella R, throw): la gelatina verde che schizza e appiccica resta. In piu' arrivano tre
-- budini alieni con le antenne e gli occhietti (verde, viola e rosa) che saltellano tremolando in fila
-- fino al nemico: "BLOB! BLEB! BLUB!". Accanto a lui saltano uno sopra l'altro e fanno una torre di
-- gelatina traballante, "OOOH... OOOH...", che oscilla sempre di piu' (il cerchio e' l'avviso) finche'
-- crolla tutta di lato su di lui: "SBLOING!". Lui resta tutto appiccicoso e i budini: "BUON APPETITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		Color3.fromRGB(110, 255, 90),
		Color3.fromRGB(170, 90, 255),
		Color3.fromRGB(255, 120, 200),
	}
	local EYE = Color3.fromRGB(250, 250, 250)
	local HS = { 1.1, 3.3, 5.5 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], COLS[3] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = d:Cross(UP)
				local T = P + side * 3.3
				local toP = -side
				local S0 = S.ground(G.pos(u) + d * 3)
				local L = 3.9
				local pud = {}
				for i = 1, 3 do
					pud[i] = {
						body = S.part({ size = Vector3.new(2.4, 2, 2.4), color = cols[i], transp = 0.2, mat = "Glass", life = L }),
						stalk = S.part({ size = Vector3.new(0.15, 1.1, 0.15), color = cols[i], life = L }),
						tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cols[i], neon = true, life = L }),
						eye = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = EYE, life = L }),
						pos = S0 - d * (i - 1) * 2.6 + UP * 1.1,
					}
				end
				-- tower = in torre, th = inclinazione verso il nemico, wob = tremolio della gelatina
				local st = { tower = false, th = 0, wob = 0.12 }
				S.loop(function(dt, t)
					if not pud[1].body.Parent then
						return false
					end
					local upv = UP * math.cos(st.th) + toP * math.sin(st.th)
					for i = 1, 3 do
						local p = pud[i]
						local C = p.pos
						if st.tower then
							C = T + upv * HS[i]
						end
						local s = math.sin(t * 13 + i * 1.7) * st.wob
						p.body.Size = Vector3.new(2.4 * (1 + s), 2 * (1 - s), 2.4 * (1 + s))
						local cf = CFrame.fromMatrix(C, d:Cross(upv).Unit, upv)
						p.body.CFrame = cf
						p.stalk.CFrame = cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0, s)
						p.tip.CFrame = cf * CFrame.new(-0.6 * s, 2.05, 0)
						p.eye.CFrame = CFrame.new(C + upv * 0.3 - d * 1.15)
					end
					return true
				end, L)
				S.say(pud[1].body, "BLOB! BLEB! BLUB!", cols[2], 0.8)
				for i = 1, 3 do
					local from = pud[i].pos
					local to = T + UP * HS[1] - d * (i - 1) * 2.2
					G.after((i - 1) * 0.12, function()
						S.anim(0.95, function(a)
							pud[i].pos = from:Lerp(to, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 3
						end)
					end, "cibo alieno salto")
				end
				local function stack(i, at)
					G.after(at, function()
						local from = pud[i].pos
						S.anim(0.25, function(a)
							pud[i].pos = from:Lerp(T + UP * HS[i], a) + UP * math.sin(a * math.pi) * 2
						end)
					end, "cibo alieno torre")
				end
				stack(2, 1.25)
				stack(3, 1.45)
				S.seq({
					{ 1.72, function()
						st.tower = true
						S.say(T + UP * 9, "OOOH... OOOH...", cols[3], 0.9)
						S.warn(P, 4.2, 0.95, c)
						S.anim(0.85, function(a)
							st.wob = 0.12 + 0.12 * a
							st.th = 0.3 * a * math.sin(a * math.pi * 5)
						end)
					end },
					{ 2.6, function()
						S.anim(0.25, function(a)
							st.th = (math.pi / 2) * a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = "SBLOING!", c = cols[1], size = 1.4 })
							S.show("props", P + UP, { mode = "ball", c = cols[2], n = 8, size = 0.5 })
							local _, list = S.hit(u, P, 4.2, 10 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "glue", 1.5)
							end
							st.wob = 0.3
						end)
					end },
					{ 3.15, function()
						S.say(pud[3].body, "BUON APPETITO!", cols[3], 0.6)
					end },
					{ 3.4, function()
						for i = 1, 3 do
							S.fade(pud[i].body, 0.4)
							S.fade(pud[i].stalk, 0.4)
							S.fade(pud[i].tip, 0.4)
							S.fade(pud[i].eye, 0.4)
						end
					end },
				})
			end, "cibo alieno")
		end,
	}
end
