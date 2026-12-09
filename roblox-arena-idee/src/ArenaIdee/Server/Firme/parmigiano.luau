-- PARMIGIANO (stella H, sradica): sollevi da terra una forma intera ("QUARANTA CHILI!") e la scagli ad
-- arco sul nemico (cerchio d'avviso): "SBAM!". Poi arriva il martelletto del battitore che controlla se
-- la forma e' buona: "TOC!" e "TOC!", ogni colpo manda un'onda di scaglie (anello d'avviso prima).
-- Finale: "STAGIONATO A PUNTINO!", la forma si apre in quattro spicchi che schizzano via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(240, 205, 110)
	local RIND = Color3.fromRGB(200, 150, 60)
	local STEEL = Color3.fromRGB(190, 195, 205)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local cc = item.colors[1] or CHEESE
			local c = G.fxColor(item.fx, item.colors[2] or RIND)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local R, H = 2.8 * s, 2 * s
			local flat = CFrame.Angles(0, 0, math.rad(90))
			local body = S.part({ shape = "Cylinder", size = Vector3.new(H, R * 2, R * 2), color = cc, life = 4.6 })
			local band = S.part({ shape = "Cylinder", size = Vector3.new(H * 0.45, R * 2.06, R * 2.06), color = c, life = 4.6 })
			local function put(p, ang)
				if body.Parent then
					local cf = CFrame.new(p) * CFrame.Angles(ang or 0, 0, 0) * flat
					body.CFrame = cf
					band.CFrame = cf
				end
			end
			local A = S.ground(G.pos(u) + fwd * 4)
			S.fx("uproot", { pos = A, r = 4 })
			S.say(u.model, "QUARANTA CHILI!", cc, 0.8)
			S.anim(0.25, function(a)
				put(A + UP * (H / 2 + 3 * S.ease.out(a) - 2))
			end)
			local T
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					S.warn(T, 6, 0.8, c)
					local from = A + UP * (H / 2 + 1)
					S.anim(0.8, function(a)
						put(from:Lerp(T + UP * H / 2, a) + UP * (12 * 4 * a * (1 - a)), a * 9)
					end)
				end },
				{ 1.05, function()
					if not (T and S.alive(rec)) then
						return
					end
					put(T + UP * H / 2)
					S.fx("quake", { pos = T, r = 7 })
					S.show("label", T + UP * 6, { tx = "SBAM!", c = cc, size = 1.2 })
					S.hit(u, T, 6, 8 * k, { knock = 25, fx = item.fx, bag = rec })
				end },
			})
			-- il martelletto del battitore: due colpi, ognuno con l'anello d'avviso
			local head, stick
			local function hammer(y)
				if head and head.Parent and T then
					local p = T + UP * (H + 0.8 + y) + Vector3.new(-fwd.Z, 0, fwd.X) * 1.2
					head.CFrame = S.face(p, fwd) * CFrame.Angles(0, math.rad(90), 0)
					stick.CFrame = S.face(p + UP * 2.2, fwd)
				end
			end
			for n = 1, 2 do
				local t0 = 1.15 + (n - 1) * 0.6
				S.seq({
					{ t0, function()
						if not (T and S.alive(rec)) then
							return
						end
						if n == 1 then
							head = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.1, 1.1), color = STEEL, mat = "Metal", life = 2.4 })
							stick = S.part({ size = Vector3.new(0.3, 4, 0.3), color = Color3.fromRGB(130, 85, 45), mat = "Wood", life = 2.4 })
							S.say(head, "VEDIAMO SE E' BUONO...", Color3.new(1, 1, 1), 1)
						end
						S.warn(T, 9, 0.55, c)
						S.anim(0.5, function(a)
							hammer(4 * S.ease.out(a))
						end)
					end },
					{ t0 + 0.55, function()
						if not (T and S.alive(rec)) then
							return
						end
						S.anim(0.06, function(a)
							hammer(4 * (1 - a))
						end)
						S.show("label", T + UP * 7, { tx = "TOC!", c = Color3.new(1, 1, 1), size = 1 })
						S.show("ring", T, { c = cc, r = 9 })
						S.hit(u, T, 9, 4 * k, { knock = 20, fx = item.fx, bag = rec })
					end },
				})
			end
			-- finale: quattro spicchi che schizzano via
			S.seq({
				{ 2.35, function()
					if T and S.alive(rec) then
						S.warn(T, 7, 0.6, cc)
						S.say(T + UP * 5, "STAGIONATO A PUNTINO!", cc, 1)
					end
				end },
				{ 2.95, function()
					if not (T and S.alive(rec)) then
						return
					end
					S.remove(body)
					S.remove(band)
					if head then
						S.fade(head, 0.3)
						S.fade(stick, 0.3)
					end
					S.show("confetti", T + UP * 2, { c = cc, c2 = Color3.new(1, 1, 1), n = 14 })
					S.hit(u, T, 7, 6 * k, { knock = 40, up = 20, fx = item.fx, bag = rec })
					for i = 1, 4 do
						local ang = (i - 0.5) * math.pi / 2
						local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local w = S.part({ shape = "Wedge", size = Vector3.new(H, R, R), color = cc, life = 1.4 })
						S.fly(w, T + UP * H / 2 + d, S.ground(T + d * 8) + UP * 0.6, 0.6, 4, function()
							S.fade(w, 0.5)
						end, 1)
					end
				end },
			})
		end,
	}
end
