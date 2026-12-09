-- RAGGI COSMICI (stella L, strike): i cinque raggi che cercano i nemici restano. In piu' sopra il nemico
-- scende dallo spazio un raggio-folletto viola che strilla "WIII!" (il cerchio a terra e' l'avviso). A
-- meta' strada sbatte contro l'aria, "PLIN!", e si divide in due folletti piu' piccoli, "WII! WII!", che
-- si dividono ancora in quattro, "wi wi wi wi!": uno SCIAME che piove attorno al nemico lasciando scie di
-- luce. A terra i quattro si riuniscono al centro, "TUTTI INSIEME!", e lo irradiano con un lampo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(190, 90, 255)
	local LIGHT = Color3.fromRGB(240, 230, 255)

	local function trail(a, b, col, life)
		local len = (b - a).Magnitude
		if len < 0.1 then
			return
		end
		local p = S.part({ size = Vector3.new(0.25, 0.25, len), color = col, neon = true, transp = 0.35, life = life, cf = CFrame.lookAt((a + b) / 2, b) })
		S.fade(p, life)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = G.fxColor(item.fx, item.colors[1] or VIOLET)
			local cL = item.colors[2] or LIGHT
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
				S.warn(P, 4.5, 1.5, cV)
				local top, s1 = P + UP * 34, P + UP * 20
				local s2 = { s1 + side * 2.5 - UP * 9, s1 - side * 2.5 - UP * 9 }
				local ends = { P + side * 3 + d * 2, P + side * 3 - d * 2, P - side * 3 + d * 2, P - side * 3 - d * 2 }
				local sprites = {}
				local function sprite(size, from, to, time, fn)
					local b = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = cL, neon = true, life = 2.6 })
					sprites[#sprites + 1] = b
					S.place(b, CFrame.new(from))
					S.fly(b, from, to, time, 0, function()
						trail(from, to, cV, 0.9)
						if fn then
							fn(b)
						end
					end)
					return b
				end
				S.say(top - UP * 4, "WIII!", cV, 0.5)
				sprite(1.6, top, s1, 0.3, function(b)
					S.remove(b)
					S.show("label", s1, { tx = "PLIN!", c = cL, size = 0.8 })
					S.say(s1 - UP * 3, "WII! WII!", cV, 0.5)
					for i = 1, 2 do
						sprite(1.1, s1, s2[i], 0.25, function(b2)
							S.remove(b2)
							S.show("sparkle", s2[i], { c = cV, n = 4 })
							for j = 1, 2 do
								sprite(0.7, s2[i], ends[(i - 1) * 2 + j] + UP * 0.4, 0.3)
							end
						end)
					end
				end)
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 6, "wi wi wi wi!", cL, 0.5)
					S.show("glyphs", P + UP, { tx = "+*", c = cV, n = 8 })
					S.hit(u, P, 4.5, 4 * k, { knock = 4, fx = item.fx, bag = rec })
				end, "raggi_cosmici")
				G.after(1.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, #sprites do
						local b = sprites[i]
						if b.Parent and b.Size.X < 0.9 then
							local p0 = b.Position
							S.fly(b, p0, P + UP * 1.5, 0.2, 1, function()
								trail(p0, P + UP * 1.5, cL, 0.5)
								S.remove(b)
							end)
						end
					end
				end, "raggi_cosmici")
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TUTTI INSIEME!", c = cV, size = 1.2 })
					S.show("spot", P, { c = cV, r = 3 })
					S.flash(P + UP * 2, cL, 6)
					S.hit(u, P, 3.5, 10 * k, { knock = 18, up = 12, stun = 0.4, fx = item.fx, bag = rec })
				end, "raggi_cosmici")
			end, "raggi_cosmici")
		end,
	}
end
