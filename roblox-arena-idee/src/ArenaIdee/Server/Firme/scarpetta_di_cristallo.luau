-- SCARPETTA DI CRISTALLO (stella G, throw): la scarpetta vola girando sul nemico ("TIN!") e resta li' in
-- piedi a brillare. Attorno a lei si disegna per terra il quadrante di un orologio con dodici tacche e una
-- lancetta che corre ("TIC TAC..."). A MEZZANOTTE: "DONG!", da ogni tacca spunta una scheggia di cristallo
-- e chi e' sul quadrante resta stordito. Poi la scarpetta torna da te: "SOLO IL MIO PIEDE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 230, 255)
	local NIGHT = Color3.fromRGB(70, 60, 160)
	local GOLD = Color3.fromRGB(255, 215, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local gc = item.colors[1] or GLASS
			local c = G.fxColor(item.fx, item.colors[2] or GLASS)
			local R = 6.5
			local shoe = S.prop("shoe", "heel", { gc, item.colors[2] or GLASS }, 1.4 * math.clamp(item.size or 1, 0.8, 1.6))
			S.remove(shoe, 4.6)
			for _, d in ipairs(shoe:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Transparency = math.max(d.Transparency, 0.35)
					d.Material = Enum.Material.Glass
				end
			end
			local P
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					S.warn(P, 3, 0.7, c)
					S.fly(shoe, G.pos(u) + UP * 2, P + UP * 0.7, 0.7, 6, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 4, { tx = "TIN!", c = gc, size = 0.9 })
						S.show("sparkle", P + UP, { c = gc, n = 10, r = 2 })
						S.hit(u, P, 3, 6 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
					end, 2)
				end },
				-- il quadrante con le tacche e la lancetta
				{ 0.95, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.place(shoe, CFrame.new(P + UP * 0.7))
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), color = NIGHT, neon = true, transp = 0.6, life = 1.4,
						cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.rad(90)) })
					S.warn(P, R, 1.25, GOLD)
					local marks = {}
					for i = 1, 12 do
						local a = i / 12 * math.pi * 2
						local m = S.part({ size = Vector3.new(0.4, 0.5, 1.1), color = GOLD, neon = true, life = 2.4,
							cf = CFrame.new(P + Vector3.new(math.sin(a), 0, -math.cos(a)) * (R - 0.8) + UP * 0.25) * CFrame.Angles(0, -a, 0) })
						marks[i] = m
					end
					local hand = S.part({ size = Vector3.new(0.3, 0.2, R - 1.2), color = GOLD, neon = true, life = 1.3 })
					S.anim(1.2, function(a)
						if hand.Parent then
							local ang = a * math.pi * 2
							local tip = Vector3.new(math.sin(ang), 0, -math.cos(ang))
							hand.CFrame = CFrame.lookAt(P + tip * ((R - 1.2) / 2) + UP * 0.3, P + tip * R + UP * 0.3)
						end
					end)
					S.say(P + UP * 4, "TIC TAC...", gc, 1)
					-- mezzanotte: le tacche diventano schegge di cristallo
					G.after(1.25, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", P + UP * 7, { tx = "DONG!", c = GOLD, size = 1.4 })
						S.flash(P, gc, R)
						for i = 1, 12 do
							local m = marks[i]
							if m.Parent then
								local base = m.CFrame
								m.Color = gc
								m.Material = Enum.Material.Glass
								m.Transparency = 0.25
								S.anim(0.15, function(a)
									if m.Parent then
										m.Size = Vector3.new(0.7, 0.5 + 4 * a, 0.7)
										m.CFrame = base * CFrame.new(0, 2 * a, 0)
									end
								end, function()
									G.after(0.5, function()
										if m.Parent then
											S.fade(m, 0.4)
										end
									end, "scheggia")
								end)
							end
						end
						S.hit(u, P, R, 8 * k, { knock = 20, up = 14, stun = 0.8, fx = item.fx, bag = rec })
					end, "mezzanotte")
				end },
				-- la scarpetta torna da te
				{ 3.0, function()
					if not (S.alive(rec) and P and u.alive) then
						return
					end
					S.say(u.model, "SOLO IL MIO PIEDE!", gc, 0.9)
					local from = P + UP * 0.7
					S.anim(0.6, function(a)
						if shoe.Parent and u.alive then
							local to = G.pos(u) + UP * 1.5
							local p = from:Lerp(to, a) + UP * (4 * 4 * a * (1 - a))
							S.place(shoe, CFrame.new(p) * CFrame.Angles(0, a * 12, 0))
						end
					end, function()
						if shoe.Parent then
							S.show("sparkle", G.pos(u), { c = gc, n = 8, r = 2 })
							S.fade(shoe, 0.3)
						end
					end)
				end },
			})
		end,
	}
end
