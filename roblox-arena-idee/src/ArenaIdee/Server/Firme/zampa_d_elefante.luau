-- PANTALONI A ZAMPA (stella Q, force): ogni passo fa un vento che spazza via, come sempre. Al primo colpo e
-- poi ogni tre scende dal cielo una gamba di pantaloni a zampa GIGANTE, arancione a fiori, e la svasatura si
-- posa sul nemico come una campana (il cerchio avvisa): "BALLA CON ME!". Dentro parte la musica e lui balla
-- confuso, "UN PASSO! DUE PASSI!". Poi "GIRAVOLTA!": la zampa gira, si allarga e il suo vento lo spara fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(240, 130, 40)
	local BROWN = Color3.fromRGB(130, 80, 40)
	local FLOWER = Color3.fromRGB(255, 230, 90)

	local function flare(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.zampaBusy = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or ORANGE
		local c2 = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local L = 3
		local parts = {}
		local function mk(shape, size, color)
			local p = S.part({ shape = shape, size = size, color = color, mat = "Fabric", life = L })
			parts[#parts + 1] = p
			return p
		end
		-- dall'alto: la gamba stretta, poi tre anelli sempre piu' larghi (la zampa)
		local tube = mk("Cylinder", Vector3.new(9, 3, 3) * sz, c1)
		local bells = {}
		for i = 1, 3 do
			local r = (3.6 + i * 1.2) * sz
			bells[i] = mk("Cylinder", Vector3.new(1.3, r, r) * sz, (i == 2) and c2 or c1)
		end
		local flowers = {}
		for i = 1, 4 do
			flowers[i] = mk("Ball", Vector3.new(0.9, 0.9, 0.9) * sz, FLOWER)
		end
		local st = { y = 16, sway = 0, turn = 0, wide = 1 }
		S.loop(function()
			if not tube.Parent then
				return false
			end
			local base = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.turn, st.sway)
			tube.CFrame = base * CFrame.new(0, 8.4 * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				local r = (3.6 + i * 1.2) * sz * (1 + (st.wide - 1) * i / 3)
				bells[i].Size = Vector3.new(1.3 * sz, r, r)
				bells[i].CFrame = base * CFrame.new(0, (4.2 - i * 1.2) * sz, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for i = 1, 4 do
				local a = i * math.pi / 2
				local r = (3 + 1.2 * st.wide) * sz
				flowers[i].CFrame = base * CFrame.new(math.cos(a) * r, 1.8 * sz, math.sin(a) * r)
			end
			return true
		end, L)
		S.warn(P, 4.5, 0.8, c)
		S.anim(0.75, function(a)
			st.y = 16 * (1 - S.ease.out(a))
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 9, "BALLA CON ME!", FLOWER, 0.8)
				S.fx("thud", { pos = P, r = 4 })
				local _, list = S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6)
				end
				S.show("glyphs", P + UP * 5, { tx = "~*", c = FLOWER, n = 8, dur = 1.2 })
				S.anim(0.9, function(a)
					st.sway = math.sin(a * math.pi * 4) * 0.12
				end)
			end },
			{ 1.1, function()
				S.show("label", P + UP * 9, { tx = "UN PASSO!", c = c1, size = 0.9 })
			end },
			{ 1.45, function()
				S.show("label", P + UP * 9, { tx = "DUE PASSI!", c = c2, size = 1 })
				S.warn(P, 6.5 * sz, 0.65, c)
			end },
			{ 1.6, function()
				S.anim(0.5, function(a)
					st.turn = a * 9
					st.wide = 1 + a * 0.6
					st.y = a * 1.5
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "GIRAVOLTA!", c = FLOWER, size = 1.3 })
				S.fx("vortex", { c = c, pos = P, r = 6, time = 0.5 })
				S.show("confetti", P + UP * 3, { c = FLOWER, n = 14 })
				S.hit(u, P, 6.5 * sz, 9 * k, { knock = 45, up = 16, fx = item.fx, bag = bag })
				S.anim(0.45, function(a)
					st.y = 1.5 + a * 14
				end)
				for i = 1, #parts do
					S.fade(parts[i], 0.45)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.zampaBusy or 0) then
				return
			end
			flare(ps, item, w)
		end,
	}
end
