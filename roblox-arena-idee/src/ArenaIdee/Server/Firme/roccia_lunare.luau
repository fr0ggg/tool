-- ROCCIA LUNARE (stella L, throw): la roccia rimbalza altissima con la gravita' lunare come sempre. In
-- piu' una roccia lunare grossa, con due occhioni, atterra accanto al nemico e ha nostalgia: "VOGLIO LA
-- MAMMA LUNA!". In cielo spunta la falce di luna e scende un raggio d'argento (il cerchio e' l'avviso):
-- la roccia sale verso casa e si porta su anche il nemico... ma la luna fa "SEI TROPPO PESANTE!": TONF!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(175, 175, 180)
	local DARKG = Color3.fromRGB(120, 120, 128)
	local MOON = Color3.fromRGB(245, 245, 225)
	local NIGHT = Color3.fromRGB(30, 35, 60)
	local SILVER = Color3.fromRGB(200, 220, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREY
			local c = G.fxColor(item.fx, SILVER)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = S.ground(E + side * 3)
				local C = S.ground(E + side * 1.5)
				local L = 3.8
				local rock = S.part({ shape = "Ball", size = Vector3.new(3, 2.6, 3), color = cG, mat = "Slate", life = L })
				local bits = {}
				local offs = { { 0.3, -0.45, 1.25, 0.5, Color3.new(1, 1, 1) }, { 0.3, 0.45, 1.25, 0.5, Color3.new(1, 1, 1) }, { 0.8, -0.8, -0.9, 0.9, DARKG }, { -0.4, 1, 0.6, 0.7, DARKG } }
				for i = 1, #offs do
					local o = offs[i]
					bits[i] = S.part({ shape = "Ball", size = Vector3.new(o[4], o[4], o[4]), color = o[5], mat = (i <= 2) and "SmoothPlastic" or "Slate", life = L })
				end
				local st = { p = G.pos(u) + UP * 3, face = 0 }
				S.loop(function(dt, t)
					if not rock.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.p, st.p - d) * CFrame.Angles(0, st.face, 0)
					rock.CFrame = cf
					for i = 1, #offs do
						local o = offs[i]
						bits[i].CFrame = cf * CFrame.new(o[2], o[1], -o[3])
					end
					return true
				end, L)
				S.warn(B, 2.4, 0.6, c)
				local p0 = st.p
				S.anim(0.6, function(a)
					st.p = p0:Lerp(B + UP * 1.3, a) + UP * (8 * 4 * a * (1 - a))
				end, function()
					S.fx("thud", { pos = B, r = 2.5 })
					S.say(rock, "VOGLIO LA MAMMA LUNA!", MOON, 1)
				end)
				local Pm = C + UP * 24
				local moon, bite, beam
				S.seq({
					{ 0.6, function()
						moon = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = MOON, neon = true, life = 3 })
						bite = S.part({ shape = "Ball", size = Vector3.new(5.6, 5.6, 5.6), color = NIGHT, life = 3 })
						moon.CFrame = CFrame.new(Pm)
						bite.CFrame = CFrame.new(Pm - d * 1.2 + side * 1.8)
						beam = S.part({ shape = "Cylinder", size = Vector3.new(22, 8, 8), color = SILVER, neon = true, transp = 0.85, life = 2, cf = CFrame.new(C + UP * 11) * CFrame.Angles(0, 0, math.pi / 2) })
						S.warn(C, 4.5, 0.6, c)
					end },
					{ 1.2, function()
						local q0 = st.p
						S.anim(0.8, function(a)
							st.p = q0 + UP * (10 * S.ease.out(a))
							st.face = math.sin(a * 12) * 0.3
						end)
						S.say(rock, "TORNO A CASA!", MOON, 0.8)
						S.show("sparkle", C + UP * 3, { c = SILVER, n = 10 })
						if not (S.alive(rec) and u.alive) then
							return
						end
						local _, list = S.hit(u, C, 4.5, 3 * k, { knock = 0, up = 22, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "lift", 1.2, 1, u)
						end
					end },
					{ 2.0, function()
						if moon and moon.Parent then
							S.say(moon, "SEI TROPPO PESANTE!", MOON, 0.8)
						end
						if beam then
							S.fade(beam, 0.3)
						end
						S.warn(C, 4.5, 0.8, c)
					end },
					{ 2.6, function()
						local q0 = st.p
						S.anim(0.2, function(a)
							st.p = q0:Lerp(C + UP * 1.3, a * a)
						end, function()
							S.say(rock, "UFFA...", cG, 0.7)
						end)
						if moon then
							S.fade(moon, 0.5)
							S.fade(bite, 0.5)
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						G.after(0.2, function()
							S.show("label", C + UP * 6, { tx = "TONF!", c = cG, size = 1.4 })
							S.fx("crater", { pos = C, r = 4 })
							S.fx("quake", { pos = C, r = 5 })
							S.hit(u, C, 4.5, 7 * k, { knock = 14, fx = item.fx, bag = rec })
						end, "roccia tonf")
					end },
					{ 3.2, function()
						S.fade(rock, 0.3)
						for i = 1, #bits do
							S.fade(bits[i], 0.3)
						end
					end },
				})
			end, "roccia_lunare")
		end,
	}
end
