-- TAPPETO (stella E, trappola): un tappeto ricamato si srotola da te verso il nemico (un rotolo che corre
-- a terra). Quando un nemico ci sta sopra le frange tremano e lungo il tappeto si accendono i cerchi
-- (0,55 s); intanto al bordo compare una mano trasparente che afferra l'orlo... e ZAC! lo tira via di
-- scatto: chi c'era sopra vola a gambe all'aria in una nuvola di polvere e vede le stelle. Poi il tappeto
-- torna a posto da solo e la trappola si ricarica (al massimo due volte).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(210, 195, 165)
	local GOLD = Color3.fromRGB(230, 185, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(130, 30, 40)
			local c2 = item.colors[2] or GOLD
			local c3 = item.colors[3] or Color3.fromRGB(30, 40, 110)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 40)
				local f = t and G.flatDir(G.pos(u), G.pos(t)) or (dir or S.dir(u))
				local side = Vector3.new(-f.Z, 0, f.X)
				local start = S.ground(G.pos(u) + f * 3)
				local L = t and math.clamp((G.pos(t) - start).Magnitude + 4, 10, 18) or 14
				local W = 5
				local rug = S.part({ size = Vector3.new(W, 0.12, 1), color = c1, mat = "Fabric", life = 9 })
				local band = S.part({ size = Vector3.new(W - 1, 0.14, 1), color = c2, mat = "Fabric", life = 9 })
				local gem = S.part({ size = Vector3.new(2, 0.16, 2), color = c3, mat = "Fabric", life = 9 })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(W, 1, 1), color = c1, mat = "Fabric", life = 1 })
				local fringes = {}
				for i = 1, 10 do
					fringes[i] = S.part({ size = Vector3.new(0.18, 0.08, 0.6), color = c2, life = 9 })
				end
				local len, shift, shake = 0.2, 0, 0
				S.loop(function(dt, tt)
					if not (S.alive(rec) and rug.Parent) then
						return false
					end
					local center = start + f * (len / 2) + side * shift
					local cf = S.face(center + UP * 0.08, f)
					rug.Size = Vector3.new(W, 0.12, len)
					rug.CFrame = cf
					band.Size = Vector3.new(W - 1, 0.14, math.max(0.2, len - 1))
					band.CFrame = cf
					gem.CFrame = cf * CFrame.Angles(0, math.pi / 4, 0)
					if roll.Parent then
						roll.CFrame = S.face(start + f * len + UP * 0.5, f) * CFrame.Angles(0, math.pi / 2, 0)
					end
					for i = 1, 10 do
						local e = (i <= 5) and -1 or 1
						local x = ((i - 1) % 5 - 2) * (W / 5)
						local j = shake > 0 and (math.random() - 0.5) * shake or 0
						fringes[i].CFrame = cf * CFrame.new(x + j, 0, e * (len / 2 + 0.3) + j)
					end
					return true
				end, 9)
				S.anim(0.5, function(a)
					len = 0.2 + (L - 0.2) * a
				end, function()
					S.remove(roll)
				end)
				S.say(start + UP * 3, "FRUUSH!", c2, 0.6)

				local yanks, busy = 0, false
				local function onRug()
					local center = start + f * (L / 2)
					local out = {}
					local list = S.targets(u.team, center, L / 2 + 1)
					for i = 1, #list do
						local rel = G.pos(list[i].u) - center
						if math.abs(rel:Dot(f)) <= L / 2 + 0.5 and math.abs(rel:Dot(side)) <= W / 2 + 0.5 then
							out[#out + 1] = list[i].u
						end
					end
					return out
				end
				local function yank()
					busy = true
					yanks = yanks + 1
					shake = 0.35
					for i = 1, 3 do
						S.warn(S.ground(start + f * (L * (i - 0.5) / 3)), 2.6, 0.55, c2)
					end
					local hand = S.prop("glove", "hand", { Color3.fromRGB(220, 230, 255), Color3.fromRGB(220, 230, 255) }, 2)
					for _, d in ipairs(hand:GetDescendants()) do
						if d:IsA("BasePart") then
							d.Transparency = 0.6
						end
					end
					S.remove(hand, 1.2)
					local edge = start + f * (L / 2) - side * (W / 2 + 1.2) + UP * 0.8
					S.place(hand, S.face(edge, side))
					S.say(edge + UP * 2, "...", Color3.new(1, 1, 1), 0.5)
					G.after(0.55, function()
						shake = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						local list = onRug()
						S.anim(0.18, function(a)
							shift = -7 * a
							if hand.Parent then
								S.place(hand, S.face(edge - side * 7 * a, side))
							end
						end)
						S.show("label", start + f * (L / 2) + UP * 4, { tx = "ZAC!", c = c2, size = 1.4 })
						for i = 1, #list do
							local v = list[i]
							S.hitOne(u, v, 7 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
							G.knock(v, side * 25 + UP * 55)
							S.show("smoke", v, { c = DUST, n = 10, dur = 1.2 })
							S.show("glyphs", v, { tx = "★", c = GOLD, n = 5, mode = "spin", dur = 1.4 })
						end
						-- il tappeto torna a posto
						G.after(1.2, function()
							S.anim(0.6, function(a)
								shift = -7 * (1 - a)
							end, function()
								busy = false
							end)
						end, "tappeto")
					end, "tappeto")
				end
				S.loop(function(dt, tt)
					if not (S.alive(rec) and u.alive) or yanks >= 2 then
						return false
					end
					if tt > 0.55 and not busy and onRug()[1] then
						yank()
					end
					return true
				end, 8.5)
			end, "tappeto")
		end,
	}
end
