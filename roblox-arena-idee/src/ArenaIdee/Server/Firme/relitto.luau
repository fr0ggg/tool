-- RELITTO (stella I, sradica): accanto a te il prato ribolle e risale il relitto, verde di alghe e
-- gocciolante ("BLUB... CRIIIC!"). Lo scagli ad arco: in volo si rigira e piomba a chiglia in su sul nemico
-- (cerchio = avviso), "CRAAASH!". La stiva si spacca: cinque barili rotolano via a stella travolgendo chi
-- incontrano, volano monete, e una bottiglia col messaggio rimbalza fino ai tuoi piedi: "S.O.S.!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(85, 60, 40)
	local ALGA = Color3.fromRGB(60, 110, 60)
	local SEA = Color3.fromRGB(70, 160, 220)
	local BOTTLE = Color3.fromRGB(120, 200, 140)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SEA)
		local H = 7 * math.clamp(item.size or 1, 0.6, 1.4)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R0 = S.ground(G.pos(u) - d * 2 + side * 6)
		local ship = S.prop("boat", "pirate", { item.colors[1] or DARK, item.colors[2] or ALGA }, H)
		S.remove(ship, 6)
		local up0 = S.face(R0 - UP * H, d) * CFrame.Angles(0, 0, 0.35)
		S.place(ship, up0)
		S.fx("uproot", { pos = R0, r = 5 })
		S.say(R0 + UP * (H + 2), "BLUB... CRIIIC!", ALGA, 0.9)
		S.anim(0.6, function(a)
			if ship.Parent then
				S.place(ship, S.face(R0 + UP * (H * 0.3 * S.ease.out(a) - H * (1 - a)), d) * CFrame.Angles(0, 0, 0.35 * (1 - a)))
			end
		end)
		S.show("smoke", R0 + UP * H * 0.5, { c = SEA, n = 6, r = 3 })
		S.warn(P, 6, 1.6, c)
		S.show("ring", P + UP * 0.3, { c = c, r = 6, dur = 1.5 })
		S.seq({
			-- lo scagli: si rigira in volo e cade a chiglia in su
			{ 0.9, function()
				if not (S.alive(rec) and ship.Parent) then
					return
				end
				S.say(u.model, "OH ISSA!", ALGA, 0.6)
				S.fly(ship, S.cf(ship).Position, P + UP * 1, 0.7, 14, nil, 0.5)
			end },
			{ 1.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.shake(P, 2)
				S.fx("geyser", { c = c, pos = P, r = 6 })
				S.show("label", P + UP * 8, { tx = "CRAAASH!", c = c, size = 1.4 })
				S.hit(u, P, 6, 10 * k, { knock = 20, fx = item.fx, bag = rec })
				for i = 1, 5 do
					local a = (i / 5) * math.pi * 2
					local v = Vector3.new(math.cos(a), 0, math.sin(a))
					S.fx("line", { c = DARK, from = P + v * 2 + UP * 0.2, to = P + v * 14 + UP * 0.2, w = 0.6 })
				end
				S.say(P + UP * 6, "LA STIVA!", DARK, 0.6)
			end },
			-- la stiva si spacca: barili a stella
			{ 2.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fx("coins", { pos = P })
				local seen = {}
				for i = 1, 5 do
					local a = (i / 5) * math.pi * 2
					local v = Vector3.new(math.cos(a), 0, math.sin(a))
					local barrel = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.8, 1.8), color = DARK, mat = "Wood", life = 1.4 })
					local last = nil
					S.anim(0.8, function(t)
						local p = P + v * (2 + 12 * t) + UP * 0.9
						barrel.CFrame = CFrame.lookAt(p, p + v) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(t * 25, 0, 0)
						if last then
							S.sweep(u, last, p, 1.4, 6 * k, { knock = 25, fx = item.fx, bag = rec }, seen)
						end
						last = p
					end, function()
						S.fade(barrel, 0.3)
					end)
				end
				-- la bottiglia col messaggio
				local bottle = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = BOTTLE, mat = "Glass", transp = 0.2, life = 2.5 })
				local to = S.ground(G.pos(u) + d * 2) + UP * 0.4
				S.fly(bottle, P + UP * 3, to, 0.9, 7, function()
					S.show("label", to + UP * 3, { tx = "S.O.S.!", c = BOTTLE, size = 0.9 })
					S.fade(bottle, 0.8)
				end)
			end },
			-- il relitto torna sul fondale
			{ 4.4, function()
				if not ship.Parent then
					return
				end
				local cf = S.cf(ship)
				S.anim(1, function(a)
					if ship.Parent then
						S.place(ship, cf - UP * H * 1.2 * a)
					end
				end, function()
					S.remove(ship)
				end)
				S.fx("uproot", { pos = P, r = 5 })
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.25, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
