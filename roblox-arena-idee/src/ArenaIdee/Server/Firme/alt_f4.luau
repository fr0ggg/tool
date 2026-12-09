-- ALT F4 (stella G, colpo): sopra il nemico si apre una finestra grigia con la barra del titolo, la "X"
-- rossa e la domanda "CHIUDERE?" con due tasti, SI e NO. Una freccia del mouse gigante scende dal cielo,
-- si ferma sul NO ("MMH..."), ci ripensa e scivola sul SI: "CLIC!". La finestra si abbatte di colpo come
-- una tapparella sul cerchio d'avviso e chi c'e' sotto viene chiuso fuori: lanciato lontano ("CHIUSO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PANEL = Color3.fromRGB(215, 218, 225)
	local BAR = Color3.fromRGB(40, 90, 200)
	local RED = Color3.fromRGB(230, 40, 40)
	local YES = Color3.fromRGB(70, 200, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or RED)
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.4)
			local at, face, win
			local parts = {}
			local cursor, tail
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				at = S.ground(e and G.pos(e) or spot)
				face = G.flatDir(at, G.pos(u))
				if face.Magnitude < 0.1 then
					face = -(dir or S.dir(u))
				end
				-- la finestra in piedi dietro il nemico, rivolta verso chi la usa (cadendo lo copre)
				win = S.face(at - face * (R * 0.6) + UP * 0.1, face)
				parts.panel = S.part({ size = Vector3.new(R * 1.8, R * 1.2, 0.3), color = PANEL, life = 3.2 })
				parts.bar = S.part({ size = Vector3.new(R * 1.8, 0.9, 0.35), color = BAR, life = 3.2 })
				parts.x = S.part({ size = Vector3.new(0.8, 0.7, 0.4), color = c, neon = true, life = 3.2 })
				parts.yes = S.part({ size = Vector3.new(2.2, 1, 0.4), color = YES, life = 3.2 })
				parts.no = S.part({ size = Vector3.new(2.2, 1, 0.4), color = Color3.fromRGB(160, 160, 165), life = 3.2 })
				S.warn(at, R, 1.3, c)
				S.say(at + UP * (R * 1.2 + 2), "CHIUDERE?  SI / NO", BAR, 1.2)
				cursor = S.part({ shape = "Wedge", size = Vector3.new(0.4, 2.4, 1.6), color = Color3.fromRGB(255, 255, 255), life = 3 })
				tail = S.part({ size = Vector3.new(0.4, 1.2, 0.5), color = Color3.fromRGB(20, 20, 20), life = 3 })
			end, "altf4 finestra")
			local fold = 0
			local cur = { pos = nil }
			S.loop(function(dt, t)
				if not (parts.panel and parts.panel.Parent) then
					return t < 0.5
				end
				-- la finestra si abbatte all'indietro, ruotando sul bordo in basso
				local base = win * CFrame.Angles(math.rad(-90) * fold, 0, 0)
				local h = R * 1.2
				parts.panel.CFrame = base * CFrame.new(0, h / 2, 0)
				parts.bar.CFrame = base * CFrame.new(0, h - 0.45, -0.05)
				parts.x.CFrame = base * CFrame.new(R * 0.9 - 0.6, h - 0.45, -0.1)
				parts.yes.CFrame = base * CFrame.new(-1.6, h * 0.3, -0.1)
				parts.no.CFrame = base * CFrame.new(1.6, h * 0.3, -0.1)
				if cursor and cursor.Parent and cur.pos then
					local cf = S.face(cur.pos, -face) * CFrame.Angles(0, 0, math.rad(25))
					cursor.CFrame = cf
					tail.CFrame = cf * CFrame.new(0, -1.3, 0.2)
				end
				return t < 3.3
			end, 3.4)
			-- la freccia: scende sul NO, ci pensa, va sul SI e clicca
			local function btn(x)
				return (win * CFrame.new(x, R * 1.2 * 0.3 - 0.6, -1)).Position
			end
			G.after(0.25, function()
				if not win then
					return
				end
				local a0, a1 = btn(1.6) + UP * 25, btn(1.6)
				S.anim(0.35, function(a)
					cur.pos = a0:Lerp(a1, S.ease.out(a))
				end)
			end, "altf4 freccia")
			G.after(0.75, function()
				if not (win and cursor and cursor.Parent) then
					return
				end
				S.say(cursor, "MMH...", BAR, 0.5)
				local a0, a1 = btn(1.6), btn(-1.6)
				S.anim(0.35, function(a)
					cur.pos = a0:Lerp(a1, S.ease.inOut(a))
				end)
			end, "altf4 ripensa")
			G.after(1.25, function()
				if not (win and S.alive(rec)) then
					return
				end
				S.show("label", btn(-1.6) + UP * 2, { tx = "CLIC!", c = YES })
				cur.pos = btn(-1.6) - face * 0.4 - UP * 0.3
				S.anim(0.2, function(a)
					fold = a * a
				end)
			end, "altf4 clic")
			G.after(1.5, function()
				if not (at and S.alive(rec) and u.alive) then
					return
				end
				S.fx("thud", { pos = at, r = R })
				S.shake(at, 1)
				S.show("label", at + UP * 5, { tx = "CHIUSO!", c = c, size = 1.4 })
				S.hit(u, at, R, 16 * k, { knock = 90, up = 35, fx = item.fx, bag = rec })
				G.after(0.9, function()
					for _, p in pairs(parts) do
						S.fade(p, 0.4)
					end
					if cursor then
						S.fade(cursor, 0.3)
						S.fade(tail, 0.3)
					end
				end, "altf4 via")
			end, "altf4 chiude")
		end,
	}
end
