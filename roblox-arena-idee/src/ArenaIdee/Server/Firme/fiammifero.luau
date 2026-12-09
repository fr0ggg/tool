-- FIAMMIFERO (stella J, throw): i fiammiferi accesi lanciati restano. Al primo lancio e poi ogni quattro
-- da terra spunta una fila di fiammiferi in piedi che va da te fino al nemico, e in fondo, proprio sotto
-- di lui, un fiammiferone gigante (il cerchio e' l'avviso). Accanto a te compare la scatola: il primo
-- fiammifero si sfrega sul lato, "SKRITCH!", e la fiammella salta di capocchia in capocchia, "FSST! FSST!",
-- fino al gigante: "FWOOOSH!", una vampata che lancia il nemico. Poi i fiammiferi si anneriscono e fumano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(235, 205, 150)
	local HEADC = Color3.fromRGB(200, 30, 30)
	local FLAME = Color3.fromRGB(255, 150, 40)
	local BURNT = Color3.fromRGB(40, 35, 30)
	local N = 5

	local function chain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 30))
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cH = item.colors[2] or HEADC
		local c = G.fxColor(item.fx, FLAME)
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local sticks, heads = {}, {}
		for i = 1, N + 1 do
			local big = i == N + 1
			local q = (big and P) or A:Lerp(P, i / (N + 1.5)) + side * ((i % 2 == 0) and 0.6 or -0.6)
			local h = big and 7 or 2.6
			local s = S.part({ size = Vector3.new(big and 0.9 or 0.35, h, big and 0.9 or 0.35), cf = CFrame.new(q - UP * h), color = cW, mat = "Wood", life = L })
			local hd = S.part({ shape = "Ball", size = Vector3.new(1, 1.2, 1) * (big and 2 or 0.7), cf = CFrame.new(q - UP * 0.5), color = cH, life = L })
			sticks[i] = { p = s, q = q, h = h }
			heads[i] = hd
			S.anim(0.3, function(a)
				local y = -h / 2 + h * S.ease.back(a)
				if s.Parent then
					s.CFrame = CFrame.new(q + UP * y)
					hd.CFrame = CFrame.new(q + UP * (y + h / 2 + (big and 0.9 or 0.3)))
				end
			end)
		end
		-- la scatola accanto a te, con il lato ruvido
		local boxPos = A + side * 2.5 + UP * 1
		local box = S.part({ size = Vector3.new(1.8, 2, 3), cf = S.face(boxPos, d), color = item.colors[3] or Color3.fromRGB(240, 200, 40), life = L })
		local strip = S.part({ size = Vector3.new(0.1, 1.6, 2.6), cf = S.face(boxPos, d) * CFrame.new(-0.92, 0, 0), color = Color3.fromRGB(90, 50, 30), mat = "Sand", life = L })
		S.warn(P, 4.5, 1.6, c)
		S.part({ size = Vector3.new(1.5, 0.1, (P - A).Magnitude), cf = S.face((A + P) / 2 + UP * 0.07, d), color = c, neon = true, transp = 0.6, life = 1.6 })
		local function light(i)
			local hd = heads[i]
			if not hd.Parent then
				return
			end
			hd.Color = c
			hd.Material = Enum.Material.Neon
			local big = i == N + 1
			local f = S.part({ shape = "Ball", size = Vector3.new(1, 1.8, 1) * (big and 3 or 1), cf = CFrame.new(hd.Position + UP * (big and 1.5 or 0.6)), color = FLAME, neon = true, transp = 0.25, life = big and 1.2 or 0.9 })
			S.fade(f, big and 1.1 or 0.8)
		end
		S.seq({
			{ 0.35, function()
				S.say(box, "SKRITCH!", c, 0.6)
				S.show("sparkle", boxPos, { c = c, n = 8, r = 2 })
			end },
			{ 0.55, function()
				for i = 1, N do
					G.after((i - 1) * 0.2, function()
						light(i)
						if u.alive then
							S.show("label", sticks[i].q + UP * 4, { tx = "FSST!", c = c, size = 0.6 })
							S.hit(u, sticks[i].q, 2.2, 1.5 * k, { knock = 4, burn = 1, fx = item.fx, bag = w })
						end
					end, "fiammifero fsst")
				end
			end },
			{ 1.75, function()
				light(N + 1)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 10, { tx = "FWOOOSH!", c = c, size = 1.4 })
				S.fx("blast", { c = c, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 18, burn = 2, fx = item.fx, bag = w })
			end },
			{ 2.4, function()
				for i = 1, N + 1 do
					if heads[i].Parent then
						heads[i].Color = BURNT
						heads[i].Material = Enum.Material.Slate
					end
					S.fade(heads[i], 0.7)
					S.fade(sticks[i].p, 0.7)
				end
				S.show("smoke", P + UP * 6, { c = Color3.fromRGB(120, 120, 120), n = 6 })
				S.fade(box, 0.5)
				S.fade(strip, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			chain(ps, item, w)
		end,
	}
end
