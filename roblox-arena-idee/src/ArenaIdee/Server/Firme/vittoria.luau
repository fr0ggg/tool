-- VITTORIA (stella F, potere): la cura normale resta. In piu' sotto i tuoi piedi sale un PODIO a tre
-- gradini: tu stai sul gradino d'oro col numero 1, in una colonna di luce dorata. Poi "FUORI DAL PODIO!":
-- il gradino d'argento e quello di bronzo si staccano e volano uno dopo l'altro sul nemico (cerchio
-- d'avviso dove cadranno). Alla fine il podio rientra nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BRONZE = Color3.fromRGB(205, 130, 70)

	local function podium(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
		local center = S.ground(G.pos(u))
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- tre gradini: { colore, altezza, posizione, numero }
		local steps = {
			{ gold, 3, center, "1" },
			{ SILVER, 2, center - side * 4.2, "2" },
			{ BRONZE, 1.3, center + side * 4.2, "3" },
		}
		for i = 1, 3 do
			local s = steps[i]
			s.part = S.part({ size = Vector3.new(4, s[2], 4), color = s[1], mat = "Metal", life = 3.6, cf = CFrame.new(s[3] - UP * s[2] / 2) })
			S.anim(0.4, function(a)
				if s.part.Parent then
					s.part.CFrame = CFrame.new(s[3] + UP * (s[2] / 2) * (2 * S.ease.back(a) - 1))
				end
			end)
			S.say(s.part, s[4], s[1], 1.4)
		end
		S.ride(u, steps[1].part, 2.2)
		S.show("spot", u, { c = gold, dur = 1.4 })
		S.show("sparkle", u, { c = gold, n = 14 })
		S.say(u.model, "SONO PRIMO!", gold, 0.9)
		-- un gradino vola ad arco sul nemico (posizione bloccata quando compare il cerchio)
		local function hurl(i, label, extra)
			local s = steps[i]
			if not (u.alive and s.part.Parent) then
				return
			end
			local foe = S.enemy(u, 45)
			local land = foe and S.ground(G.pos(foe)) or S.front(u, 14, ps.aim)
			S.warn(land, 3.5, 0.7, s[1])
			S.fly(s.part, s.part.Position, land + UP * s[2] / 2, 0.7, 9, function()
				S.fx("thud", { pos = land, r = 3.5 })
				S.show("label", land + UP * 4, { tx = label, c = s[1] })
				if u.alive then
					S.hit(u, land, 3.5, 8 * k, { knock = 35, stun = extra, fx = item.fx, bag = bag })
				end
				S.fade(s.part, 0.6)
			end, 1)
		end
		S.seq({
			{ 0.8, function()
				if u.alive then
					S.say(u.model, "FUORI DAL PODIO!", gold, 0.9)
				end
				hurl(2, "ARGENTO!", nil)
			end },
			{ 1.3, function()
				hurl(3, "BRONZO!", 0.8)
			end },
			-- il podio rientra
			{ 2.4, function()
				S.unride(u)
				local p = steps[1].part
				if p.Parent then
					local from = p.Position
					S.anim(0.6, function(a)
						if p.Parent then
							p.CFrame = CFrame.new(from - UP * 3 * a)
						end
					end, function()
						S.remove(p)
					end)
				end
			end },
		})
	end

	return {
		onUse = function(ps, item)
			podium(ps, item)
		end,
	}
end
