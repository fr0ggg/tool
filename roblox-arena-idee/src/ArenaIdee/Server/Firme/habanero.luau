-- HABANERO (stella J, bomba): lanci il peperoncino, che atterra vicino al nemico e comincia a SUDARE:
-- gocce che schizzano, trema e sopra si riempie la barra "PICCANTE". Attorno si accendono tre cerchi di
-- calore uno dopo l'altro, sempre piu' larghi ("CALDO..." "CALDISSIMO!" "INFERNO!"). Poi esplode in una
-- colonna di fuoco "PICCANTE!!!" e il suo picciolo verde vola in alto e ricade a terra con un "plink".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local RED = Color3.fromRGB(230, 40, 20)
	local SWEAT = Color3.fromRGB(150, 210, 255)
	local STEM = Color3.fromRGB(70, 150, 50)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, RED)
		local R = ((item.p and item.p.radius) or 10) * math.clamp(sz, 0.8, 1.2)
		local e = S.enemy(u, 45)
		local P = S.ground(e and (G.pos(e) + G.flatDir(G.pos(e), G.pos(u)) * 2) or (G.pos(u) + dir * 14))
		local chili = S.model(item, { height = 2.2 * sz })
		S.remove(chili, 3)
		S.warn(P, 3.5, 1.9, cO)
		S.say(u.model, "NON MANGIARLO!", cO, 0.7)
		S.fly(chili, G.pos(u) + UP * 2, P + UP * 1.2, 0.5, 6, function()
			if not S.alive(rec) then
				return
			end
			S.fx("thud", { pos = P, r = 2 })
			S.show("meter", chili, { tx = "PICCANTE", c = RED, dur = 1.3 })
			S.show("tint", chili, { c = RED, dur = 1.4 })
			-- trema e suda
			local tDrop = 0
			S.anim(1.4, function(a, dt)
				if not chili.Parent then
					return
				end
				S.place(chili, CFrame.new(P + UP * 1.2) * CFrame.Angles(0, a * 6, math.sin(a * 60) * 0.12 * (0.3 + a)))
				tDrop = tDrop + (dt or 0)
				if tDrop > 0.12 then
					tDrop = 0
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.5, 0.35), color = SWEAT, transp = 0.2, life = 0.6, cf = CFrame.new(P + UP * 2) })
					local away = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 6
					S.fly(drop, P + UP * 2, S.ground(P + away) + UP * 0.2, 0.45, 2)
				end
			end)
		end, 3)
		-- tre cerchi di calore sempre piu' larghi
		local steps = { { 0.5, 3.5, "CALDO..." }, { 0.85, R * 0.65, "CALDISSIMO!" }, { 1.2, R, "INFERNO!" } }
		for i = 1, 3 do
			local s = steps[i]
			G.after(s[1], function()
				if not S.alive(rec) then
					return
				end
				S.warn(P, s[2], 1.9 - s[1], i == 3 and RED or cO)
				S.show("ring", P + UP * 0.3, { c = i == 3 and RED or cO, r = s[2], dur = 0.4 })
				S.say(P + UP * (4 + i), s[3], i == 3 and RED or cO, 0.6)
			end, "habanero cerchio")
		end
		-- lo scoppio
		G.after(1.9, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.remove(chili)
			S.show("label", P + UP * 7, { tx = "PICCANTE!!!", c = RED, size = 1.5 })
			S.shake(P, 1.2)
			S.boom(u, P, R, 16 * k, { knock = 35, up = 12, burn = 2, fx = item.fx, c = c, bag = rec })
			local col = S.part({ shape = "Cylinder", size = Vector3.new(2, 4, 4), color = cO, neon = true, transp = 0.2, life = 1, cf = CFrame.new(P + UP) * CFrame.Angles(0, 0, math.pi / 2) })
			S.anim(0.6, function(a)
				if col.Parent then
					col.Size = Vector3.new(2 + 16 * a, 4 + 2 * a, 4 + 2 * a)
					col.CFrame = CFrame.new(P + UP * (1 + 8 * a)) * CFrame.Angles(0, 0, math.pi / 2)
					col.Transparency = 0.2 + 0.8 * a
				end
			end)
			S.show("smoke", P + UP * 4, { c = Color3.fromRGB(90, 80, 80), n = 5, r = 2 })
			-- il picciolo vola in alto e ricade
			local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.5, 0.5), color = item.colors[2] or STEM, life = 2.5, cf = CFrame.new(P + UP * 2) })
			local land = S.ground(P + dir * 3)
			S.fly(stem, P + UP * 2, land + UP * 0.3, 1.3, 18, function()
				S.say(land + UP * 1.5, "plink", STEM, 0.6)
				S.fade(stem, 0.6)
			end, 4)
		end, "habanero boom")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			local d = dir or S.dir(u)
			S.seq({ { 0.2, function()
				if S.alive(rec) then
					run(rec, d)
				end
			end } })
		end,
	}
end
