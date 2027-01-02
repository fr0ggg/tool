-- CORAZZA DA INSETTO (stella T, transform): diventi un insettone corazzato che spacca tutto, come sempre. In
-- piu' sotto il nemico si disegna un BERSAGLIO DA CURLING (gli anelli sono l'avviso) e le due ELITRE lucide
-- della tua corazza si staccano dalla schiena, "CLIC! CLAC!", e partono a scivolare come pietre da curling.
-- La prima si ferma corta: "CORTA!". La seconda la tampona, "CARAMBOLA!", e la prima schizza avanti
-- girando e lo travolge. "PUNTO!": il bersaglio si illumina; poi le elitre tornano in volo sulla tua schiena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(40, 150, 90)
	local SHINE = Color3.fromRGB(150, 255, 200)
	local RINGS = { Color3.fromRGB(60, 110, 230), Color3.fromRGB(245, 245, 245), Color3.fromRGB(225, 50, 50) }
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function curl(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SHELL
		local c = G.fxColor(item.fx, SHINE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local rings = {}
		for i = 1, 3 do
			local r = 10 - i * 2.8
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.06 + i * 0.02, r, r), color = RINGS[i], transp = 0.3, life = L, cf = CFrame.new(P + UP * (0.05 + i * 0.02)) * V })
		end
		local el = {}
		for i = 1, 2 do
			el[i] = {
				disk = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.8, 2.8), color = cS, mat = "Glass", life = L }),
				gleam = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SHINE, neon = true, life = L }),
				s = (i == 1) and 1 or -1,
				pos = nil,
				spin = 0,
			}
		end
		local function onBack(i)
			local rc = u.root.CFrame
			return rc * CFrame.new(el[i].s * 0.8, 0.6, 0.9) * CFrame.Angles(0.3, 0, el[i].s * 0.5)
		end
		S.loop(function(dt, t)
			if el.done or not el[1].disk.Parent then
				return false
			end
			for i = 1, 2 do
				local q = el[i]
				local cf
				if q.pos and u.root then
					cf = CFrame.new(q.pos) * CFrame.Angles(0, q.spin, 0) * V
				elseif u.root then
					cf = onBack(i) * CFrame.Angles(0, 0, math.pi / 2) * V
				end
				if cf then
					q.disk.CFrame = cf
					q.gleam.CFrame = cf * CFrame.new(0.3, 0.5, 0.5)
				end
			end
			return u.alive
		end, L)
		S.say(u.root, "CLIC! CLAC!", cS, 0.5)
		S.warn(P, 4.6, 2.2, c)
		local G0 = S.ground(G.pos(u)) + UP * 0.4
		local S1 = P - d * 3.6 + UP * 0.4
		local function slide(q, from, to, time, ease, done, seen)
			local last = from
			S.anim(time, function(a)
				q.pos = from:Lerp(to, ease(a))
				q.spin = q.spin + 0.25
				if seen then
					S.sweep(u, last, q.pos, 2.2, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = bag }, seen)
				end
				last = q.pos
			end, done)
		end
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				slide(el[1], G0, S1, 0.7, S.ease.out)
			end },
			{ 0.95, function()
				S.say(S1 + UP * 2, "CORTA!", cS, 0.5)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				slide(el[2], S.ground(G.pos(u)) + UP * 0.4, S1 - d * 2.6, 0.45, S.ease.lin)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", S1 + UP * 4, { tx = "CARAMBOLA!", c = SHINE, size = 1.1 })
				S.show("sparkle", S1 + UP, { c = SHINE, n = 8 })
				slide(el[1], S1, P + d * 3.5 + UP * 0.4, 0.4, S.ease.out, nil, {})
				slide(el[2], S1 - d * 2.6, S1 - d * 1, 0.3, S.ease.out)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				for i = 1, 3 do
					rings[i].Material = Enum.Material.Neon
				end
				S.show("label", P + UP * 6, { tx = "PUNTO!", c = RINGS[3], size = 1.2 })
				S.hit(u, P, 4.6, 4 * k, { knock = 10, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, 2 do
					local q = el[i]
					local from = q.pos
					S.anim(0.5, function(a)
						if u.root and from then
							q.pos = from:Lerp(onBack(i).Position, a) + UP * 5 * a * (1 - a) * 4
						end
					end, function()
						q.pos = nil
					end)
				end
			end },
			{ 3.0, function()
				S.say(u.root, "LUCIDE E PRONTE!", cS, 0.6)
			end },
			{ 3.25, function()
				el.done = true
				for i = 1, 2 do
					S.fade(el[i].disk, 0.3)
					S.fade(el[i].gleam, 0.3)
				end
				for i = 1, 3 do
					S.fade(rings[i], 0.3)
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
			G.after(0.15, function()
				curl(ps, item)
			end, "corazza_da_insetto")
		end,
	}
end
