-- SCARTOFFIE (stella K, strike): la pioggia di pratiche che impiccia resta. In piu' sotto il nemico
-- plana un MODULO gigante con tre caselle vuote (il cerchio e' l'avviso). "SI'! SI'! SI'!": tre grosse
-- spunte verdi cadono nelle caselle una alla volta, poi una penna enorme scarabocchia la firma a zig zag,
-- "FIRMATO!". Alla fine il foglio scatta su come una molla e lo spedisce via: "PRATICA EVASA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local INK = Color3.fromRGB(30, 50, 150)
	local GREEN = Color3.fromRGB(40, 170, 70)
	local BOX = Color3.fromRGB(120, 120, 130)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PAPER
			local c = G.fxColor(item.fx, INK)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.2
				local base = S.face(P + UP * 0.1, d)
				local sheet = S.part({ size = Vector3.new(7, 0.15, 9), cf = base * CFrame.new(0, 9, 0), color = cP, life = L })
				local stuff = {}
				-- il foglio plana dondolando
				S.anim(0.4, function(a)
					local sway = math.sin(a * 10) * 0.25 * (1 - a)
					sheet.CFrame = base * CFrame.new(sway * 4, 9 * (1 - S.ease.out(a)), 0) * CFrame.Angles(sway, 0, sway)
				end, function()
					for i = 1, 3 do
						stuff[#stuff + 1] = S.part({ size = Vector3.new(1.4, 0.06, 1.4), cf = base * CFrame.new(-2, 0.12, -2.8 + (i - 1) * 2.2), color = BOX, life = L })
					end
				end)
				S.warn(P, 4.5, 1.8, c)
				S.say(P + UP * 7, "MODULO 27/B", INK, 0.7)
				-- tre spunte
				for i = 1, 3 do
					G.after(0.5 + (i - 1) * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local at = base * CFrame.new(-2, 0.2, -2.8 + (i - 1) * 2.2)
						local s1 = S.part({ size = Vector3.new(0.35, 0.15, 0.9), color = GREEN, life = L })
						local s2 = S.part({ size = Vector3.new(0.35, 0.15, 1.9), color = GREEN, life = L })
						stuff[#stuff + 1] = s1
						stuff[#stuff + 1] = s2
						S.anim(0.15, function(a)
							local y = 5 * (1 - a)
							s1.CFrame = at * CFrame.new(-0.35, y, 0.2) * CFrame.Angles(0, 0.8, 0)
							s2.CFrame = at * CFrame.new(0.45, y, -0.25) * CFrame.Angles(0, -0.6, 0)
						end)
						S.show("label", at.Position + UP * 3, { tx = "SI'!", c = GREEN, size = 0.7 })
						S.hit(u, P, 4.5, 1.5 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
					end, "scartoffie spunta")
				end
				-- la penna firma a zig zag
				G.after(1.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local pts = {}
					for i = 0, 6 do
						local z = (i % 2 == 0) and 2.2 or 3.4
						pts[i + 1] = (base * CFrame.new(-2.6 + 5.2 * i / 6, 0.15, z)).Position
					end
					local body = S.part({ size = Vector3.new(0.5, 4, 0.5), color = INK, life = 1.2 })
					local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(220, 200, 80), mat = "Metal", life = 1.2 })
					local done = 0
					S.anim(0.6, function(a)
						local f = a * 6
						local i = math.min(6, math.floor(f) + 1)
						local p = pts[i]:Lerp(pts[i + 1] or pts[i], f - (i - 1))
						tip.CFrame = CFrame.new(p + UP * 0.2)
						body.CFrame = CFrame.new(p + UP * 0.2) * CFrame.Angles(0.45, 0, 0.3) * CFrame.new(0, 2.1, 0)
						while done < i - 1 do
							done = done + 1
							local a1, b1 = pts[done], pts[done + 1]
							stuff[#stuff + 1] = S.part({ size = Vector3.new(0.25, 0.06, (b1 - a1).Magnitude), cf = CFrame.lookAt((a1 + b1) / 2, b1), color = c, life = L })
						end
					end, function()
						S.fade(body, 0.2)
						S.fade(tip, 0.2)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FIRMATO!", c = c, size = 1.1 })
						S.hit(u, P, 4.5, 3 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
						S.warn(P, 4.5, 0.55, GREEN)
					end)
				end, "scartoffie firma")
				-- il foglio scatta su
				G.after(2.45, function()
					for i = 1, #stuff do
						S.fade(stuff[i], 0.15)
					end
					S.anim(0.25, function(a)
						if sheet.Parent then
							sheet.CFrame = base * CFrame.new(0, 0, -4.5) * CFrame.Angles(-1.6 * S.ease.out(a), 0, 0) * CFrame.new(0, 0, 4.5)
						end
					end, function()
						S.fade(sheet, 0.4)
					end)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "PRATICA EVASA!", c = GREEN, size = 1.3 })
					S.show("props", P + UP * 2, { c = cP, n = 8, mode = "wedge" })
					S.hit(u, P, 4.5, 7 * k, { knock = 20, up = 22, fx = item.fx, bag = rec })
				end, "scartoffie evasa")
			end, "scartoffie")
		end,
	}
end
