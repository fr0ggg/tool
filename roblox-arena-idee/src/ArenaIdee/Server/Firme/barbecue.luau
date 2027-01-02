-- BARBECUE (stella F, trappola): davanti a te si accende una griglia rovente con le braci (stare vicino
-- scotta). Sopra fluttua una grossa spatola che gira le polpette sfrigolanti: "GIRA!" e la polpetta
-- vola ad arco verso il nemico piu' vicino, con un cerchio arancione dove cadra'. "SPLAT!": chi c'e'
-- sotto si brucia. Tre polpette, e l'ultima e' una doppia enorme col cerchio piu' grande.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(60, 60, 65)
	local EMBER = Color3.fromRGB(255, 110, 30)
	local MEAT = Color3.fromRGB(120, 65, 35)
	local STEEL = Color3.fromRGB(200, 200, 210)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local fire = G.fxColor(item.fx, item.colors[2] or EMBER)
			local o = S.ground(spot)
			local grill = S.part({ size = Vector3.new(4, 0.25, 3), cf = S.face(o + UP * 1.6, dir), color = item.colors[1] or IRON, mat = "DiamondPlate", life = 7 })
			local coals = S.part({ size = Vector3.new(3.6, 0.5, 2.6), cf = S.face(o + UP * 1.1, dir), color = fire, neon = true, life = 7 })
			local legs = S.part({ size = Vector3.new(0.4, 1.4, 0.4), cf = CFrame.new(o + UP * 0.7), color = IRON, life = 7 })
			local blade = S.part({ size = Vector3.new(1.6, 0.15, 1.8), color = STEEL, mat = "Metal", life = 7 })
			local handle = S.part({ size = Vector3.new(0.3, 0.3, 2.6), color = Color3.fromRGB(40, 30, 25), life = 7 })
			local flip = 0 -- angolo della spatola (0 = pronta, 1 = lancio)
			S.say(grill, "SFRIIIIGG...", fire, 1)
			S.warn(o, 3.5, 0.6, fire)
			local burnt = {}
			S.loop(function(dt, t)
				if not (S.alive(rec) and grill.Parent) then
					return false
				end
				local base = S.face(o + UP * 3 + dir * 0.5, dir) * CFrame.Angles(math.rad(-70 * flip), 0, 0)
				blade.CFrame = base
				handle.CFrame = base * CFrame.new(0, 0, 2)
				coals.Transparency = 0.15 + 0.15 * math.sin(t * 9)
				-- la griglia scotta: chi ci sta vicino si brucia (una volta ogni secondo)
				if t > 0.6 then
					local list = S.targets(u.team, o, 3.5)
					for i = 1, #list do
						local v = list[i].u
						if (burnt[v] or 0) < G.now() then
							burnt[v] = G.now() + 1
							S.hitOne(u, v, 2 * k, { knock = 20, burn = 1, bag = rec })
						end
					end
				end
				return true
			end, 7)
			local function toss(i)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local big = (i == 3)
				local e = S.enemy(u, 40)
				local at = e and S.ground(G.pos(e)) or S.ground(o + dir * (8 + i * 3))
				local R = big and 5 or 3.2
				local sz = big and 2.4 or 1.4
				S.anim(0.15, function(a)
					flip = a
				end, function()
					S.anim(0.3, function(a)
						flip = 1 - a
					end)
				end)
				S.show("label", o + UP * 5, { tx = big and "DOPPIA!" or "GIRA!", c = fire, size = big and 1.2 or 0.8 })
				S.warn(at, R, 0.8, fire)
				local patty = S.part({ shape = "Cylinder", size = Vector3.new(sz * 0.4, sz, sz), color = MEAT, mat = "Slate", life = 1.6 })
				S.fly(patty, o + UP * 3.4, at + UP * 0.4, 0.8, 9, function()
					S.show("label", at + UP * 3, { tx = "SPLAT!", c = fire })
					S.fx("blast", { pos = at, r = R, c = fire })
					S.hit(u, at, R, (big and 7 or 4) * k, { knock = 28, up = 10, burn = 2, fx = item.fx, bag = rec })
					S.fade(patty, 0.4)
				end, 3)
			end
			S.seq({
				{ 0.5, function() toss(1) end },
				{ 1.5, function() toss(2) end },
				{ 2.6, function() toss(3) end },
				{ 6.3, function()
					S.fx("poof", { pos = o + UP * 2, r = 3, c = Color3.fromRGB(90, 90, 90) })
					S.remove(grill)
					S.remove(coals)
					S.remove(legs)
					S.remove(blade)
					S.remove(handle)
				end },
			})
		end,
	}
end
