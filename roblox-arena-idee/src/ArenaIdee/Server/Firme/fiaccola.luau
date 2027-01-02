-- FIACCOLA (stella G, arma da mischia): i giri di fuoco normali restano. Al primo colpo e poi ogni 4 lanci
-- la fiaccola come una girandola: vola roteando fino al nemico e gli fa due giri attorno, lasciando a terra
-- un anello di fiammelle (l'avviso). "FRUSSH!": la fiaccola si tuffa al centro, l'anello divampa in una
-- colonna di fuoco e brucia chi e' dentro. Poi la fiaccola torna da sola nella tua mano: "PRESA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local YELLOW = Color3.fromRGB(255, 220, 80)

	local function wheel(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local e = S.enemy(u, 40)
		if not e then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local torch = S.model(item, { height = 2.6 })
		S.remove(torch, 2.6)
		local flames = {}
		S.say(u.model, "GIRANDOLA!", c, 0.6)
		local start = G.pos(u) + UP * 2.5
		local entry = P + Vector3.new(R, 2, 0)
		S.fly(torch, start, entry, 0.3, 2, nil, 3)
		S.warn(P, R, 1.1, c)
		G.after(0.3, function()
			if not (u.alive and torch.Parent) then
				return
			end
			local dropped = 0
			S.anim(0.9, function(a)
				if not torch.Parent then
					return
				end
				local ang = a * math.pi * 4
				local p = P + Vector3.new(math.cos(ang) * R, 2, math.sin(ang) * R)
				S.place(torch, CFrame.new(p) * CFrame.Angles(0, -ang, a * 30))
				if a * 8 >= dropped + 1 and dropped < 8 then
					dropped = dropped + 1
					local fa = dropped / 8 * math.pi * 2
					flames[dropped] = S.part({ shape = "Ball", size = Vector3.new(1, 1.6, 1), pos = P + Vector3.new(math.cos(fa) * R, 0.8, math.sin(fa) * R), color = (dropped % 2 == 0) and YELLOW or c, neon = true, life = 2.2 })
				end
			end, function()
				if not (u.alive and torch.Parent) then
					return
				end
				S.fly(torch, S.cf(torch).Position, P + UP * 1.5, 0.15, 0, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "FRUSSH!", c = YELLOW, size = 1.3 })
					S.fx("geyser", { c = c, pos = P, r = R * 0.8 })
					S.fx("nova", { c = c, pos = P, r = R })
					S.hit(u, P, R, 9 * k, { knock = 25, up = 14, burn = 2, fx = item.fx, bag = w })
					for i = 1, #flames do
						local f = flames[i]
						if f.Parent then
							S.anim(0.3, function(a)
								if f.Parent then
									f.Size = Vector3.new(1, 1.6 + a * 5, 1)
								end
							end, function()
								S.fade(f, 0.4)
							end)
						end
					end
					G.after(0.35, function()
						if not (u.alive and torch.Parent) then
							S.remove(torch)
							return
						end
						S.fly(torch, P + UP * 1.5, G.pos(u) + UP * 2.5, 0.35, 3, function()
							S.remove(torch)
							if u.alive then
								S.say(u.model, "PRESA!", YELLOW, 0.5)
							end
						end, 2)
					end, "fiaccola ritorno")
				end)
			end)
		end, "fiaccola giri")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return wheel(ps, item, w)
		end,
	}
end
