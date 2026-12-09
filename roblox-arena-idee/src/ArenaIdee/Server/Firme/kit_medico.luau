-- KIT MEDICO (stella G, potere): la cura normale resta. In piu' la cassetta si apre accanto a te e ne
-- esce un termometro gigante che vola sopra il nemico: la colonnina rossa sale "38... 39... 40!" e sotto
-- di lui si accende il cerchio. "FEBBRE ALTA!": il termometro scoppia in schizzi bollenti, poi dal cielo
-- gli cade in testa una borsa del ghiaccio, "IMPACCO!", che lo lascia congelato per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local RED = Color3.fromRGB(230, 40, 40)
	local ICE = Color3.fromRGB(150, 210, 255)

	local function visit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cw = item.colors[1] or WHITE
		local cr = G.fxColor(item.fx, item.colors[2] or RED)
		-- la cassetta con la croce, il coperchio si apre
		local bpos = (u.root.CFrame * CFrame.new(3, -1.5, 0)).Position
		local box = S.part({ size = Vector3.new(2.4, 1.4, 1.6), cf = CFrame.new(bpos), color = cw, life = 3 })
		S.part({ size = Vector3.new(1.0, 0.3, 0.05), cf = CFrame.new(bpos + Vector3.new(0, 0, -0.82)), color = cr, neon = true, life = 3 })
		S.part({ size = Vector3.new(0.3, 1.0, 0.05), cf = CFrame.new(bpos + Vector3.new(0, 0, -0.82)), color = cr, neon = true, life = 3 })
		local lid = S.lid(box, { size = Vector3.new(2.4, 0.25, 1.6), pos = Vector3.new(0, 0.82, 0), hinge = Vector3.new(0, 0, 0.8), color = cw })
		lid:open(0.3, 110)
		S.say(box, "VEDIAMO...", cr, 0.8)
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		-- il termometro: tubo di vetro, bulbo e colonnina
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.7, 0.7), color = WHITE, mat = "Glass", transp = 0.4, life = 2.4 })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cr, neon = true, life = 2.4 })
		local merc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.35, 0.35), color = cr, neon = true, life = 2.4 })
		local at, fill = bpos + UP, 0
		S.loop(function()
			if not tube.Parent then
				return false
			end
			local rot = CFrame.Angles(0, 0, math.pi / 2)
			tube.CFrame = CFrame.new(at + UP * 2) * rot
			bulb.CFrame = CFrame.new(at)
			local len = 0.3 + 3.4 * fill
			merc.Size = Vector3.new(len, 0.35, 0.35)
			merc.CFrame = CFrame.new(at + UP * (len / 2)) * rot
			return true
		end, 2.5)
		local spot = S.ground(G.pos(e))
		S.anim(0.5, function(a)
			at = (bpos + UP):Lerp(spot + UP * 8, S.ease.out(a)) + UP * (4 * a * (1 - a))
		end)
		S.seq({
			{ 0.6, function()
				if e.alive then
					spot = S.ground(G.pos(e))
				end
				at = spot + UP * 8
				S.warn(spot, 4.5, 1.0, cr)
				S.anim(1.0, function(a)
					fill = a
				end)
			end },
			{ 0.8, function() S.show("label", spot + UP * 13, { tx = "38", c = cr, size = 0.7 }) end },
			{ 1.1, function() S.show("label", spot + UP * 13, { tx = "39", c = cr, size = 0.8 }) end },
			{ 1.4, function() S.show("label", spot + UP * 13, { tx = "40!", c = cr, size = 1 }) end },
			{ 1.6, function()
				S.remove(tube)
				S.remove(bulb)
				S.remove(merc)
				if not u.alive then
					return
				end
				S.show("label", spot + UP * 6, { tx = "FEBBRE ALTA!", c = cr, size = 1.2 })
				S.fx("pop", { c = cr, pos = spot + UP * 8, r = 3 })
				S.show("props", spot + UP * 7, { c = cr, mode = "ball", n = 8 })
				S.hit(u, spot, 4.5, 6 * k, { knock = 12, fx = item.fx, bag = bag })
				-- la borsa del ghiaccio cade dal cielo
				S.warn(spot, 4, 0.65, ICE)
				local ice = S.part({ shape = "Ball", size = Vector3.new(3.2, 1.5, 3.2), color = ICE, mat = "Fabric", life = 3 })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.2, 1.2), color = WHITE, life = 3 })
				S.anim(0.6, function(a)
					local p = spot + UP * (16 - 14 * a * a)
					if ice.Parent then
						ice.CFrame = CFrame.new(p)
						cap.CFrame = CFrame.new(p + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", spot + UP * 5, { tx = "IMPACCO!", c = ICE, size = 1.2 })
					S.fx("poof", { c = ICE, pos = spot + UP, r = 3 })
					S.hit(u, spot, 4, 5 * k, { knock = 5, freeze = 1, fx = item.fx, bag = bag })
					S.fade(ice, 0.8)
					S.fade(cap, 0.8)
				end)
			end },
			{ 2.4, function()
				lid:close(0.2)
				S.fade(box, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			visit(ps, item)
		end,
	}
end
