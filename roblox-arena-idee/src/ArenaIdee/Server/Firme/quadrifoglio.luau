-- QUADRIFOGLIO (stella E, potere): la corsa fortunata normale resta. In piu' ti spunta un quadrifoglio sul
-- cappello che gira piano. La foglia piu' fortunata si stacca subito e plana sul nemico piu' vicino (mirino
-- verde a terra): "FORTUNA!". Le altre tre restano: ogni colpo che ti arriva lo "schiva" una foglia, che
-- cade con un "ding!" e ti ridà la vita persa. Quando cade l'ultima: "CHE FORTUNA!" e una corsetta veloce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 200, 80)
	local LIFE = 7

	local function lucky(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local leaves, on = {}, {}
		for i = 1, 4 do
			leaves[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = i == 4 and Color3.fromRGB(255, 220, 90) or c, life = LIFE + 1 })
			on[i] = true
		end
		local stem = S.part({ size = Vector3.new(0.15, 0.8, 0.15), color = c, life = LIFE + 1 })
		local charges = 3
		local last = G.getHp(u)
		local function drop(i, txt)
			on[i] = false
			local p = leaves[i].Position
			S.show("label", p + UP, { tx = txt, c = c, size = 0.8 })
			S.fly(leaves[i], p, S.ground(p + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))), 0.7, 2, function()
				S.fade(leaves[i], 0.4)
			end, 2)
		end
		S.show("sparkle", u, { c = c, n = 10 })
		S.say(u.model, "QUATTRO FOGLIE!", c, 0.8)
		S.loop(function(dt, tt)
			if tt > LIFE or not (u.alive and u.root) or charges <= 0 then
				for i = 1, 4 do
					if on[i] then
						S.fade(leaves[i], 0.4)
					end
				end
				S.remove(stem)
				if charges <= 0 and u.alive then
					S.show("rainbow", u, { c = c })
					S.show("label", G.pos(u) + UP * 5, { tx = "CHE FORTUNA!", c = c })
					G.buff(u, "speed", 1.7, 4)
				end
				return false
			end
			local top = G.pos(u) + UP * 3.4
			stem.CFrame = CFrame.new(top)
			for i = 1, 4 do
				if on[i] then
					local a = tt * 1.5 + i * math.pi / 2
					leaves[i].CFrame = CFrame.new(top + Vector3.new(math.cos(a) * 0.5, 0.5, math.sin(a) * 0.5)) * CFrame.Angles(0, -a, 0.3) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			-- una foglia "schiva" il colpo: ridà la vita appena persa (al massimo 25)
			local hp = G.getHp(u)
			if hp < last - 0.5 then
				for i = 1, 3 do
					if on[i] then
						G.heal(u, math.min(25, last - hp), u)
						charges = charges - 1
						drop(i, "ding!")
						break
					end
				end
				hp = G.getHp(u)
			end
			last = hp
			return true
		end, LIFE + 0.5)
		-- la foglia fortunata plana sul nemico (mira bloccata col mirino)
		G.after(0.4, function()
			if not (u.alive and on[4]) then
				return
			end
			local t = S.enemy(u, 40)
			if not t then
				drop(4, "ding!")
				return
			end
			on[4] = false
			local at = S.ground(G.pos(t))
			S.warn(at, 3.5, 0.65, c)
			local leaf = leaves[4]
			S.fly(leaf, leaf.Position, at + UP * 1.5, 0.65, 5, function()
				S.fade(leaf, 0.3)
				if not u.alive then
					return
				end
				S.show("label", at + UP * 4, { tx = "FORTUNA!", c = Color3.fromRGB(255, 220, 90) })
				S.show("sparkle", at + UP, { c = c, n = 14 })
				S.hit(u, at, 3.5, 7 * k, { knock = 35, up = 12, fx = item.fx, bag = bag })
			end, 4)
		end, "quadrifoglio")
	end

	return {
		route = "power",
		onUse = function(ps, item)
			lucky(ps, item)
		end,
	}
end
