-- JEANS (stella L, throw): i jeans bagnati lanciati in faccia restano. In piu' vola ad arco un paio di
-- JEANS GIGANTI fradici che atterrano in piedi sopra il nemico, con lui dentro: "SPLOSH!". Le gambe dei
-- pantaloni lo stringono come in un abbraccio bagnato, poi i jeans si STRIZZANO da soli girando come
-- un panno e spruzzano acqua dappertutto, finche' "SPLAT!": lo scaraventano via e crollano a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DENIM = Color3.fromRGB(50, 90, 160)
	local LIGHT = Color3.fromRGB(120, 170, 220)
	local STITCH = Color3.fromRGB(230, 150, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c1 = item.colors[1] or DENIM
			local c2 = item.colors[2] or LIGHT
			local water = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local O = G.pos(u) + UP * 5
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local F = CFrame.lookAt(P, P - d)
				local R = F - F.Position
				local top = P + UP * 6.8 * sz
				local st = { pos = O, yaw = 0, hug = 0, tilt = 0 }
				local parts = {}
				local function mk(size, color, mat)
					local p = S.part({ size = size * sz, color = color, mat = mat or "Fabric", life = 3.6 })
					parts[#parts + 1] = p
					return p
				end
				local waist = mk(Vector3.new(4.8, 1.2, 1.9), c1)
				local legs = { mk(Vector3.new(2.1, 6, 1.7), c1), mk(Vector3.new(2.1, 6, 1.7), c1) }
				local seams = { mk(Vector3.new(0.15, 5.4, 0.1), STITCH), mk(Vector3.new(0.15, 5.4, 0.1), STITCH) }
				local button = mk(Vector3.new(0.5, 0.5, 0.2), c2, "Metal")
				S.loop(function()
					if not waist.Parent then
						return false
					end
					local base = CFrame.new(st.pos) * R * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(st.tilt, 0, 0)
					waist.CFrame = base
					button.CFrame = base * CFrame.new(0, 0, -1 * sz)
					for i = 1, 2 do
						local s = i * 2 - 3
						local leg = base * CFrame.new(s * 1.25 * sz, -0.5 * sz, 0) * CFrame.Angles(0, 0, -s * st.hug * 0.35) * CFrame.new(0, -3 * sz, 0)
						legs[i].CFrame = leg
						seams[i].CFrame = leg * CFrame.new(s * 0.6 * sz, 0, -0.88 * sz)
					end
					return S.alive(rec)
				end, 3.6)
				S.say(O + UP * 3, "SGOCCIOLA...", c2, 0.8)
				S.warn(P, 4 * sz, 1.0, water)
				S.anim(0.85, function(a)
					st.pos = O:Lerp(top, a) + UP * (8 * 4 * a * (1 - a))
					st.yaw = a * math.pi * 4
				end)
				S.seq({
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SPLOSH!", c = water, size = 1.2 })
						S.fx("thud", { pos = P, r = 4 })
						S.show("props", P + UP * 2, { c = water, n = 8, mode = "ball" })
						S.hit(u, P, 4 * sz, 6 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
						S.say(P + UP * 10, "ABBRACCIO BAGNATO!", c2, 1)
						S.warn(P, 6 * sz, 1.15, water)
						S.anim(0.3, function(a)
							st.hug = S.ease.back(a)
						end)
					end },
					{ 1.15, function()
						S.show("label", P + UP * 10, { tx = "STRIZZA!", c = c2, size = 1.1 })
						S.anim(0.85, function(a)
							st.yaw = math.pi * 4 + a * a * math.pi * 6
						end)
					end },
					{ 1.45, function()
						S.show("props", P + UP * 3, { c = water, n = 12, mode = "ball" })
						S.show("ring", P, { c = water, r = 6 * sz })
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SPLAT!", c = water, size = 1.4 })
						S.fx("geyser", { c = water, pos = P, r = 5 * sz })
						S.hit(u, P, 6 * sz, 8 * k, { knock = 28, up = 8, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.hug = 1 - a
							st.tilt = math.pi / 2 * S.ease.bounce(a)
							st.pos = top:Lerp(P + UP * 1.2, a)
						end)
					end },
					{ 2.7, function()
						for i = 1, #parts do
							if parts[i].Parent then
								S.fade(parts[i], 0.4)
							end
						end
					end },
				})
			end, "jeans")
		end,
	}
end
