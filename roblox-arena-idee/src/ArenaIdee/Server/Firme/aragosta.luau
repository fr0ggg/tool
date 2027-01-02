-- ARAGOSTA (stella F, arma): le chele pizzicano come sempre e a ogni colpo fanno "CLAC!". Al quarto colpo
-- sotto il nemico piu' vicino il terreno si crepa (cerchio rosso d'avviso) e spunta una chela gigante a
-- bocca spalancata: "CRIC... CRAC!" si chiude di scatto, lo stritola, lo solleva in aria e lo scaraventa
-- di lato. Poi la chela schiocca soddisfatta due volte e torna sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 35)
	local DARK = Color3.fromRGB(140, 25, 20)

	local function bigClaw(ps, item, w)
		local u = ps.unit
		local k = S.mul(item)
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or DARK
		local e = S.enemy(u, 28)
		local at = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
		local side = Vector3.new(1, 0, 0)
		local dir = G.flatDir(G.pos(u), at)
		if dir.Magnitude > 0.01 then
			side = Vector3.new(-dir.Z, 0, dir.X)
		end
		local H = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4
		S.warn(at, R, 0.8, c1)
		S.fx("crater", { pos = at, r = R })
		S.say(at + UP * 4, "CRIC...", c1, 0.7)
		-- due mezze chele (cunei) incernierate a terra, prima nascoste sotto
		local halves = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local p = S.part({ shape = "Wedge", size = Vector3.new(1.6, H, 3), color = (i == 1) and c1 or c2, mat = "SmoothPlastic", life = 3 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c2, life = 3 })
			halves[i] = { p = p, tip = tip, s = s }
		end
		local open = 0
		local rise = 0
		local fwd = (dir.Magnitude > 0.01) and dir or Vector3.new(0, 0, -1)
		S.loop(function()
			for i = 1, 2 do
				local h = halves[i]
				if not h.p.Parent then
					return false
				end
				local hinge = at - UP * (H * (1 - rise)) + side * h.s * 0.9
				local cf = CFrame.lookAt(hinge, hinge + fwd) * CFrame.Angles(0, 0, -h.s * math.rad(open)) * CFrame.new(0, H / 2, 0)
				h.p.CFrame = cf * CFrame.Angles(0, (h.s > 0) and math.pi / 2 or -math.pi / 2, 0)
				h.tip.CFrame = cf * CFrame.new(0, H / 2, 0)
			end
			return true
		end, 3)
		S.anim(0.4, function(a)
			rise = S.ease.out(a)
			open = 35 * a
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					open = 35 - 50 * a
				end)
				S.show("label", at + UP * (H + 1), { tx = "CRAC!", c = c1, size = 1.4 })
				S.shake(at, 0.8)
				local _, list = S.hit(u, at, R, 10 * k, { knock = 10, up = 40, stun = 0.6, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					local t = list[i].u
					G.after(0.35, function()
						if t.alive then
							G.knock(t, side * 50 + UP * 10)
						end
					end, "aragosta lancio")
				end
			end },
			{ 1.3, function()
				S.say(at + UP * (H + 1), "CLAC CLAC!", c1, 0.7)
				S.anim(0.3, function(a)
					open = -15 + 40 * math.abs(math.sin(a * math.pi * 2))
				end)
			end },
			{ 1.7, function()
				S.anim(0.4, function(a)
					rise = 1 - a
				end, function()
					for i = 1, 2 do
						S.remove(halves[i].p)
						S.remove(halves[i].tip)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			if (w.n or 1) % 4 ~= 0 then
				S.show("label", G.pos(u) + S.dir(u, ps.aim) * 3 + UP * 2, { tx = "CLAC!", c = item.colors[1] or RED, size = 0.6 })
				return
			end
			bigClaw(ps, item, w)
		end,
	}
end
