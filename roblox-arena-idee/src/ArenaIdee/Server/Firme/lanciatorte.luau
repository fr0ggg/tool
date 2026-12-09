-- LANCIATORTE (stella I, build): la torretta che spara torte resta. In piu' sopra di lei gira un vassoio
-- con QUATTRO TORTE ALLA PANNA: "ORDINE PRONTO!". Le torte partono una alla volta e si mettono a girare
-- attorno al nemico come un girotondo di dolci, sempre piu' veloci (cerchio rosa per terra). Poi
-- "TUTTE IN FACCIA!": arrivano insieme dai quattro lati, SPLAT! e il nemico resta impiastrato di panna,
-- appiccicato e senza vedere niente per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local CREAM = Color3.fromRGB(255, 250, 235)
	local CRUST = Color3.fromRGB(215, 160, 90)
	local TRAY = Color3.fromRGB(200, 205, 215)
	local N = 4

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
			local J = S.ground(G.pos(u) + u.root.CFrame.LookVector * 3)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local pink = item.colors[1] or PINK
			local cream = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, pink)
			local T = J + UP * 6.5
			local tray = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4.4, 4.4), color = TRAY, mat = "Metal", life = 2,
				cf = CFrame.new(T) * CFrame.Angles(0, 0, math.pi / 2) })
			local pies = {}
			for i = 1, N do
				pies[i] = {
					base = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.8, 1.8), color = CRUST, life = 4 }),
					top = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.6, 1.6), color = (i % 2 == 0) and pink or cream, life = 4 }),
					launch = 0.45 + 0.18 * (i - 1),
				}
			end
			S.say(T + UP * 2, "ORDINE PRONTO!", pink, 0.9)
			local st = { P = nil, t = 0, splat = false }
			local function put(p, pos, tilt)
				local cf = CFrame.new(pos) * CFrame.Angles(tilt or 0, 0, 0)
				p.base.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				p.top.CFrame = cf * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			S.seq({
				{ 0.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or (J + (dir or S.dir(u)) * 15))
					S.warn(st.P, 6.5, 1.6, c)
				end },
				{ 1.7, function()
					if S.alive(rec) and u.alive and st.P then
						S.warn(st.P, 3.5, 0.8, cream)
						S.show("label", st.P + UP * 7, { tx = "TUTTE IN FACCIA!", c = pink, size = 1.1 })
					end
				end },
			})
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) or st.splat then
					return false
				end
				local spinT = t * 4
				for i = 1, N do
					local p = pies[i]
					local a0 = (i - 1) * math.pi * 2 / N
					local onTray = T + UP * 0.5 + Vector3.new(math.cos(a0 + spinT), 0, math.sin(a0 + spinT)) * 1.4
					if not st.P or t < p.launch then
						put(p, onTray)
						p.from = onTray
					else
						-- girotondo attorno al nemico: sempre piu' veloce, poi si stringe
						local w = 2 + t * 2
						local r = 6
						if t > 2.5 then
							r = math.max(0.4, 6 * (1 - (t - 2.5) / 0.25))
						end
						local ang = a0 + t * w
						local ring = st.P + UP * 3 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
						local a = (t - p.launch) / 0.45
						if a < 1 then
							put(p, p.from:Lerp(ring, a) + UP * (6 * 4 * a * (1 - a)), a * 6)
						else
							put(p, ring, (r < 6) and math.pi / 2 or 0)
						end
					end
				end
				if t > 0.9 and not st.trayGone then
					st.trayGone = true
					S.fade(tray, 0.4)
				end
				if st.P and t >= 2.75 then
					st.splat = true
					local P = st.P
					S.show("label", P + UP * 6, { tx = "SPLAT!", c = cream, size = 1.4 })
					S.show("props", P + UP * 3, { mode = "ball", c = cream, c2 = pink, n = 14 })
					S.fx("poof", { c = cream, pos = P + UP * 3, r = 4 })
					local _, list = S.hit(u, P, 3.5, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
						S.show("flash", list[i].u, { c = cream, r = 4, dur = 0.8 })
					end
					for i = 1, N do
						S.fade(pies[i].base, 0.3)
						S.fade(pies[i].top, 0.3)
					end
					return false
				end
				return true
			end, 4)
		end,
	}
end
