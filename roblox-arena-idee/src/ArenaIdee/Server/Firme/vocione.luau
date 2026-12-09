-- VOCIONE (stella O, strike): il rimbombo che spazza via chi hai davanti resta. In piu' la tua voce e'
-- cosi' grossa che il FUMETTO della frase pesa una tonnellata: la nuvoletta bianca "UOOOH!" si gonfia
-- davanti alla tua bocca, si affloscia ("...PESA!") e cade ad arco sul nemico (il cerchio avvisa): "TONF!".
-- Poi si rompe e le sue lettere giganti, U, O, H, rotolano fuori e gli franano attorno: "BADABUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(30, 30, 40)
	local SIDE = CFrame.Angles(0, math.pi / 2, 0)
	local LETTERS = { "U", "O", "H" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or WHITE
			local cI = item.colors[1] or INK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				local d = S.dir(u)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + d * 14))
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local L = 3.4
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6.6, 6.6), color = cI, life = L })
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 6, 6), color = cB, mat = "SmoothPlastic", life = L })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(0.7, 2, 1.6), color = cB, life = L })
				-- st.pos = centro della nuvoletta, st.s = grandezza, st.sag = quanto si affloscia
				local st = { pos = G.pos(u) + UP * 4 + d * 3, s = 0.1, sag = 0, tilt = 0 }
				S.loop(function()
					if not disc.Parent then
						return false
					end
					local F = S.face(st.pos, d) * CFrame.Angles(st.tilt, 0, 0)
					local s = st.s
					disc.Size = Vector3.new(0.8, 6 * s, 6 * s * (1 + st.sag * 0.4))
					rim.Size = Vector3.new(0.6, 6.6 * s, 6.6 * s * (1 + st.sag * 0.4))
					disc.CFrame = F * SIDE
					rim.CFrame = F * CFrame.new(0, 0, 0.3) * SIDE
					tail.CFrame = F * CFrame.new(-1.2 * s, -3.3 * s, 0) * CFrame.Angles(0, math.pi, math.pi)
					tail.Size = Vector3.new(0.7, 2 * s, 1.6 * s)
					return S.alive(rec)
				end, L)
				S.say(u.model, "ehm ehm...", Color3.new(1, 1, 1), 0.4)
				S.anim(0.45, function(a)
					st.s = 0.1 + 0.9 * S.ease.back(a)
				end)
				G.after(0.3, function()
					S.say(disc, "UOOOH!", cI, 0.9)
				end, "vocione testo")
				S.seq({
					{ 0.55, function()
						S.say(st.pos + UP * 4, "...PESA!", c, 0.5)
						local p0 = st.pos
						S.anim(0.3, function(a)
							st.sag = a
							st.pos = p0 - UP * 1.2 * a
						end)
					end },
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 8 then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 4.5, 0.7, c)
						local from = st.pos
						S.anim(0.7, function(a)
							st.pos = from:Lerp(P + UP * 2.6, a * a) + UP * math.sin(a * math.pi) * 5
							st.tilt = -1.3 * a
						end)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TONF!", c = cI, size = 1.4 })
						S.shake(P, 1)
						S.fx("thud", { pos = P, r = 4 })
						S.hit(u, P, 4.5, 7 * k, { knock = 4, stun = 0.7, fx = item.fx, bag = rec })
						S.warn(P, 5.5, 0.6, c)
					end },
					{ 1.75, function()
						if not S.alive(rec) then
							return
						end
						S.fade(disc, 0.3)
						S.fade(rim, 0.3)
						S.fade(tail, 0.3)
						S.show("glyphs", P + UP * 2, { tx = "!", c = cI, n = 6, mode = "burst" })
						for i = 1, 3 do
							local a = (i / 3) * math.pi * 2
							local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3) + UP * 1.2
							local blk = S.part({ size = Vector3.new(2, 2.4, 0.8), color = cI, life = 1.6, cf = CFrame.new(P + UP * 2) })
							S.say(blk, LETTERS[i], cB, 1)
							S.fly(blk, P + UP * 2, to, 0.55, 3, function()
								S.fade(blk, 0.6)
							end, 2)
						end
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "BADABUM!", c = c, size = 1.3 })
						S.show("ring", P + UP, { c = cI, r = 6 })
						local _, list = S.hit(u, P, 5.5, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
					end },
				})
			end, "vocione fumetto")
		end,
	}
end
