-- TIRAMISU' (stella E, potere): salti il doppio come sempre, ma il dolce fa onore al nome. Ti appare
-- un cucchiaino che pesca una cucchiaiata ("GNAM!"), poi da terra spunta una grossa mano di crema che si
-- chiude sotto i tuoi piedi e ti TIRA SU, lanciandoti ad arco verso il nemico ("TIRA-MI-SU'!").
-- Sotto di lui si allarga il cerchio color cacao: atterri e dalla tua scia piove una nuvola di cacao
-- amaro che acceca per un attimo chi c'e' sotto ("ETCIU'!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(250, 240, 215)
	local COCOA = Color3.fromRGB(105, 65, 40)
	local SPOON = Color3.fromRGB(200, 200, 210)

	local function pickMeUp(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cream = item.colors[2] or CREAM
		local cocoa = G.fxColor(item.fx, item.colors[1] or COCOA)
		-- il cucchiaino che va alla bocca
		local spoon = S.part({ size = Vector3.new(0.25, 0.15, 1.8), color = SPOON, mat = "Metal", life = 1 })
		local bite = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.4, 0.6), color = cocoa, life = 1 })
		S.anim(0.5, function(a)
			if not (u.alive and u.root) then
				return
			end
			local cf = u.root.CFrame * CFrame.new(0.6, 1.2 + a * 0.6, -1.8 + a * 1.2) * CFrame.Angles(-a * 1.2, 0, 0)
			if spoon.Parent then
				spoon.CFrame = cf
			end
			if bite.Parent then
				bite.CFrame = cf * CFrame.new(0, 0.2, -0.8)
			end
		end, function()
			S.remove(spoon)
			S.remove(bite)
			if u.alive then
				S.say(u.model, "GNAM!", cream, 0.6)
			end
		end)
		local e = S.enemy(u, 40)
		local base = S.ground(G.pos(u))
		local land = S.ground(e and G.pos(e) or S.front(u, 14))
		local R = 6
		-- la mano di crema: palmo + quattro dita che si chiudono
		local palm = S.part({ shape = "Ball", size = Vector3.new(3.4, 1.2, 3.4), color = cream, mat = "SmoothPlastic", life = 2 })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.7, 2.2, 0.7), color = cream, mat = "SmoothPlastic", life = 2 })
		end
		S.anim(1.0, function(a)
			local rise = S.ease.out(math.min(1, a * 1.6))
			local p = base + UP * (-1 + rise * 1.4)
			local curl = math.max(0, a - 0.55) * 2.2
			if palm.Parent then
				palm.CFrame = CFrame.new(p)
			end
			for i = 1, 4 do
				local ang = i * math.pi / 2
				local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
				if fingers[i].Parent then
					fingers[i].CFrame = CFrame.lookAt(p + out * 1.5 + UP * 0.9, p + out * 3 + UP * 0.9) * CFrame.Angles(-curl, 0, 0)
				end
			end
		end, function()
			for i = 1, 4 do
				S.fade(fingers[i], 0.4)
			end
			S.fade(palm, 0.5)
		end)
		S.warn(land, R, 1.3, cocoa)
		S.seq({
			-- TIRA SU: il lancio ad arco verso il cerchio
			{ 0.8, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "TIRA-MI-SU'!", cream, 1)
				S.fx("jump", { pos = base, c = cream })
				local flat = land - base
				G.motion(u, "impulse", Vector3.new(flat.X, 0, flat.Z) / 1.1 + UP * 60)
				S.show("glyphs", base + UP * 2, { tx = "^", c = cream, n = 5, mode = "rise", dur = 0.8 })
			end },
			-- il cacao che piove dove atterri
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("glyphs", land + UP * 6, { tx = ".", c = cocoa, n = 14, mode = "rain", dur = 0.6 })
				S.fx("cloud", { pos = land, r = R, c = cocoa, time = 1.4 })
				S.fx("thud", { pos = land, r = R })
				local _, list = S.hit(u, land, R, 9 * k, { knock = 30, up = 15, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "blind", 1.2, 1, u)
					S.say(G.pos(list[i].u) + UP * 2, "ETCIU'!", cocoa, 0.8)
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
			pickMeUp(ps, item)
		end,
	}
end
