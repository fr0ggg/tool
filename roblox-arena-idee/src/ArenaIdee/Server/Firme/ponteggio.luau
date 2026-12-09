-- PONTEGGIO (stella I, costruzione): accanto al nemico si monta da solo un ponteggio a tre piani, "TUM!
-- TUM! TUM!". In cima ci sono tre secchi di vernice: "OPS... OPS... OPS!", uno alla volta si rovesciano e
-- volano giu' sul nemico (ogni secchio ha il suo cerchio colorato): "SPLAT!" e chi e' sotto resta
-- appiccicoso e lento. Per finire l'impalcatura traballa e crolla tutta in avanti: "CROLLA TUTTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLANK = Color3.fromRGB(170, 125, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local steel = item.colors[1] or Color3.fromRGB(190, 195, 200)
			local orange = item.colors[2] or Color3.fromRGB(240, 130, 30)
			local c = G.fxColor(item.fx, orange)
			local PAINT = { orange, Color3.fromRGB(60, 140, 230), Color3.fromRGB(120, 200, 70) }
			local H = 12
			local P, d, side, B
			local parts = {}
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					B = P + d * 6
					-- quattro pali che crescono da terra
					local poles = {}
					for i = 1, 4 do
						local off = side * ((i <= 2) and -2.2 or 2.2) + d * ((i % 2 == 0) and -2 or 2)
						poles[i] = S.part({ size = Vector3.new(0.4, 0.1, 0.4), color = steel, mat = "Metal", life = 4.2, cf = CFrame.new(B + off) })
						parts[#parts + 1] = poles[i]
					end
					S.anim(0.6, function(a)
						for i = 1, 4 do
							local p = poles[i]
							if p.Parent then
								local off = side * ((i <= 2) and -2.2 or 2.2) + d * ((i % 2 == 0) and -2 or 2)
								p.Size = Vector3.new(0.4, H * a + 0.1, 0.4)
								p.CFrame = CFrame.new(B + off + UP * (H * a / 2))
							end
						end
					end)
					for lv = 1, 3 do
						G.after(lv * 0.2, function()
							if not ok() then
								return
							end
							local pl = S.part({ size = Vector3.new(5, 0.4, 4.6), color = PLANK, mat = "Wood", life = 4 - lv * 0.2,
								cf = S.face(B + UP * (lv * 4), d) })
							parts[#parts + 1] = pl
							S.show("label", B + UP * (lv * 4 + 1.5), { tx = "TUM!", c = steel, size = 0.7 })
						end, "ponteggio")
					end
				end },
			})
			-- i tre secchi in cima, poi giu' uno alla volta
			for i = 1, 3 do
				local t0 = 0.85 + (i - 1) * 0.4
				G.after(t0, function()
					if not ok() then
						return
					end
					local e = S.enemy(u, 50)
					local T = S.ground(e and G.pos(e) or P) + side * ((i - 2) * 2.5)
					local col = PAINT[i]
					local top = B + UP * (H + 1) + side * ((i - 2) * 1.5)
					local pail = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.3, 1.3), color = col, mat = "Metal", life = 1.4,
						cf = CFrame.new(top) * CFrame.Angles(0, 0, math.rad(90)) })
					S.say(pail, "OPS!", col, 0.5)
					S.warn(T, 3, 0.6, col)
					S.fly(pail, top, T + UP * 0.7, 0.6, 3, function()
						S.remove(pail)
						if not ok() then
							return
						end
						S.show("label", T + UP * 4, { tx = "SPLAT!", c = col, size = 0.9 })
						S.fx("pop", { c = col, pos = T, r = 3 })
						S.part({ shape = "Cylinder", size = Vector3.new(0.15, 5, 5), color = col, life = 1.6,
							cf = CFrame.new(T + UP * 0.08) * CFrame.Angles(0, 0, math.rad(90)) })
						local _, list = S.hit(u, T, 3, 4 * k, { knock = 8, slow = 1.2, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "sticky", 1, 1, u)
						end
					end, 1.5)
				end, "ponteggio secchio")
			end
			-- finale: l'impalcatura crolla in avanti sul nemico
			S.seq({
				{ 2.2, function()
					if not ok() then
						return
					end
					S.say(B + UP * (H + 2), "TRABALLA...", c, 0.6)
					S.show("shake", B + UP * 6, { n = 3 })
					S.warn(P, 5, 1, c)
				end },
				{ 2.85, function()
					if not ok() then
						return
					end
					for i = 1, #parts do
						local p = parts[i]
						if p.Parent then
							local land = S.ground(P + side * ((i % 3) - 1) * 2 + d * ((i % 2) * 2 - 1)) + UP * 0.3
							S.fly(p, p.Position, land, 0.35, 2, nil, (i % 2 == 0) and 0.5 or -0.5)
							S.remove(p, 1)
						end
					end
				end },
				{ 3.2, function()
					if not ok() then
						return
					end
					S.show("label", P + UP * 6, { tx = "CROLLA TUTTO!", c = c, size = 1.2 })
					S.fx("quake", { pos = P, r = 6 })
					S.hit(u, P, 5, 7 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
