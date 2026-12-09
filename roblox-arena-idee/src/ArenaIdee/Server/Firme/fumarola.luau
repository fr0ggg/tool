-- FUMAROLA (stella K, trappola): i buchi che sbuffano zolfo restano. In piu' attorno al nemico spuntano tre
-- bocche fumanti tra i cristalli gialli, una piccola, una media e una grande: e' un ORGANO A VAPORE! Suonano
-- una alla volta, "FUU!", "FII!", "FOO!", con le note che volano (ogni volta il cerchio avvisa), poi tutte
-- insieme: "ACCORDO!", e una colonna di vapore giallo sbalza il nemico in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(235, 215, 70)
	local GREY = Color3.fromRGB(220, 220, 205)
	local ROCK = Color3.fromRGB(90, 85, 80)
	local SOUNDS = { "FUU!", "FII!", "FOO!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, cY)
			local L = 3.4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local vents, steam, pos = {}, {}, {}
				for i = 1, 3 do
					local a = i * math.pi * 2 / 3
					local s = 0.7 + i * 0.3
					pos[i] = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3)
					vents[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2 * s, 1.6 * s, 1.6 * s), color = ROCK, mat = "Slate", life = L,
						cf = CFrame.new(pos[i] - UP * 1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.2 * s, 0.7), color = cY, neon = true, life = L,
						cf = CFrame.new(pos[i] + Vector3.new(0.9 * s, 0.5, 0.3)) * CFrame.Angles(0, a, 0) })
					steam[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2 * s, 1.2 * s), color = cG, transp = 1, life = L })
				end
				S.anim(0.3, function(a)
					for i = 1, 3 do
						if vents[i].Parent then
							vents[i].CFrame = CFrame.new(pos[i] + UP * (0.6 * S.ease.back(a) - 0.6)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
				end)
				-- un soffio: la colonna di vapore sale e scende, piegata verso il nemico
				local function puff(i, h, time)
					local s = steam[i]
					S.anim(time, function(a)
						if not s.Parent then
							return
						end
						local hh = h * math.sin(a * math.pi)
						local top = pos[i]:Lerp(P, 0.6) + UP * hh
						local bot = pos[i] + UP * 0.2
						s.Transparency = 0.35
						s.Size = Vector3.new((top - bot).Magnitude + 0.1, s.Size.Y, s.Size.Z)
						s.CFrame = CFrame.lookAt((top + bot) / 2, top) * CFrame.Angles(0, math.pi / 2, 0)
					end, function()
						if s.Parent then
							s.Transparency = 1
						end
					end)
				end
				S.say(P + UP * 6, "UN ORGANO A VAPORE!", cY, 0.7)
				local seq = {}
				for i = 1, 3 do
					local t0 = 0.1 + (i - 1) * 0.6
					seq[#seq + 1] = { t0, function()
						if S.alive(rec) then
							S.warn(P, 3.6, 0.55, c)
						end
					end }
					seq[#seq + 1] = { t0 + 0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						puff(i, 3 + i * 1.5, 0.45)
						S.show("label", pos[i] + UP * (4 + i), { tx = SOUNDS[i], c = cY, size = 0.8 + i * 0.1 })
						S.show("glyphs", pos[i] + UP * 2, { tx = "♪", c = cY, n = 3, mode = "rise" })
						S.hit(u, P, 3.6, 3 * k, { knock = 2, up = 4, fx = item.fx, bag = rec })
					end }
				end
				seq[#seq + 1] = { 1.95, function()
					if S.alive(rec) then
						S.say(P + UP * 7, "TUTTE INSIEME!", cY, 0.6)
						S.warn(P, 4.5, 0.8, Color3.fromRGB(255, 150, 40))
					end
				end }
				seq[#seq + 1] = { 2.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						puff(i, 9, 0.6)
					end
					S.show("label", P + UP * 9, { tx = "ACCORDO!", c = cY, size = 1.4 })
					S.fx("geyser", { c = cY, pos = P, r = 3 })
					S.show("glyphs", P + UP * 3, { tx = "♪", c = cY, c2 = cG, n = 8, mode = "burst" })
					S.hit(u, P, 4.5, 8 * k, { knock = 10, up = 18, fx = item.fx, bag = rec })
				end }
				seq[#seq + 1] = { 3.2, function()
					for i = 1, 3 do
						S.fade(vents[i], 0.3)
					end
				end }
				S.seq(seq)
			end, "fumarola")
		end,
	}
end
