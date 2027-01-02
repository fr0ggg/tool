-- RIAVVOLGERE (stella J, buff): riavvolgi il tempo e le ferite di poco fa spariscono, come sempre. In piu'
-- il nastro va al contrario anche per il nemico: attorno a lui ci sono i cocci di un'esplosione che non
-- e' ancora successa, e in cielo si legge "!MOOB". Sopra la tua testa le lancette girano all'indietro,
-- i cocci volano a ritroso e si ricompongono in una cassa proprio su di lui (il cerchio e' l'avviso)...
-- poi "PLAY!": il film riparte nel verso giusto e la cassa esplode davvero, "BOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local BLUE = Color3.fromRGB(70, 130, 255)
	local WOOD = Color3.fromRGB(165, 115, 60)
	local N = 7

	local function rewind(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or SILVER
		local c2 = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		-- l'orologio sopra di te con la lancetta che gira all'indietro
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = c1, mat = "Metal", life = 2.2 })
		local hand = S.part({ size = Vector3.new(0.2, 1.3, 0.12), color = c2, neon = true, life = 2.2 })
		S.loop(function(dt, t)
			if not (face.Parent and u.alive and u.root) then
				return false
			end
			local look = u.root.CFrame.LookVector
			local base = CFrame.lookAt(u.root.Position + UP * 5, u.root.Position + UP * 5 + look)
			face.CFrame = base * CFrame.Angles(0, math.pi / 2, 0)
			hand.CFrame = base * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, t * 14) * CFrame.new(0, 0.55, 0)
			return true
		end, 2.2)
		S.say(u.model, "RIAVVOLGO!", c, 0.8)
		S.show("label", P + UP * 8, { tx = "!MOOB", c = c, size = 1.2 })
		S.show("tint", P, { c = c2, dur = 1.4 })
		S.show("glyphs", P + UP * 3, { tx = "<<", c = c, n = 6 })
		S.warn(P, 5, 1.4, c)
		-- i cocci dell'esplosione "futura", sparsi in cerchio
		local bits = {}
		for i = 1, N do
			local a = (i - 1) * math.pi * 2 / N + 0.3
			local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (8 + (i % 3)) + UP * 0.4
			local col = (i % 2 == 0) and WOOD or c1
			bits[i] = { S.part({ size = Vector3.new(1.4, 0.6, 1), cf = CFrame.new(at) * CFrame.Angles(0, a, 0.4), color = col, mat = "Wood", life = 3 }), at }
		end
		S.show("smoke", P, { c = Color3.fromRGB(120, 120, 130), n = 6 })
		local box
		S.seq({
			{ 0.3, function()
				for i = 1, N do
					local p = bits[i][1]
					S.fly(p, bits[i][2], P + UP * 2.2, 0.9, 4, nil, -1.5)
				end
			end },
			{ 1.2, function()
				for i = 1, N do
					bits[i][1].Transparency = 1
				end
				box = S.part({ size = Vector3.new(4, 4, 4), cf = CFrame.new(P + UP * 2.2), color = WOOD, mat = "WoodPlanks", transp = 0.15, life = 1 })
				S.show("label", P + UP * 6, { tx = "STOP.", c = c1, size = 0.9 })
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "PLAY!  BOOM!", c = c, size = 1.4 })
				S.remove(box)
				S.boom(u, P, 5, 13 * k, { knock = 38, up = 12, c = c, fx = item.fx, bag = bag })
				S.shake(P, 0.8)
				for i = 1, N do
					local p = bits[i][1]
					p.Transparency = 0
					local a = (i - 1) * math.pi * 2 / N + 0.3
					local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 11
					S.fly(p, P + UP * 2.2, S.ground(to) + UP * 0.4, 0.6, 5, function()
						S.fade(p, 0.4)
					end, 1.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rewind(ps, item)
		end,
	}
end
