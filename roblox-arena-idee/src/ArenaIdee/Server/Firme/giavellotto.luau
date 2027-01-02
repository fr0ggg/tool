-- GIAVELLOTTO (stella F, lancio): per terra si disegna la pedana con le linee bianche delle misure fino
-- al nemico e un cerchio dove cadra'. Il giavellotto parte altissimo, ricade di punta e lo pianta a
-- terra ("PICCHETTATO!", resta bloccato). Ma e' di legno vero: l'asta piantata mette le foglie e un ramo
-- che gli molla due sventole, "CIAF!" e "CIAF!" (il cerchio avvisa). Il pubblico chiede "BIS! BIS!": l'asta
-- si sfila da sola perdendo le foglie, sale dritta in cielo e ricade sul nemico: "SECONDO LANCIO, CENTRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local LEAF = Color3.fromRGB(90, 190, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or Color3.fromRGB(220, 190, 130)
			local cHit = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
			local L = 4.5 * math.clamp(item.size or 1, 0.7, 1.8)
			dir = dir or S.dir(u)
			local spear = S.model(item, { height = L })
			S.remove(spear, 4.8)
			local from = G.pos(u) + UP * 3 + dir
			S.place(spear, CFrame.lookAt(from, from + dir) * CFrame.Angles(-math.pi / 2, 0, 0))
			local land, target, dirB, branch, br
			local leaves = {}
			-- una sventola del ramo: gira attorno all'asta e passa sul nemico
			local function swat(turn, dmg, kb)
				if not (land and br and branch and branch.Parent and S.alive(rec) and u.alive) then
					return
				end
				local t0 = br.th
				S.anim(0.25, function(a)
					br.th = t0 + turn * S.ease.inOut(a)
				end)
				G.after(0.12, function()
					if S.alive(rec) and u.alive then
						S.show("label", land + UP * 5, { tx = "CIAF!", c = LEAF, size = 1 })
						S.show("props", land + UP * 2.5, { mode = "wedge", c = LEAF, n = 5, size = 0.4 })
						S.hit(u, land, 4, dmg, { knock = kb, fx = item.fx, bag = rec })
					end
				end, "giavellotto ramo")
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and spear.Parent) then
						return
					end
					local e = S.enemy(u, 55)
					target = e
					land = S.ground(e and G.pos(e) or (from + dir * 18))
					local d = G.flatDir(G.pos(u), land)
					local side = Vector3.new(-d.Z, 0, d.X)
					dirB = side
					local dist = (land - S.ground(G.pos(u))).Magnitude
					-- le linee delle misure sulla pedana
					for i = 1, 4 do
						local p = S.ground(G.pos(u)) + d * (dist * i / 5) + UP * 0.08
						S.part({ size = Vector3.new(0.3, 0.1, 5), cf = CFrame.lookAt(p, p + side), color = WHITE, neon = true, life = 2.4 })
					end
					S.warn(land, 3.2, 0.9, cHit)
					S.say(u.model, "HOP... HOP... VAI!", c, 0.9)
					local top = from:Lerp(land, 0.5) + UP * 16
					S.anim(0.9, function(a)
						if not spear.Parent then
							return
						end
						local p = (from:Lerp(top, a)):Lerp(top:Lerp(land + UP * 1.2, a), a)
						local tan = (top - from):Lerp(land - top, a)
						S.place(spear, CFrame.lookAt(p, p + tan) * CFrame.Angles(-math.pi / 2, 0, 0))
					end)
				end },
				{ 1.1, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.fx("crater", { pos = land, r = 2 })
					S.show("label", land + UP * 4, { tx = "PICCHETTATO!", c = c })
					local _, list = S.hit(u, land, 3.2, 8 * k, { knock = 4, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
					end
				end },
				{ 1.35, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					-- l'asta mette radici: foglioline sul fusto e un ramo che spunta di lato
					local S0 = land + UP * 2.6
					for i = 1, 4 do
						local at = land + UP * (1.4 + i * 0.6) + Vector3.new(math.cos(i * 2.2), 0, math.sin(i * 2.2)) * 0.35
						local lf = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = LEAF, life = 1.9, cf = CFrame.new(at) })
						leaves[#leaves + 1] = lf
						S.anim(0.25, function(a)
							local r = 0.1 + 0.6 * S.ease.back(a)
							lf.Size = Vector3.new(r, r * 0.5, r)
						end)
					end
					branch = S.part({ size = Vector3.new(0.3, 0.3, 0.1), color = Color3.fromRGB(140, 100, 60), mat = "Wood", life = 1.9 })
					for i = 1, 3 do
						leaves[#leaves + 1] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.45, 0.9), color = LEAF, life = 1.9, transp = 1 })
					end
					local th0 = math.atan2(dirB.Z, dirB.X)
					br = { th = th0, len = 0, S0 = S0 }
					S.loop(function()
						if not branch.Parent then
							return false
						end
						local w = Vector3.new(math.cos(br.th), 0, math.sin(br.th))
						branch.Size = Vector3.new(0.3, 0.3, math.max(0.1, br.len))
						branch.CFrame = CFrame.lookAt(br.S0 + w * (br.len / 2), br.S0 + w * br.len)
						for i = 1, 3 do
							local lf = leaves[4 + i]
							if lf and lf.Parent then
								lf.CFrame = CFrame.new(br.S0 + w * (br.len * (0.4 + i * 0.2)) + UP * 0.3)
								if br.len > 1 then
									lf.Transparency = 0
								end
							end
						end
						return S.alive(rec)
					end, 1.9)
					S.anim(0.3, function(a)
						br.len = 3.6 * S.ease.back(a)
					end)
					S.show("label", land + UP * 6, { tx = "MA E' LEGNO VERO!", c = LEAF, size = 1 })
					S.warn(land, 4, 0.9, cHit)
				end },
				{ 2.1, function()
					swat(math.pi, 3 * k, 8)
				end },
				{ 2.15, function()
					if land then
						S.warn(land, 4, 0.75, cHit)
					end
				end },
				{ 2.75, function()
					swat(-math.pi, 3 * k, 12)
				end },
				{ 3.0, function()
					if not (land and S.alive(rec) and u.alive and spear.Parent) then
						return
					end
					-- si sfila da terra e sale dritto per il bis
					S.say(u.model, "BIS! BIS!", GOLD, 0.7)
					for i = 1, #leaves do
						if leaves[i].Parent then
							local p0 = leaves[i].Position
							S.fly(leaves[i], p0, p0 + Vector3.new(math.random() * 4 - 2, -p0.Y + land.Y + 0.2, math.random() * 4 - 2), 0.5, 1)
							S.fade(leaves[i], 0.6)
						end
					end
					if branch and branch.Parent then
						S.fade(branch, 0.2)
					end
					if target and target.alive then
						land = S.ground(G.pos(target))
					end
					S.warn(land, 3.5, 0.85, GOLD)
					local p0 = S.cf(spear).Position
					local top = land + UP * 16
					S.anim(0.4, function(a)
						if spear.Parent then
							local p = p0:Lerp(top, S.ease.out(a))
							S.place(spear, CFrame.new(p) * CFrame.Angles(0, a * 8, 0))
						end
					end, function()
						S.anim(0.4, function(a)
							if spear.Parent then
								local p = top:Lerp(land + UP * 1.2, a * a)
								S.place(spear, CFrame.new(p) * CFrame.Angles(math.pi, 0, 0))
							end
						end)
					end)
				end },
				{ 3.85, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", land + UP * 5, { tx = "SECONDO LANCIO, CENTRO!", c = GOLD, size = 1.2 })
					S.show("confetti", land + UP * 3, { c = GOLD, c2 = c, n = 20 })
					S.fx("crater", { pos = land, r = 2.5 })
					S.hit(u, land, 3.5, 7 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
				end },
				{ 4.35, function()
					if spear.Parent then
						S.fade(spear, 0.4)
					end
				end },
			})
		end,
	}
end
