-- MUSCHIO (stella J, buff): ti copri di muschio morbido che attutisce i colpi, come sempre. In piu' dietro
-- di te si stacca da terra una ZOLLA di muschio grande come un tappetino: si solleva da un lato,
-- "UN PO' DI MORBIDO...", poi la giri come una frittata! Vola sopra la tua testa facendo una capriola
-- (il cerchio dice dove cade) e atterra sul nemico a terra in su: "SPLAF!", e lui resta impiastricciato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOSS = Color3.fromRGB(70, 130, 50)
	local SOIL = Color3.fromRGB(100, 70, 40)

	local function flip(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local moss = item.colors[1] or MOSS
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 200, 80))
		local e = S.enemy(u, 50)
		local P = e and S.ground(G.pos(e)) or S.front(u, 14, ps.aim)
		local me = S.ground(G.pos(u))
		local d = G.flatDir(me, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local axis = UP:Cross(d).Unit
		local start = me - d * 4
		-- la zolla: sopra il muschio, sotto la terra
		local top = S.part({ size = Vector3.new(4.5, 0.5, 4.5), color = moss, mat = "Grass", life = 3.6 })
		local bot = S.part({ size = Vector3.new(4.5, 0.6, 4.5), color = SOIL, mat = "Ground", life = 3.6 })
		local function put(pos, ang)
			local cf = CFrame.new(pos) * CFrame.fromAxisAngle(axis, ang) * CFrame.lookAt(Vector3.new(), d)
			if top.Parent then
				top.CFrame = cf * CFrame.new(0, 0.25, 0)
				bot.CFrame = cf * CFrame.new(0, -0.3, 0)
			end
		end
		put(start + UP * 0.1, 0)
		S.fx("uproot", { pos = start, r = 3 })
		S.say(u.model, "UN PO' DI MORBIDO...", c, 0.8)
		-- si solleva da un lato e trema
		S.anim(0.5, function(a)
			put(start + UP * (0.1 + a * 0.9), -0.5 * a + math.sin(a * 30) * 0.05)
		end)
		S.warn(P, 4, 1.25, c)
		G.after(0.5, function()
			if not top.Parent then
				return
			end
			S.say(u.model, "OPLA'!", c, 0.6)
			local from = start + UP
			-- la capriola: vola ad arco sopra di te e gira di mezzo giro
			S.anim(0.75, function(a)
				local pos = from:Lerp(P + UP * 0.6, a) + UP * (10 * 4 * a * (1 - a))
				put(pos, -0.5 + (math.pi + 0.5) * S.ease.inOut(a))
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPLAF!", c = moss, size = 1.3 })
				S.show("props", P + UP, { c = moss, c2 = SOIL, n = 10, mode = "cube", size = 0.4 })
				S.fx("thud", { pos = P, r = 4 })
				local _, list = S.hit(u, P, 4, 8 * k, { knock = 6, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sticky", 1.5, 1, u)
				end
				G.after(1, function()
					S.fade(top, 0.8)
					S.fade(bot, 0.8)
				end, "muschio")
			end)
		end, "muschio")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				flip(ps, item)
			end, "muschio")
		end,
	}
end
