-- LEPRECAUNO (stella D): il folletto combatte e lascia monete come sempre. Ogni tanto si ferma, alza il
-- braccio e fa spuntare un arcobaleno: in fondo, proprio sotto il nemico, compare una pentola piena
-- d'oro che luccica col coperchio aperto ("ORO GRATIS!") e un cerchio dorato attorno (l'avviso).
-- Il coperchio si chiude di scatto "CLANG!", la pentola salta e rimbalza via chi ci stava accanto.
-- Il folletto se la riprende saltellando: "MIO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 40)
	local POT = Color3.fromRGB(35, 35, 40)
	local GREEN = Color3.fromRGB(40, 160, 70)

	local function trick(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		S.hold(me, 2.4)
		local land = S.ground(G.pos(target))
		me.facing = G.flatDir(me.pos, land)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.25)
		S.say(model, "GUARDA LA'!", GREEN, 0.9)
		S.show("rainbow", (G.pos(me) + land) / 2, { r = math.max(4, (land - me.pos).Magnitude / 2), dur = 2 })
		-- la pentola con l'oro
		local pot = S.prop("container", "cauldron", { POT, GOLD }, 2.2)
		S.place(pot, CFrame.new(land))
		local h = S.height(pot)
		local lid = S.lid(pot, { size = Vector3.new(2.6, 0.3, 2.6), pos = Vector3.new(0, h, 0), color = POT })
		lid:open(0.25, 115)
		local coins = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2
			coins[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.8, 0.8), color = GOLD, neon = true, cf = CFrame.new(land + Vector3.new(math.cos(ang) * 0.5, h + 0.2 + i * 0.12, math.sin(ang) * 0.5)) * CFrame.Angles(0.3 * i, 0, math.pi / 2), life = 1 })
		end
		S.say(pot, "ORO GRATIS!", GOLD, 0.9)
		S.show("sparkle", land + UP * h, { c = GOLD, n = 10 })
		S.warn(land, 4, 0.9, GOLD)
		S.seq({
			{ 0.9, function()
				if not pot.Parent then
					return
				end
				lid:close(0.08)
				S.show("label", land + UP * (h + 2), { tx = "CLANG!", c = GOLD })
				if me.alive and S.alive(rec) then
					S.hit(me, land, 4, 10 * k, { knock = 55, fx = item.fx, bag = rec })
				end
				-- la pentola salta
				S.anim(0.5, function(a)
					if pot.Parent then
						S.place(pot, CFrame.new(land + UP * (3 * math.sin(a * math.pi))) * CFrame.Angles(0, a * 6, 0))
					end
				end)
				S.fx("coins", { pos = land })
			end },
			{ 1.5, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.25)
					S.say(model, "MIO!", GOLD, 0.8)
				end
				if pot.Parent then
					S.fly(pot, land, me.alive and me.pos or land, 0.5, 4, function()
						S.remove(pot)
					end)
				end
			end },
		})
		S.remove(pot, 2.6)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 1.5,
				fn = function(me, target, dist)
					return trick(me, target, rec)
				end,
			}
		end,
	}
end
