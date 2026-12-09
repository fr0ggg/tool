-- DISLIKE (stella G, colpo): sopra il nemico parte un contatore rosso che sale da solo, "1... 12...
-- 340... 2048... 9999!", e a ogni scatto un pollicino all'ingiu' gli piove in testa dentro il cerchio
-- rosso (l'avviso). A 9999 dietro di lui si alza dal terreno il pollicione gigante, traballa e gli
-- crolla addosso con un "DISLIKE!" che fa tremare tutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local COUNT = { "1", "12", "340", "2048", "9999!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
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
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
					d = G.flatDir(G.pos(u), at)
					S.warn(at, R, 1.7, c)
					S.say(u.model, "NON MI PIACE!", red, 0.8)
				end },
			})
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
			-- il pollicione: sale dietro il nemico, traballa e crolla
			G.after(1.6, function()
				if not (at and S.alive(rec) and u.alive) then
					return
				end
				local base = at + d * (R + 1.5)
				local h = 7 * sz
				local cf0 = S.face(base, -d)
				local big = S.model(item, { height = h })
				S.remove(big, 2.4)
				S.warn(at, R, 0.85, c)
				S.anim(0.4, function(a)
					if big.Parent then
						S.place(big, cf0 * CFrame.new(0, -h * (1 - S.ease.out(a)), 0))
					end
				end, function()
					S.say(big, "9999!", red, 0.6)
					S.anim(0.45, function(a)
						if big.Parent then
							S.place(big, cf0 * CFrame.Angles(math.sin(a * 25) * 0.08, 0, 0))
						end
					end, function()
						S.anim(0.3, function(a)
							if big.Parent then
								S.place(big, cf0 * CFrame.Angles(-1.45 * a * a, 0, 0))
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", at + UP * 6, { tx = "DISLIKE!", c = red, size = 1.4 })
							S.shake(at, 1.5)
							S.fx("thud", { pos = at, r = R })
							S.hit(u, at, R, 14 * k, { knock = 40, stun = 0.5, fx = item.fx, bag = rec })
							S.fade(big, 0.6)
						end)
					end)
				end)
			end, "dislike")
		end,
	}
end
