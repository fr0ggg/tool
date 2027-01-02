-- GOMMA DA CANCELLARE (stella E, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni tre
-- la gomma parte ad arco sul nemico (cerchio rosa: "CANCELLO!"). Se lo prende ci rimbalza sopra tre volte
-- strofinando ("SKRITCH!"): la meta' di sopra del nemico diventa un riquadro bianco sbiadito, lui si
-- rimpicciolisce e intanto piovono briciole di gomma. Dopo 3 s la gomma torna in mano a te ("TORNO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 170)
	local PAPER = Color3.fromRGB(250, 250, 245)

	local function erase(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local land = S.ground(G.pos(foe))
		local gum = S.model(item, { height = 1.4 })
		S.remove(gum, 5)
		S.warn(land, 3.2, 0.6, c)
		S.say(u.model, "CANCELLO!", c, 0.7)
		S.fly(gum, G.muzzle(u), land + UP * 2, 0.6, 5, function()
			if not (u.alive and gum.Parent) then
				S.remove(gum)
				return
			end
			local d = foe.alive and (Vector3.new(G.pos(foe).X - land.X, 0, G.pos(foe).Z - land.Z)).Magnitude or 99
			local t = (d <= 3.6) and foe or nil
			if not t then
				local list = S.targets(u.team, land, 3.2)
				t = list[1] and list[1].u
			end
			if not t then
				S.show("label", land + UP * 2, { tx = "MANCATO", c = c, size = 0.8 })
				S.fly(gum, S.cf(gum).Position, G.muzzle(u), 0.5, 3, function()
					S.remove(gum)
				end, 2)
				return
			end
			S.hitOne(u, t, 6 * k, { knock = 5, fx = item.fx, bag = w })
			S.status(t, "shrink", 3, 1, u)
			S.status(t, "slow", 3, 0.7, u)
			-- la meta' cancellata: un riquadro bianco sbiadito che lo segue
			local blank = S.part({ size = Vector3.new(2.8, 2.2, 2.8), color = PAPER, transp = 0.35, mat = "Neon", life = 3.2 })
			local rubs = 0
			S.anim(3, function(a)
				if not t.alive then
					return
				end
				local tp = G.pos(t)
				if blank.Parent then
					blank.CFrame = CFrame.new(tp + UP * 1.4)
					blank.Transparency = 0.35 + a * 0.5
				end
				-- la gomma salta sulla testa e strofina avanti e indietro
				if gum.Parent then
					local hop = math.abs(math.sin(a * math.pi * 6)) * 1.5
					S.place(gum, CFrame.new(tp + UP * (3 + hop) + Vector3.new(math.sin(a * 40) * 0.6, 0, 0)) * CFrame.Angles(0, 0, math.rad(90)))
				end
				local n = math.floor(a * 3)
				if n > rubs then
					rubs = n
					S.show("label", tp + UP * 4.5, { tx = "SKRITCH!", c = c, size = 0.7 })
					S.show("props", tp + UP * 3, { mode = "cube", c = c, n = 5, size = 0.25 })
					if rubs <= 2 and u.alive then
						S.hitOne(u, t, 2 * k, { knock = 0, bag = w })
					end
				end
			end, function()
				S.remove(blank)
				if gum.Parent and u.alive then
					S.say(gum, "TORNO!", c, 0.6)
					S.fly(gum, S.cf(gum).Position, G.muzzle(u), 0.5, 3, function()
						S.remove(gum)
					end, 2)
				else
					S.remove(gum)
				end
			end)
		end, 3)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if (w.n or 1) % 3 ~= 1 then
				return false
			end
			return erase(ps, item, w)
		end,
	}
end
