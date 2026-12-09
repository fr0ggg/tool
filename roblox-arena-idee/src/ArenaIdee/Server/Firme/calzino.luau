-- CALZINO (stella D, potere): la puzza normale resta. In piu' un calzino sporco si sfila da solo, punta
-- il nemico piu' vicino (cerchio verdognolo sotto di lui) e gli si infila sulla mano come un burattino
-- con due occhi a bottone. La mano parla da sola con una vocina "CIAO!" e poi lo prende a schiaffi:
-- ogni schiaffo si vede caricare (il calzino si tira indietro). Alla fine "TI LASCIO IL PROFUMINO!" e cade puzzando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local OLIVE = Color3.fromRGB(150, 160, 80)
	local LINES = { "CIAO!", "CHE MANINA!", "ANCORA?" }

	local function puppet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local t = S.enemy(u, 30)
		if not t then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cs = item.colors[1] or Color3.fromRGB(240, 240, 230)
		local cg = G.fxColor(item.fx, item.colors[2] or OLIVE)
		local sock = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.2, 1.2), color = cs, mat = "Fabric", life = 5 })
		local toe = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cg, mat = "Fabric", life = 5 })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.new(0, 0, 0), life = 5 })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.new(0, 0, 0), life = 5 })
		local parts = { sock, toe, eyeL, eyeR }
		local swing = 0 -- 0 = fermo, >0 = tirato indietro, <0 = schiaffo
		local start = G.pos(u) + UP * 1
		local tp0 = G.pos(t)
		S.warn(S.ground(tp0), 3, 0.7, cg)
		S.say(u.model, "VAI, CALZINO!", cg, 0.8)
		local flying = true
		local function place(pos, look)
			local cf = CFrame.lookAt(pos, pos + look) * CFrame.Angles(0, swing, 0)
			sock.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			toe.CFrame = cf * CFrame.new(0, 0, -1.3)
			eyeL.CFrame = cf * CFrame.new(-0.3, 0.55, -1.5)
			eyeR.CFrame = cf * CFrame.new(0.3, 0.55, -1.5)
		end
		-- vola fino alla mano del nemico
		S.anim(0.7, function(a)
			if not t.alive then
				return
			end
			local p = start:Lerp(G.pos(t) + UP * 0.5, a) + UP * math.sin(a * math.pi) * 4
			place(p, G.flatDir(start, G.pos(t)))
		end, function()
			flying = false
		end)
		-- poi gli sta sulla mano e lo segue
		S.loop(function()
			if not (sock.Parent and t.alive and u.alive) then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return false
			end
			if not flying then
				local tp = G.pos(t)
				local face = G.flatDir(G.pos(u), tp)
				local right = Vector3.new(-face.Z, 0, face.X)
				place(tp + right * 1.6 + UP * 0.6, -right)
			end
			return true
		end, 4.4)
		local steps = {}
		for i = 1, 3 do
			local at = 0.9 + (i - 1) * 0.9
			steps[#steps + 1] = { at, function()
				if sock.Parent then
					S.say(sock, LINES[i], cs, 0.7)
					S.anim(0.5, function(a)
						swing = -0.9 * S.ease.out(a) -- si tira indietro (avviso)
					end)
				end
			end }
			steps[#steps + 1] = { at + 0.55, function()
				if not (sock.Parent and t.alive and u.alive) then
					return
				end
				swing = 1
				S.hitOne(u, t, 4 * k, { knock = 12, fx = item.fx, bag = bag })
				S.show("label", G.pos(t) + UP * 3.5, { tx = "SCIAF!", c = cg, size = 0.6 })
				S.anim(0.2, function(a)
					swing = 1 - a
				end)
			end }
		end
		steps[#steps + 1] = { 3.8, function()
			if sock.Parent then
				S.say(sock, "TI LASCIO IL PROFUMINO!", cs, 0.8)
				S.show("smoke", sock.Position, { c = cg, n = 5 })
			end
		end }
		steps[#steps + 1] = { 4.3, function()
			for i = 1, #parts do
				if parts[i].Parent then
					S.fade(parts[i], 0.3)
				end
			end
		end }
		S.seq(steps)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			puppet(ps, item)
		end,
	}
end
