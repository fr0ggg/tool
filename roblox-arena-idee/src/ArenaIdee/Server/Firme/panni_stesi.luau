-- PANNI STESI (stella Q, trap): le trappole dove i nemici si impigliano nel bucato restano. In piu' ai lati
-- del nemico spuntano due pali con il FILO DEL BUCATO: magliette, calzini e un asciugamano a righe che,
-- appena arriva il vento, "FIUUU!", si mettono a ballare in fila lungo il filo: "BUCATO IN FESTA!". Il filo
-- si abbassa fino al nemico e lo impiglia (il cerchio e' l'avviso), poi si tende come una fionda,
-- "TEEENDI...", e "TOING!": lo spara in alto tra mollette e calzini volanti. "ASCIUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local ROPE = Color3.fromRGB(235, 235, 225)
	local CLOTHES = {
		{ size = Vector3.new(1.8, 1.9, 0.12), arm = true },
		{ size = Vector3.new(0.6, 1.7, 0.12), foot = true },
		{ size = Vector3.new(2, 2.6, 0.12), stripe = true },
		{ size = Vector3.new(1.6, 1.8, 0.12), arm = true },
	}

	local function bar(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(0.15, 0.15, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local c2 = item.colors[2] or Color3.fromRGB(120, 190, 240)
			local cols = { c1, Color3.fromRGB(255, 170, 60), c2, Color3.fromRGB(240, 120, 170) }
			local c = G.fxColor(item.fx, c2)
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
				local s = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local poles, ropes, cloth, extra = {}, {}, {}, {}
				for j = 1, 2 do
					poles[j] = S.part({ size = Vector3.new(0.5, 7, 0.5), color = WOOD, mat = "Wood", life = L })
					ropes[j] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = ROPE, life = L })
				end
				for i = 1, 4 do
					local cl = CLOTHES[i]
					cloth[i] = S.part({ size = cl.size, color = cols[i], mat = "Fabric", life = L })
					if cl.arm then
						extra[i] = S.part({ size = Vector3.new(cl.size.X + 1, 0.6, 0.12), color = cols[i], mat = "Fabric", life = L })
					elseif cl.foot then
						extra[i] = S.part({ size = Vector3.new(0.9, 0.5, 0.12), color = cols[i], mat = "Fabric", life = L })
					else
						extra[i] = S.part({ size = Vector3.new(cl.size.X + 0.02, 0.4, 0.14), color = c1, mat = "Fabric", life = L })
					end
				end
				-- y: pali che escono; sag: quanto pende il filo al centro; wind: svolazzo; dance: passo di ballo
				local st = { y = -7, sag = 0.8, wind = 0.2, dance = 0, stop = false }
				S.loop(function(dt, t)
					if st.stop or not poles[1].Parent then
						return false
					end
					local A = P - s * 6 + UP * (6.6 + st.y)
					local B = P + s * 6 + UP * (6.6 + st.y)
					for j = 1, 2 do
						local side = (j == 1) and -1 or 1
						poles[j].CFrame = S.face(P + s * side * 6 + UP * (3.5 + st.y), d)
					end
					local M = (A + B) / 2 - UP * st.sag
					bar(ropes[1], A, M)
					bar(ropes[2], M, B)
					for i = 1, 4 do
						local f = math.clamp(0.2 * i + math.sin(t * 6 + i) * 0.05 * st.dance, 0.08, 0.92)
						local q
						if f < 0.5 then
							q = A:Lerp(M, f * 2)
						else
							q = M:Lerp(B, (f - 0.5) * 2)
						end
						local h = CLOTHES[i].size.Y
						local sw = math.sin(t * 9 + i * 1.7) * st.wind
						local cf = CFrame.lookAt(q, q + d) * CFrame.Angles(sw, 0, math.sin(t * 6 + i) * 0.3 * st.dance) * CFrame.new(0, -h / 2, 0)
						cloth[i].CFrame = cf
						if CLOTHES[i].arm then
							extra[i].CFrame = cf * CFrame.new(0, h / 2 - 0.3, 0)
						elseif CLOTHES[i].foot then
							extra[i].CFrame = cf * CFrame.new(0.3, -h / 2 + 0.25, 0)
						else
							extra[i].CFrame = cf * CFrame.new(0, -0.5, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -7 * (1 - S.ease.back(a))
				end)
				S.say(P + UP * 9, "FIUUU!", ROPE, 0.6)
				S.seq({
					{ 0.35, function()
						st.wind = 0.9
						st.dance = 1
						S.show("label", P + UP * 10, { tx = "BUCATO IN FESTA!", c = c2, size = 0.9 })
						S.warn(P, 3.5, 0.7, c)
					end },
					{ 0.55, function()
						S.anim(0.5, function(a)
							st.sag = 0.8 + 4.4 * S.ease.inOut(a)
						end)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "IMPIGLIATO!", c = c1, size = 0.9 })
						local n, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
					end },
					{ 1.25, function()
						st.dance = 0
						S.say(P + UP * 7, "TEEENDI...", c2, 0.8)
						S.warn(P, 4, 0.75, c)
						S.anim(0.7, function(a)
							st.sag = 5.2 + 1.3 * a
						end)
					end },
					{ 2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- il filo scatta in su oltre i pali e poi oscilla fino a tornare a posto
						S.anim(0.6, function(a)
							st.sag = -3 + 3.8 * S.ease.elastic(a)
						end)
						S.show("label", P + UP * 8, { tx = "TOING!", c = c, size = 1.4 })
						S.show("props", P + UP * 3, { c = cols[2], c2 = cols[4], n = 10, size = 0.5 })
						S.hit(u, P, 4, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						st.wind = 0.3
						S.show("label", P + UP * 9, { tx = "ASCIUTTO!", c = c1, size = 1 })
						S.show("sparkle", P + UP * 5, { c = c1, n = 6 })
					end },
					{ 3.1, function()
						st.stop = true
						for j = 1, 2 do
							S.fade(poles[j], 0.35)
							S.fade(ropes[j], 0.35)
						end
						for i = 1, 4 do
							S.fade(cloth[i], 0.35)
							S.fade(extra[i], 0.35)
						end
					end },
				})
			end, "panni_stesi")
		end,
	}
end
