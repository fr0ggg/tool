-- CUPCAKE (stella E, potere): la cura normale resta. Dai un morso "GNAM!" e la glassa scoppia in una
-- pioggia di zuccherini colorati che ricade sul nemico vicino (cerchio rosa d'avviso) e lo punzecchia. Poi la
-- ciliegina ti spunta in testa: finche' c'e' recuperi vita piano piano. Ma se ti colpiscono forte la
-- ciliegina vola via ("PLOP!") e rotola per terra: chi la raccoglie per primo, amico o nemico, si cura
-- al posto tuo ("CHE BUONA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local CHERRY = Color3.fromRGB(220, 20, 40)

	local function treat(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		-- il morso: il cupcake davanti alla bocca si rimpicciolisce a scatti
		local cake = S.model(item, { height = 1.6 })
		S.remove(cake, 1)
		S.anim(0.6, function(a)
			if cake.Parent and u.root then
				S.place(cake, u.root.CFrame * CFrame.new(0, 1.2, -1.6))
			end
		end, function()
			S.remove(cake)
		end)
		S.say(u.model, "GNAM!", c, 0.7)
		-- gli zuccherini piovono sul nemico vicino (o attorno a te)
		local e = S.enemy(u, 22)
		local P = S.ground(e and G.pos(e) or G.pos(u))
		local r = (e and 5 or 7) * math.max(1, math.sqrt(item.size or 1))
		S.warn(P, r, 0.7, c)
		S.show("props", G.pos(u) + UP * 3, { c = c, c2 = Color3.fromRGB(120, 220, 255), n = 10, mode = "cyl" })
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 6, { tx = "|", c = c, n = 16, mode = "rain", dur = 0.8 })
			S.show("label", P + UP * 6, { tx = "ZUCCHERINI!", c = c })
			S.hit(u, P, r, 5 * k, { knock = 30, fx = item.fx, bag = bag })
		end, "zuccherini")
		-- la ciliegina in testa
		local cherry = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = CHERRY, mat = "Glass", life = 9 })
		local stem = S.part({ size = Vector3.new(0.12, 0.7, 0.12), color = Color3.fromRGB(80, 140, 50), life = 9 })
		local lastHp = G.getHp(u)
		local tick = 0
		local state = "head"
		local spot
		S.loop(function(dt, t)
			if not cherry.Parent or t > 8 then
				S.remove(cherry)
				S.remove(stem)
				return false
			end
			if state == "head" then
				if not (u.alive and u.root) then
					S.remove(cherry)
					return false
				end
				local top = u.root.Position + UP * (3.6 + math.sin(t * 5) * 0.1)
				cherry.CFrame = CFrame.new(top)
				stem.CFrame = CFrame.new(top + UP * 0.6) * CFrame.Angles(0, 0, 0.3)
				tick = tick + dt
				if tick >= 0.5 then
					tick = 0
					G.heal(u, 2, u)
				end
				local hp = G.getHp(u)
				if lastHp - hp >= 10 then
					-- colpo forte: la ciliegina vola via
					state = "fly"
					local a = math.random() * math.pi * 2
					spot = S.ground(top + Vector3.new(math.cos(a), 0, math.sin(a)) * 6)
					S.say(cherry, "PLOP!", CHERRY, 0.7)
					S.remove(stem)
					S.fly(cherry, top, spot + UP * 0.45, 0.6, 4, function()
						state = "ground"
						S.show("ring", spot, { c = CHERRY, r = 2.5 })
					end)
				end
				lastHp = hp
			elseif state == "ground" then
				-- chi la raccoglie per primo si cura
				for i = 1, #G.units do
					local o = G.units[i]
					if o.alive and o.isFighter and (G.pos(o) - spot).Magnitude < 4 then
						state = "taken"
						G.heal(o, 15, o)
						S.say(o.model, "CHE BUONA!", CHERRY, 0.9)
						S.show("sparkle", o, { c = CHERRY, n = 10 })
						S.remove(cherry)
						return false
					end
				end
			end
			return true
		end, 8.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			treat(ps, item)
		end,
	}
end
