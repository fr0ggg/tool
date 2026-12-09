-- ZOOM INDIETRO (stella O, transform): diventi minuscolo come sempre. In piu' davanti a te si apre la VISTA
-- DALL'ALTO: una minimappa rotonda che galleggia, con la griglia, un puntino blu (tu) e un puntino rosso (il
-- nemico) che si muovono davvero. "DA QUI SEI SOLO UN PUNTINO!": il puntino blu prende la rincorsa e fa
-- carambola contro quello rosso... e nello stesso istante il nemico vero viene spinto via dalla stessa parte
-- (prima il cerchio d'avviso sotto di lui). Due carambole, la seconda piu' forte; poi la mappa si chiude: "ZOOM 100%".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(120, 200, 255)
	local MAP = Color3.fromRGB(235, 245, 255)
	local BLUE = Color3.fromRGB(40, 110, 255)
	local RED = Color3.fromRGB(235, 50, 50)
	local R = 3.2

	local function peek(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or SKY
		local c = G.fxColor(item.fx, RED)
		local L = 3.3
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- la mappa: centro del mondo a meta' strada, 1 stud di mappa = 7 stud veri
		local center = (G.pos(u) + G.pos(e)) / 2
		local face = S.face(center, d)
		local st = { open = 0, blue = nil, wind = 0 }
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.1, 0.1), color = item.colors[2] or MAP, life = L })
		local gx = S.part({ size = Vector3.new(0.1, 0.05, 0.12), color = cA, neon = true, life = L })
		local gz = S.part({ size = Vector3.new(0.12, 0.05, 0.1), color = cA, neon = true, life = L })
		local dB = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BLUE, neon = true, life = L })
		local dR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = RED, neon = true, life = L })
		local function toMap(pos)
			local o = (pos - center) / 7
			local x, z = o:Dot(face.RightVector), -o:Dot(face.LookVector)
			local m = math.sqrt(x * x + z * z)
			if m > R - 0.4 then
				x, z = x / m * (R - 0.4), z / m * (R - 0.4)
			end
			return Vector3.new(x, 0.3, z)
		end
		local mapCF = CFrame.new()
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			if u.alive and u.root then
				mapCF = S.face(G.pos(u) + d * 4 + UP * 4.5, d) * CFrame.Angles(math.rad(40), 0, 0)
			end
			local o = st.open
			disc.Size = Vector3.new(0.3, 2 * R * o + 0.1, 2 * R * o + 0.1)
			disc.CFrame = mapCF * CFrame.Angles(0, 0, math.pi / 2)
			gx.Size = Vector3.new(2 * R * o + 0.1, 0.05, 0.12)
			gz.Size = Vector3.new(0.12, 0.05, 2 * R * o + 0.1)
			gx.CFrame = mapCF * CFrame.new(0, 0.17, 0)
			gz.CFrame = gx.CFrame
			local pr = toMap(G.pos(e)) * o
			local pb = (st.blue or toMap(G.pos(u))) * o
			dR.CFrame = mapCF * CFrame.new(pr + Vector3.new(0, math.sin(t * 10) * 0.08, 0))
			dB.CFrame = mapCF * CFrame.new(pb)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(u.model, "DA QUI SEI SOLO UN PUNTINO!", cA, 0.9)
		-- carambola n: il puntino blu arretra e poi scatta contro quello rosso
		local function carom(n)
			local P = S.ground(G.pos(e))
			S.warn(P, 4, 0.7, c)
			S.seq({
				{ 0.25, function()
					local mu, me = toMap(G.pos(u)), toMap(G.pos(e))
					local v = me - mu
					if v.Magnitude < 0.01 then
						v = Vector3.new(0, 0, -1)
					end
					local back = mu - v.Unit * 0.8
					S.anim(0.3, function(a)
						st.blue = mu:Lerp(back, a)
					end)
				end },
				{ 0.6, function()
					local from = st.blue or toMap(G.pos(u))
					S.anim(0.1, function(a)
						st.blue = from:Lerp(toMap(G.pos(e)), a)
					end, function()
						if not u.alive then
							return
						end
						S.show("label", dR.Position + UP, { tx = "TIC!", c = BLUE, size = 0.6 })
						S.show("label", P + UP * 7, { tx = (n == 2) and "CARAMBOLA!!" or "CARAMBOLA!", c = c, size = 0.9 + n * 0.2 })
						local list = S.targets(u.team, P, 4)
						for i = 1, #list do
							S.hitOne(u, list[i].u, (n == 2 and 9 or 6) * k, { knock = (n == 2) and 34 or 22, up = n * 4, fx = item.fx, bag = bag })
						end
						S.fx("pulse", { c = BLUE, pos = P + UP, r = 4 })
						G.after(0.2, function()
							st.blue = nil
						end, "zoom_indietro")
					end)
				end },
			})
		end
		S.seq({
			{ 0.4, function() carom(1) end },
			{ 1.5, function() carom(2) end },
			{ 2.7, function()
				S.show("label", dB.Position + UP * 1.5, { tx = "ZOOM 100%", c = cA, size = 0.8 })
				S.anim(0.3, function(a)
					st.open = 1 - a
				end)
			end },
			{ 3.0, function()
				S.fade(disc, 0.2)
				S.fade(gx, 0.2)
				S.fade(gz, 0.2)
				S.fade(dB, 0.2)
				S.fade(dR, 0.2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				peek(ps, item)
			end, "zoom_indietro")
		end,
	}
end
