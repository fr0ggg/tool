-- TERME (stella J, buff): un bagno caldo e la vita torna su da sola, come sempre. In piu' sopra il nemico
-- compare una grossa TINOZZA di legno capovolta (cerchio a terra) che gli cala addosso: "SAUNA!". Da
-- sotto escono sbuffi di vapore, la tinozza trema e fischia come una pentola, "fiii... FIIII!", e poi
-- salta in cielo come un tappo con una vampata di vapore che lo sbalza via. "CHE RELAX!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 110, 65)
	local IRON = Color3.fromRGB(90, 90, 100)
	local STEAM = Color3.fromRGB(235, 245, 250)

	local function sauna(ps, item)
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
		local cW = item.colors[1] or Color3.fromRGB(80, 200, 210)
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local R = 3.6
		-- la tinozza: corpo di legno, due cerchi di ferro, il fondo in alto
		local tub = {
			{ p = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 6.4, 6.4), color = WOOD, mat = "WoodPlanks", life = 4 }), off = CFrame.Angles(0, 0, math.pi / 2) },
			{ p = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.7, 6.7), color = IRON, mat = "Metal", life = 4 }), off = CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ p = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6.7, 6.7), color = IRON, mat = "Metal", life = 4 }), off = CFrame.new(0, -1.3, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ p = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.9, 5.9), color = Color3.fromRGB(120, 80, 45), mat = "WoodPlanks", life = 4 }), off = CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.pi / 2) },
		}
		local function put(cf)
			for i = 1, #tub do
				if tub[i].p.Parent then
					tub[i].p.CFrame = cf * tub[i].off
				end
			end
		end
		local top = P + UP * 14
		put(CFrame.new(top))
		S.warn(P, R, 0.85, c)
		S.say(u.model, "SAUNA!", c, 0.8)
		S.anim(0.85, function(a)
			put(CFrame.new(top:Lerp(P + UP * 2.2, a * a)) * CFrame.Angles(0, a * 2, 0))
		end)
		S.seq({
			{ 0.85, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 4 })
				S.show("label", P + UP * 6, { tx = "TONK!", c = WOOD, size = 1 })
				S.hit(u, P, R, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				S.warn(P, R + 0.5, 1.75, STEAM)
				S.show("meter", P + UP * 6, { tx = "VAPORE", c = STEAM, dur = 1.5 })
				-- trema e sbuffa
				S.anim(1.7, function(a)
					local j = 0.05 + a * 0.25
					put(CFrame.new(P + UP * (2.2 + math.abs(math.sin(a * 50)) * j)) * CFrame.Angles(math.sin(a * 37) * j * 0.3, 2, math.sin(a * 43) * j * 0.3))
				end)
			end },
			{ 1.4, function()
				S.show("smoke", P + UP * 0.5, { c = STEAM, n = 6 })
				S.say(P + UP * 6, "fiii...", STEAM, 0.5)
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end },
			{ 2.0, function()
				S.show("smoke", P + UP * 0.5, { c = STEAM, n = 10 })
				S.say(P + UP * 7, "FIIIII!", STEAM, 0.5)
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end },
			-- il tappo salta: vampata di vapore
			{ 2.6, function()
				local from = P + UP * 2.2
				local to = P + UP * 22
				S.anim(0.6, function(a)
					put(CFrame.new(from:Lerp(to, S.ease.out(a))) * CFrame.Angles(a * 7, 0, a * 3))
				end, function()
					for i = 1, #tub do
						S.fade(tub[i].p, 0.4)
					end
				end)
				if not u.alive then
					return
				end
				S.fx("geyser", { c = STEAM, pos = P, r = R })
				S.show("label", P + UP * 8, { tx = "CHE RELAX!", c = c, size = 1.3 })
				S.show("ring", P + UP, { c = STEAM, r = R + 2, n = 2 })
				S.hit(u, P, R + 0.5, 8 * k, { knock = 35, up = 14, fx = item.fx, bag = bag })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sauna(ps, item)
		end,
	}
end
