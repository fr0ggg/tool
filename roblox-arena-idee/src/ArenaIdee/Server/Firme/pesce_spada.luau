-- PESCE SPADA (stella E, arma): i colpi normali restano. Al 2o colpo (e poi ogni 4) impugni il pesce
-- come uno spadaccino: due affondi rapidi "FFT! FFT!" (ognuno col suo cerchietto), intanto a terra
-- davanti a te si allunga una striscia d'acqua e una pinna a vela la percorre tagliando la superficie.
-- Poi la stoccata lunga: scatti dritto lungo la scia ("STOCCATA!") e chi ci sta sopra viene infilzato
-- e spinto via, tra gli spruzzi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 170, 235)
	local FOAM = Color3.fromRGB(225, 245, 255)
	local SAIL = Color3.fromRGB(30, 50, 110)

	local function fencer(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local look = S.dir(u, ps.aim)
		local reach = 6 * math.clamp(math.sqrt(item.size or 1), 0.9, 1.4)
		local L = 20
		item.ready = G.now() + 1.7
		S.say(u.model, "FFT! FFT!", FOAM, 0.8)
		-- due affondi rapidi
		for i = 1, 2 do
			local p0 = S.ground(G.pos(u) + look * reach)
			S.warn(p0, 2.6, 0.5 + (i - 1) * 0.25, c)
			G.after(0.5 + (i - 1) * 0.25, function()
				if not (u.alive and u.root) then
					return
				end
				local a = G.pos(u)
				S.fx("line", { from = a + UP * 0.5, to = p0 + UP * 2, c = FOAM, w = 0.1 })
				S.hit(u, p0, 2.6, 4 * k, { knock = 6, fx = item.fx, bag = w })
			end, "affondo pesce")
		end
		-- la scia d'acqua a terra e la pinna che la percorre
		local a0 = S.ground(G.pos(u))
		local b0 = S.ground(a0 + look * L)
		local strip = S.part({ size = Vector3.new(1.6, 0.08, 0.1), color = c, neon = true, transp = 0.3, life = 2 })
		local fin = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1.4, 1.6), color = item.colors[1] or SAIL, life = 1.3 })
		S.anim(0.7, function(a)
			if not strip.Parent then
				return
			end
			local len = math.max(0.1, L * a)
			strip.Size = Vector3.new(1.6, 0.08, len)
			strip.CFrame = S.face(a0 + look * (len / 2) + UP * 0.05, look)
			if fin.Parent then
				fin.CFrame = S.face(a0 + look * len + UP * 0.6, look) * CFrame.Angles(0, math.pi, 0)
			end
		end, function()
			S.fade(fin, 0.2)
		end)
		S.warn(a0:Lerp(b0, 0.5), 2.5, 1.1, c)
		-- la stoccata lunga lungo la scia
		G.after(1.1, function()
			if not (u.alive and u.root) then
				return
			end
			S.show("label", G.pos(u) + look * 4 + UP * 4, { tx = "STOCCATA!", c = FOAM, size = 1.2 })
			G.motion(u, "dash", look * 70, 0.25)
			S.fx("dash", { model = u.model, c = c })
			S.fx("line", { from = a0 + UP * 2, to = b0 + UP * 2, c = FOAM, w = 0.2, big = true })
			S.line(u, a0, b0, 2.2, 10 * k, { knock = 45, fx = item.fx, bag = w })
			for i = 1, 3 do
				S.fx("pop", { pos = a0:Lerp(b0, i / 3), r = 2, c = FOAM })
			end
			S.fade(strip, 0.6)
		end, "stoccata")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 2 then
				return false
			end
			return fencer(ps, item, w)
		end,
	}
end
