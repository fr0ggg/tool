-- SWIPE (stella O, melee): il colpo di dito larghissimo resta. Al primo colpo e poi ogni quattro, attorno al
-- nemico si accendono per terra nove pallini in griglia, come la schermata di sblocco di un telefono. Quattro
-- pallini si illuminano uno dopo l'altro e tra loro compare una traccia sbiadita: e' la sequenza (e l'avviso!).
-- Poi una scia di luce la ripassa strisciando da un pallino all'altro e chi ci sta sopra prende una sferzata.
-- L'ultimo tratto finisce sul pallino centrale: "SBLOCCATO!" e un'onda lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(90, 200, 255)
	local DIM = Color3.fromRGB(70, 80, 100)
	local WHITE = Color3.fromRGB(250, 250, 255)
	-- la sequenza sulla griglia 3x3 (colonna, riga): diagonale, lato, poi al centro
	local PATH = { { -1, 1 }, { 1, -1 }, { 1, 1 }, { 0, 0 } }
	local SP = 4

	local function unlock(ps, item)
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
		local c = G.fxColor(item.fx, item.colors[2] or SKY)
		local L = 3.3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local grid = S.face(P, d)
		local function at(cr)
			return (grid * CFrame.new(cr[1] * SP, 0.25, cr[2] * SP)).Position
		end
		local dots = {}
		for x = -1, 1 do
			for z = -1, 1 do
				dots[x .. "," .. z] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = DIM, cf = CFrame.new(at({ x, z })) * CFrame.Angles(0, 0, math.pi / 2), life = L })
			end
		end
		local ghost, trail = {}, {}
		for i = 1, 3 do
			ghost[i] = S.part({ size = Vector3.new(0.5, 0.15, 0.1), color = c, neon = true, transp = 1, life = L })
			trail[i] = S.part({ size = Vector3.new(0.9, 0.3, 0.1), color = WHITE, neon = true, transp = 1, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = WHITE, neon = true, transp = 1, life = L })
		local function stretch(p, a, b, w, h)
			local len = (b - a).Magnitude
			if len < 0.05 then
				p.Transparency = 1
				return
			end
			p.Size = Vector3.new(w, h, len)
			p.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		S.say(u.model, "SBLOCCA...", c, 0.7)
		-- anteprima: i pallini si accendono in ordine e compare la traccia sbiadita
		for i = 1, #PATH do
			G.after(0.15 + (i - 1) * 0.22, function()
				local dot = dots[PATH[i][1] .. "," .. PATH[i][2]]
				if not (dot and dot.Parent) then
					return
				end
				dot.Color = c
				dot.Material = Enum.Material.Neon
				S.show("ring", at(PATH[i]), { c = c, r = 1.5 })
				if i > 1 then
					ghost[i - 1].Transparency = 0.6
					stretch(ghost[i - 1], at(PATH[i - 1]) + UP * 0.1, at(PATH[i]) + UP * 0.1, 0.5, 0.15)
				end
			end, "swipe anteprima")
		end
		S.warn(P, 4.5, 2.0, c)
		-- la scia ripassa la sequenza (ogni tratto 0,22 s, colpisce chi ci sta sopra una volta)
		local function segment(i)
			if not (u.alive and head.Parent) then
				return
			end
			local a, b = at(PATH[i]) + UP * 1.5, at(PATH[i + 1]) + UP * 1.5
			local seen = {}
			local last = a
			trail[i].Transparency = 0
			head.Transparency = 0
			S.anim(0.22, function(t)
				local p = a:Lerp(b, t)
				head.CFrame = CFrame.new(p)
				stretch(trail[i], a, p, 0.9, 0.3)
				S.sweep(u, last, p, 1.6, 3 * k, { knock = 6, fx = item.fx, bag = bag }, seen)
				last = p
			end)
		end
		S.seq({
			{ 1.2, function() segment(1) end },
			{ 1.45, function() segment(2) end },
			{ 1.7, function() segment(3) end },
			{ 1.98, function()
				if not u.alive then
					return
				end
				head.Transparency = 1
				S.show("label", P + UP * 7, { tx = "SBLOCCATO!", c = c, size = 1.3 })
				S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for _, dot in pairs(dots) do
					S.fade(dot, 0.3)
				end
				for i = 1, 3 do
					S.fade(ghost[i], 0.3)
					S.fade(trail[i], 0.3)
				end
				S.fade(head, 0.2)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.swipeT or 0) then
				return
			end
			w.swipeT = G.now() + 3
			unlock(ps, item)
		end,
	}
end
