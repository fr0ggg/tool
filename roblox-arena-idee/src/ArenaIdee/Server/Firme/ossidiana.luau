-- OSSIDIANA (stella H, melee): le coltellate di vetro nero restano. Al primo colpo e poi ogni quattro,
-- alle spalle del nemico sale da terra una lastra di ossidiana lucida, nera come uno specchio di notte:
-- "SPECCHIO NERO". Una striscia viola corre a terra verso di te, la lastra si riempie di crepe che
-- brillano ("CRIC... CRIC...") e poi "CRASH!": si frantuma e le schegge nere lo trapassano di schiena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 15, 30)
	local VIOLET = Color3.fromRGB(170, 70, 255)

	local function mirror(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or VIOLET)
		local glass = item.colors[1] or BLACK
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local B = S.ground(P + d * 3)
		local back = S.ground(B - d * 10)
		local slab = S.part({ size = Vector3.new(5, 7, 0.5), color = glass, mat = "Glass", transp = 0.1, life = 1.6 })
		local face = CFrame.lookAt(B, B - d)
		S.anim(0.3, function(a)
			if slab.Parent then
				slab.CFrame = face * CFrame.new(0, 3.5 - 7 * (1 - S.ease.back(a)), 0)
			end
		end)
		S.fx("uproot", { pos = B, r = 2.5 })
		S.say(B + UP * 9, "SPECCHIO NERO", c, 0.9)
		S.part({ size = Vector3.new(3, 0.1, 10), color = c, neon = true, transp = 0.5, life = 0.85,
			cf = CFrame.lookAt((B + back) / 2 + UP * 0.08, back + UP * 0.08) })
		S.warn(P, 3, 0.8, c)
		-- crepe che brillano sulla lastra
		for i = 1, 3 do
			G.after(0.25 + i * 0.15, function()
				if not slab.Parent then
					return
				end
				local cr = S.part({ size = Vector3.new(0.15, 2.5 + i, 0.6), color = c, neon = true, life = 0.6,
					cf = face * CFrame.new((i - 2) * 1.3, 3.5, 0) * CFrame.Angles(0, 0, (i - 2) * 0.6 + 0.3) })
				S.remove(cr, 0.85 - i * 0.15)
				if i == 1 then
					S.say(slab, "CRIC... CRIC...", c, 0.5)
				end
			end, "ossidiana")
		end
		-- CRASH: le schegge partono verso di te
		G.after(0.9, function()
			if not slab.Parent then
				return
			end
			S.remove(slab)
			if not u.alive then
				return
			end
			S.show("label", B + UP * 6, { tx = "CRASH!", c = c, size = 1.3 })
			S.show("props", B + UP * 3, { mode = "wedge", c = glass, c2 = c, n = 8, size = 0.5 })
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, 5 do
				local sh = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 0.8), color = glass, mat = "Glass", life = 1.4 })
				local from = B + UP * (1.5 + (i % 3)) + side * ((i - 3) * 0.9)
				local to = back + side * ((i - 3) * 1.4) + UP * 0.4
				S.fly(sh, from, to, 0.25, 0.5, function()
					S.fade(sh, 0.6)
				end, 2)
			end
			S.line(u, B + UP, back + UP, 1.8, 7 * k, { knock = 35, fx = item.fx, bag = w })
		end, "ossidiana")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			mirror(ps, item, w)
		end,
	}
end
