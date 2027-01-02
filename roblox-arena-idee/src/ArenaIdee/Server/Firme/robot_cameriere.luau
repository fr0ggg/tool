-- ROBOT CAMERIERE (stella G, evocazione): il robot serve i suoi piatti volanti come sempre. A turno si
-- ferma, sopra la testa gli compare il menu olografico ("ORDINE PRONTO!") e fa scivolare per terra un
-- piatto con la campana d'argento fino ai piedi del nemico (cerchio arancione: l'avviso). Si inchina,
-- "BUON APPETITO!", alza la campana... ed esce il PIATTO PICCANTISSIMO: una vampata di fuoco che brucia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local HOT = Color3.fromRGB(255, 110, 30)

	local function serve(me, target, rec)
		local model = me.model
		if not (model and model.Parent and S.alive(rec) and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local fxc = G.fxColor(item.fx, HOT)
		S.hold(me, 1.8)
		local from = S.ground(me.pos)
		local at = S.ground(G.pos(target))
		S.show("holo", model, { tx = "MENU", c = Color3.fromRGB(120, 220, 255), dur = 1.2 })
		S.say(model, "ORDINE PRONTO!", SILVER, 0.8)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.2)
		S.warn(at, 4, 0.9, fxc)
		local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.6, 2.6), cf = CFrame.new(from + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.new(1, 1, 1), life = 2.6 })
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local dome = S.lid(plate, { size = Vector3.new(1.2, 2, 2), pos = Vector3.new(0.75, 0, 0), hinge = Vector3.new(0, 1, 0), color = SILVER, mat = "Metal", axis = "z" })
		-- il piatto scivola veloce fino al nemico (girando su se stesso)
		S.anim(0.6, function(a)
			if plate.Parent then
				local p = from:Lerp(at, S.ease.out(a)) + UP * 0.3
				plate.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 8, 0) * flat
			end
		end)
		S.seq({
			{ 0.6, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.25)
				end
			end },
			{ 0.75, function()
				if S.alive(rec) then
					S.say(at + UP * 5, "BUON APPETITO!", SILVER, 0.7)
				end
			end },
			{ 0.95, function()
				if not (S.alive(rec) and plate.Parent) then
					return
				end
				dome:open(0.25, 120)
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
				S.fx("blast", { c = HOT, pos = at, r = 4 })
				S.fx("cone", { c = HOT, dir = UP, from = at, range = 8 })
				S.show("smoke", at + UP * 2, { c = Color3.fromRGB(255, 80, 40), n = 6 })
				S.show("label", at + UP * 6, { tx = "PICCANTISSIMO!", c = HOT, size = 1.1 })
				local _, list = S.hit(me, at, 4, 9 * k, { knock = 15, up = 18, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "burn", 2, 1, me)
				end
			end },
			{ 1.8, function()
				if dome.part and dome.part.Parent then
					S.fade(dome.part, 0.4)
				end
				if plate.Parent then
					S.fade(plate, 0.4)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 1.8,
				fn = function(me, target)
					return serve(me, target, rec)
				end,
			}
		end,
	}
end
