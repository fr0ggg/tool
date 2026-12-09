-- INCANTESIMO DI TELETRASPORTO (stella J, move): sparisci in una nuvola viola e ricompari piu' in la',
-- come sempre. Ma l'incantesimo e' CONTAGIOSO: una scintilla viola salta sul nemico e gli attacca il
-- "singhiozzo magico". Ogni volta che attorno a lui girano le stelline (l'avviso) fa "PUF!" e ricompare
-- un passo piu' in la', tutto spaesato. Al terzo PUF ricompare in alto nel cielo... e giu': "SPLAT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 80, 230)
	local SMOKE = Color3.fromRGB(215, 190, 240)

	-- sposta un bersaglio (i giocatori li sposta il server, le creature cambiano posto)
	local function jump(o, pos)
		if not o.alive or o.isBuild or o.anchoredKnock then
			return
		end
		if o.isNpc then
			o.pos = pos
		elseif o.root then
			local look = o.root.CFrame.LookVector
			o.root.CFrame = CFrame.lookAt(pos, pos + Vector3.new(look.X, 0, look.Z + 0.001))
			pcall(function()
				o.root.AssemblyLinearVelocity = Vector3.new(0, -5, 0)
			end)
		end
	end

	local function curse(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or VIOLET)
		local from = G.pos(u) + UP * 2
		local spark = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, neon = true, life = 1, cf = CFrame.new(from) })
		S.say(u.model, "E' CONTAGIOSO!", c, 0.9)
		S.fly(spark, from, G.pos(e) + UP * 2, 0.35, 6, function()
			S.fade(spark, 0.15)
		end)
		local side = G.flatDir(G.pos(u), G.pos(e))
		side = Vector3.new(-side.Z, 0, side.X)
		local hops = { side * 5, side * -9 }
		-- due PUF di lato: stelline attorno (avviso 0,6 s), poi sparisce e ricompare
		for i = 1, 2 do
			local t0 = 0.35 + (i - 1) * 0.6
			local L
			G.after(t0, function()
				if e.alive and u.alive then
					L = S.ground(G.pos(e))
					S.show("sparkle", e, { c = c, n = 8 })
					S.warn(L, 3.5, 0.55, c)
				end
			end, "teletrasporto avviso")
			G.after(t0 + 0.55, function()
				if not (e.alive and u.alive and L) then
					return
				end
				S.fx("poof", { c = SMOKE, pos = L + UP * 2, r = 3 })
				S.show("label", L + UP * 5, { tx = "PUF!", c = c, size = 0.9 })
				local _, list = S.hit(u, L, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					local o = list[j].u
					local Q = S.ground(G.pos(o) + hops[i]) + UP * 3
					jump(o, Q)
					S.fx("poof", { c = SMOKE, pos = Q, r = 2.5 })
					S.say(Q + UP * 3, (i == 1) and "EH?!" or "DOVE SONO?!", SMOKE, 0.6)
				end
			end, "teletrasporto puf")
		end
		-- terzo PUF: ricompare in cielo e ricade nel cerchio
		local P3
		G.after(1.55, function()
			G.report("DBG", "final " .. tostring(e.alive) .. tostring(u.alive))
			if not (e.alive and u.alive) then
				return
			end
			P3 = S.ground(G.pos(e))
			S.warn(P3, 5.5, 0.8, c)
			S.show("glyphs", e, { tx = "*", c = c, n = 10, mode = "spin" })
			S.say(P3 + UP * 5, "OH NO... ANCORA!", c, 0.7)
		end, "teletrasporto avviso finale")
		G.after(2.05, function()
			if not (e.alive and u.alive and P3) then
				return
			end
			local ep = G.pos(e)
			G.report("DBG", tostring( up", P3, ep)
			if Vector3.new(ep.X - P3.X, 0, ep.Z - P3.Z).Magnitude > 6 then
				S.say(ep + UP * 4, "SCAMPATO!", SMOKE, 0.6)
				return
			end
			local top = P3 + UP * 11
			S.fx("poof", { c = SMOKE, pos = G.pos(e), r = 3 })
			S.fx("poof", { c = SMOKE, pos = top, r = 3.5 })
			if e.isNpc then
				G.knock(e, UP * 55)
			else
				jump(e, top)
			end
		end, "teletrasporto in alto")
		G.after(2.35, function()
			if not (u.alive and P3) then
				return
			end
			G.report("DBG", tostring( splat", P3, G.pos(u), S.enemy(u, 80) and G.pos(S.enemy(u, 80)))
			S.show("label", P3 + UP * 4, { tx = "SPLAT!", c = c, size = 1.4 })
			S.fx("quake", { pos = P3, r = 5 })
			S.show("ring", P3 + UP * 0.5, { c = c, r = 5, n = 2 })
			S.hit(u, P3, 5.5, 10 * k, { knock = 12, stun = 0.8, fx = item.fx, bag = bag })
		end, "teletrasporto splat")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				curse(ps, item)
			end, "teletrasporto")
		end,
	}
end
