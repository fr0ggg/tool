-- DESTINO (stella T, buff): il destino e' dalla tua e meta' dei colpi tornano a chi li tira, come sempre. In
-- piu' accanto al nemico spunta un palo da incrocio con una FRECCIA viola e oro che gira come una banderuola,
-- "DI QUA? DI LA'?", e poi si ferma puntata su di lui: "TU!". Sul palo spuntano altre tre frecce che girano
-- e si puntano tutte verso di lui: "TUTTE LE STRADE PORTANO A TE!" (il cerchio e' l'avviso). Una dopo l'altra
-- si staccano e gli volano addosso, "TAC! TAC! TAC!", e l'ultima: "ERA SCRITTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(130, 60, 200)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local WOOD = Color3.fromRGB(120, 85, 55)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + sd * 5)
		local L = 3.4
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.6, 0.6), color = WOOD, mat = "Wood", life = L })
		local toP = G.flatDir(Q, P)
		local aim = math.atan2(toP.Z, toP.X)
		-- quattro frecce sul palo: la prima subito, le altre spuntano dopo
		local arrows = {}
		for i = 1, 4 do
			local col = (i % 2 == 1) and cV or cG
			arrows[i] = {
				board = S.part({ size = Vector3.new(1.4, 0.35, 4), color = col, mat = "Wood", life = L, transp = (i == 1) and 0 or 1 }),
				tip = S.part({ size = Vector3.new(1.5, 0.35, 1.5), color = (i % 2 == 1) and cG or cV, life = L, transp = (i == 1) and 0 or 1 }),
				y = 4 + i * 1.1,
				ang = i * 1.7,
				spin = (i % 2 == 0) and -16 or 14,
				fly = nil,
			}
		end
		local st = { y = -9 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			pole.CFrame = CFrame.new(Q + UP * (st.y + 4.5)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local ar = arrows[i]
				local cf
				if ar.fly then
					cf = CFrame.lookAt(ar.fly, ar.fly + ar.fdir)
				else
					ar.ang = ar.ang + ar.spin * dt
					local da = Vector3.new(math.cos(ar.ang), 0, math.sin(ar.ang))
					local ctr = Q + UP * (st.y + ar.y) + da * 2
					cf = CFrame.lookAt(ctr, ctr + da)
				end
				ar.board.CFrame = cf
				ar.tip.CFrame = cf * CFrame.new(0, 0, -2) * CFrame.Angles(0, math.rad(45), 0)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -9 * (1 - S.ease.out(a))
		end)
		S.say(pole, "DI QUA? DI LA'?", cG, 0.7)
		local function point(ar, t)
			ar.spin = 0
			local a0 = ar.ang % (math.pi * 2)
			local tgt = aim % (math.pi * 2)
			if tgt < a0 then
				tgt = tgt + math.pi * 2
			end
			S.anim(t, function(a)
				ar.ang = a0 + (tgt - a0) * S.ease.out(a)
			end)
		end
		local function shoot(i)
			local ar = arrows[i]
			local from = ar.board.Position
			local to = P + UP * 1.5
			local fd = to - from
			ar.fdir = (fd.Magnitude > 0.1) and fd.Unit or Vector3.new(1, 0, 0)
			ar.fly = from
			S.anim(0.22, function(a)
				ar.fly = from:Lerp(to, a)
			end, function()
				if not u.alive then
					return
				end
				local last = (i == 4)
				S.show("label", P + UP * (4 + i * 0.6), { tx = last and "ERA SCRITTO!" or "TAC!", c = (i % 2 == 1) and cV or cG, size = last and 1.2 or 0.8 })
				S.show("sparkle", to, { c = cG, n = 5 })
				S.hit(u, P, 4, (last and 8 or 4) * k, { knock = last and 26 or 3, up = last and 10 or 0, fx = item.fx, bag = bag })
				S.fade(ar.board, 0.25)
				S.fade(ar.tip, 0.25)
			end)
		end
		S.seq({
			{ 0.7, function()
				point(arrows[1], 0.25)
			end },
			{ 0.95, function()
				S.show("label", Q + UP * 10, { tx = "TU!", c = cV, size = 1.3 })
				for i = 2, 4 do
					arrows[i].board.Transparency = 0
					arrows[i].tip.Transparency = 0
				end
				S.show("smoke", Q + UP * 6, { c = cV, n = 4 })
				S.warn(P, 4, 1.75, c)
			end },
			{ 1.3, function()
				for i = 2, 4 do
					point(arrows[i], 0.2)
				end
				S.say(pole, "TUTTE LE STRADE PORTANO A TE!", cG, 1)
			end },
			{ 1.75, function()
				shoot(1)
			end },
			{ 1.95, function()
				shoot(2)
			end },
			{ 2.15, function()
				shoot(3)
			end },
			{ 2.45, function()
				shoot(4)
			end },
			{ 2.8, function()
				S.say(pole, "ERA DESTINO!", cV, 0.6)
			end },
			{ 3.0, function()
				S.fade(pole, 0.35)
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
				go(ps, item)
			end, "destino")
		end,
	}
end
