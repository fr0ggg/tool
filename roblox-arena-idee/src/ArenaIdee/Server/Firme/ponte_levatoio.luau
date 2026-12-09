-- PONTE LEVATOIO (stella J, colpo dal cielo): davanti a te sale da terra il portone di un castello col
-- ponte alzato e le catene. "GIU' IL PONTE!": per terra si accende la striscia, le catene sferragliano
-- "CLANG! CLANG!" e il ponte si abbatte sul nemico: "SBAM!". Ma non resta giu': il ponte si illumina,
-- "SU IL PONTE!", e scatta all'indietro come una catapulta, lanciando in aria chi ci e' rimasto sopra.
-- Poi il portone sprofonda di nuovo sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(95, 65, 40)
	local IRON = Color3.fromRGB(80, 80, 88)
	local STONE = Color3.fromRGB(150, 145, 135)

	local function bar(p, a, b)
		if p.Parent then
			p.Size = Vector3.new((b - a).Magnitude, p.Size.Y, p.Size.Z)
			p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end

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
			local k = S.mul(item)
			local wood = item.colors[1] or WOOD
			local iron = item.colors[2] or IRON
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 70))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local O = G.pos(u)
				local d = e and G.flatDir(O, G.pos(e)) or dir
				if d.Magnitude < 0.1 then
					d = dir
				end
				local G0 = S.ground(O + d * 2)
				local dist = e and (G.pos(e) - G0).Magnitude or 14
				local L = math.clamp(dist + 4, 12, 22)
				local W = 6
				local face = S.face(G0, d)
				local st = { y = -11, ang = math.pi / 2 }
				local frame = {
					{ S.part({ size = Vector3.new(2, 10, 2), color = STONE, mat = "Slate", life = 4 }), CFrame.new(-W / 2 - 1, 5, 0) },
					{ S.part({ size = Vector3.new(2, 10, 2), color = STONE, mat = "Slate", life = 4 }), CFrame.new(W / 2 + 1, 5, 0) },
					{ S.part({ size = Vector3.new(W + 4, 1.6, 2), color = STONE, mat = "Slate", life = 4 }), CFrame.new(0, 10.8, 0) },
					{ S.part({ size = Vector3.new(W, 8, 0.3), color = Color3.fromRGB(20, 18, 15), life = 4 }), CFrame.new(0, 4, 0.8) },
				}
				local bridge = S.part({ size = Vector3.new(W, 0.6, L), color = wood, mat = "WoodPlanks", life = 4 })
				local chains = {
					S.part({ size = Vector3.new(1, 0.3, 0.3), color = iron, mat = "Metal", life = 4 }),
					S.part({ size = Vector3.new(1, 0.3, 0.3), color = iron, mat = "Metal", life = 4 }),
				}
				S.loop(function(dt, t)
					if not bridge.Parent then
						return false
					end
					local B = face * CFrame.new(0, st.y, 0)
					for i = 1, #frame do
						frame[i][1].CFrame = B * frame[i][2]
					end
					local hinge = B * CFrame.new(0, 0.3, -1) * CFrame.Angles(st.ang, 0, 0)
					bridge.CFrame = hinge * CFrame.new(0, 0, -L / 2)
					for i = 1, 2 do
						local sx = (i == 1) and -1 or 1
						bar(chains[i], (B * CFrame.new(sx * (W / 2 + 0.5), 9.5, -1)).Position, (hinge * CFrame.new(sx * (W / 2 - 0.3), 0, -L)).Position)
					end
					return t < 3.8
				end, 3.9)
				S.fx("uproot", { pos = G0, r = 5 })
				S.anim(0.4, function(a)
					st.y = -11 * (1 - S.ease.out(a))
				end)
				local A = G0 - d * 1
				local Bp = G0 + d * (L + 1)
				local function lane(t)
					local p = S.part({ size = Vector3.new(W, 0.1, L), color = c, neon = true, transp = 0.55, life = t + 0.1,
						cf = S.face(G0 + d * (L / 2 + 1) + UP * 0.08, d), shadow = false })
					S.fade(p, t)
				end
				S.seq({
					{ 0.45, function()
						lane(0.7)
						S.say(G0 + UP * 13, "GIU' IL PONTE!", c, 0.8)
						S.show("label", G0 + UP * 10 + d * 2, { tx = "CLANG! CLANG!", c = iron, size = 0.8 })
					end },
					{ 1.0, function()
						S.anim(0.2, function(a)
							st.ang = math.pi / 2 * (1 - a * a)
						end)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", G0 + d * (L * 0.6) + UP * 5, { tx = "SBAM!", c = wood, size = 1.4 })
						S.shake(G0 + d * (L / 2), 1.2)
						S.fx("thud", { pos = G0 + d * (L / 2), r = 6 })
						S.line(u, A, Bp, W / 2, 10 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 1.7, function()
						lane(0.65)
						S.say(G0 + UP * 13, "SU IL PONTE!", c, 0.7)
						S.anim(0.6, function(a)
							if bridge.Parent then
								bridge.Color = wood:Lerp(c, (0.5 + 0.5 * math.sin(a * 30)) * 0.6)
							end
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						bridge.Color = wood
						S.anim(0.18, function(a)
							st.ang = math.rad(115) * S.ease.out(a)
						end)
						S.show("label", G0 + d * 4 + UP * 8, { tx = "VOLA!", c = c, size = 1.3 })
						S.line(u, A, Bp, W / 2, 6 * k, { knock = 6, up = 45, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.anim(0.3, function(a)
							st.ang = math.rad(115) - math.rad(25) * a
						end)
					end },
					{ 3.2, function()
						S.anim(0.5, function(a)
							st.y = -11 * a * a
						end)
					end },
				})
			end, "ponte levatoio")
		end,
	}
end
