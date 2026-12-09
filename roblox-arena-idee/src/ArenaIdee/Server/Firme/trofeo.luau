-- TROFEO (stella D, potere): diventi enorme come col potere normale e alzi il trofeo sopra la testa: parte
-- l'applauso ("CLAP CLAP!") e piovono coriandoli d'oro che ti curano. Poi lanci il trofeo girando:
-- dove cadra' si accende il cerchio, chi viene colpito resta immobile in posa e sopra di lui
-- compare la scritta "SECONDO POSTO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SILVER = Color3.fromRGB(200, 205, 215)

	local function champion(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
		local cup = S.model(item, { height = 2.5 * math.clamp(item.size or 1, 0.8, 1.6) })
		S.remove(cup, 4)
		local st = { held = true, y = 0 }
		-- 1) il trofeo alzato sopra la testa, sale e scende al ritmo dell'applauso
		S.loop(function(dt, t)
			if not (st.held and cup.Parent and u.alive and u.root) then
				return false
			end
			local top = u.root.Position + UP * ((u.height or 5) * 0.9 + 2 + math.abs(math.sin(t * 6)) * 0.8)
			S.place(cup, CFrame.new(top) * CFrame.Angles(0, t * 3, 0))
			return true
		end, 2)
		S.say(u.model, "CAMPIONE!", gold, 1)
		S.show("confetti", u, { c = gold, c2 = Color3.fromRGB(255, 250, 200), n = 30 })
		S.show("sparkle", u, { c = gold, n = 12 })
		for i = 1, 3 do
			G.after(i * 0.35, function()
				if u.alive then
					S.show("label", G.pos(u) + UP * (6 + i) + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3)), { tx = "CLAP CLAP!", c = gold, size = 0.8 })
					local hp, max = G.getHp(u)
					if hp < max then
						G.heal(u, 5 * math.clamp(k, 0.8, 1.6), u)
					end
				end
			end, "trofeo")
		end
		-- 2) il lancio: mira bloccata sul nemico, cerchio d'avviso 0,8 s mentre il trofeo vola
		G.after(1.4, function()
			st.held = false
			if not (u.alive and u.root and cup.Parent) then
				S.remove(cup)
				return
			end
			local t = S.enemy(u, 40)
			local land = t and S.ground(G.pos(t)) or S.front(u, 16, ps.aim)
			local from = S.cf(cup).Position
			S.warn(land, 3.5, 0.8, gold)
			S.say(u.model, "TIENI!", gold, 0.6)
			S.fly(cup, from, land + UP * 1.2, 0.8, 8, function()
				S.fx("thud", { pos = land, r = 3 })
				S.show("ring", land, { c = gold, r = 6 })
				if u.alive then
					local _, list = S.hit(u, land, 3.5, 9 * k, { knock = 0, fx = item.fx, bag = bag })
					for j = 1, #(list or {}) do
						local o = list[j].u
						S.status(o, "stun", 1.6, 1, u)
						if o.model then
							S.say(o.model, "SECONDO POSTO", SILVER, 1.8)
						end
						S.show("spot", o, { c = SILVER, dur = 1.6 })
					end
				end
				G.after(0.9, function()
					if cup.Parent then
						S.fade(cup, 0.4)
					end
				end, "trofeo")
			end, 2)
		end, "trofeo")
	end

	return {
		onUse = function(ps, item)
			champion(ps, item)
		end,
	}
end
