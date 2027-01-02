-- DISLIKE (stella G, colpo): sopra il nemico parte un contatore rosso che sale da solo, "1... 12...
-- 340... 2048... 9999!", e a ogni scatto un pollicino all'ingiu' gli piove addosso dentro il cerchio
-- rosso (l'avviso). A 9999 nel cielo si disegna da sola la FRECCIA DEL GRAFICO, rossa e a zig zag, che
-- scende sempre piu' giu' col pollicione a cavalcioni: "TREND IN CALO!"... e la punta finisce dritta su
-- di lui: "DISLIKE!", e trema tutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local COUNT = { "1", "12", "340", "2048", "9999!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local red = item.colors[1] or RED
			local white = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, red)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 4.5 * sz
			local at, d
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				d = G.flatDir(G.pos(u), at)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				S.warn(at, R, 1.7, c)
				S.say(u.model, "NON MI PIACE!", red, 0.8)
			end, "dislike")
			-- il contatore sale e a ogni scatto piove un pollicino
			for i = 1, #COUNT do
				G.after(0.75 + (i - 1) * 0.28, function()
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * 8, { tx = COUNT[i], c = red, size = 0.6 + i * 0.12 })
					local off = Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10) * R * 0.4
					local land = at + off
					local fist = S.part({ size = Vector3.new(1.1, 0.9, 0.8), color = white, life = 1.2 })
					local thumb = S.part({ size = Vector3.new(0.4, 0.9, 0.4), color = red, neon = true, life = 1.2 })
					S.fly(thumb, land + UP * 13, land + UP * 0.2, 0.35, 0)
					S.fly(fist, land + UP * 13.8, land + UP * 1, 0.35, 0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pop", { pos = land, r = 1.5, c = c })
						S.hit(u, land, 2.4, 2 * k, { knock = 5, fx = item.fx, bag = rec })
						S.fade(fist, 0.2)
						S.fade(thumb, 0.2)
					end)
				end, "dislike")
			end
			-- la freccia del grafico: si disegna a zig zag dal cielo fino al nemico
			G.after(1.65, function()
				if not (at and S.alive(rec) and u.alive) then
					return
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local pts = {
					at - side * 10 + UP * 15,
					at - side * 7 + UP * 9,
					at - side * 5 + UP * 11,
					at - side * 2.8 + UP * 5,
					at - side * 1.6 + UP * 6.5,
					at + UP * 0.6,
				}
				local big = S.model(item, { height = 2.6 * sz })
				S.remove(big, 2)
				local tip = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = red, neon = true, life = 2 })
				local bars = {}
				S.warn(at, R, 0.95, c)
				S.show("label", at + UP * 12, { tx = "TREND IN CALO!", c = red, size = 1.2 })
				local SEG = 0.15
				S.anim(SEG * (#pts - 1), function(a)
					local x = a * (#pts - 1)
					local i = math.min(#pts - 1, math.floor(x) + 1)
					local fr = x - (i - 1)
					for j = 1, i do
						if not bars[j] then
							bars[j] = S.part({ size = Vector3.new(0.5, 0.5, 0.2), color = red, neon = true, life = 1.6 })
						end
						local p0 = pts[j]
						local p1 = (j < i) and pts[j + 1] or p0:Lerp(pts[j + 1], fr)
						local m = (p1 - p0).Magnitude
						if m > 0.05 and bars[j].Parent then
							bars[j].Size = Vector3.new(0.5, 0.5, m)
							bars[j].CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
						end
					end
					local tp = pts[i]:Lerp(pts[i + 1], fr)
					tip.CFrame = CFrame.new(tp)
					if big.Parent then
						S.place(big, S.face(tp + UP * 0.6, d) * CFrame.Angles(0, 0, math.sin(a * 20) * 0.2))
					end
				end)
				G.after(0.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", at + UP * 6, { tx = "DISLIKE!", c = red, size = 1.4 })
					S.shake(at, 1.5)
					S.fx("thud", { pos = at, r = R })
					S.show("props", at + UP * 2, { mode = "cube", c = red, c2 = white, n = 8, size = 0.5 })
					S.hit(u, at, R, 14 * k, { knock = 36, up = 6, stun = 0.5, fx = item.fx, bag = rec })
					S.fade(big, 0.5)
					S.fade(tip, 0.4)
					for j = 1, #bars do
						S.fade(bars[j], 0.5)
					end
				end, "dislike freccia")
			end, "dislike")
		end,
	}
end
