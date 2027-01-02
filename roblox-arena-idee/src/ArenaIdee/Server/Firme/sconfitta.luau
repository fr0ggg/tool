-- SCONFITTA (stella G, aura): la nuvola della sconfitta rallenta come sempre. In piu' sopra di te spunta
-- una tromba grigia e mogia che suona la musichetta di chi ha perso: "UA... UA... UA...". Ogni nota cade
-- come un peso grigio sul nemico piu' vicino (un cerchio per nota, sempre piu' largo) e lo appesantisce.
-- All'ultima, lunghissima "UAAAAAH" la tromba si affloscia e dal cielo cade una bandiera bianca enorme
-- piantata dove sta il nemico (cerchio d'avviso): "ARRENDITI!" e resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(140, 140, 150)
	local INK = Color3.fromRGB(35, 35, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function sad(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREY)
		-- la tromba sopra la testa: canna + campana, si affloscia nota dopo nota
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.35, 0.35), color = c, mat = "Metal", life = 3.4 })
		local bell = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = c, mat = "Metal", life = 3.4 })
		local droop = 0
		S.loop(function()
			if not (u.alive and u.root and tube.Parent) then
				S.remove(tube)
				S.remove(bell)
				return false
			end
			local cf = u.root.CFrame * CFrame.new(0, 4.2, 0) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -droop)
			tube.CFrame = cf
			bell.CFrame = cf * CFrame.new(1.3, 0, 0)
			return true
		end, 3.4)
		local function bellPos()
			return bell.Parent and bell.Position or (G.pos(u) + UP * 4)
		end
		-- tre note pesanti
		for n = 1, 3 do
			local spot
			G.after(0.1 + (n - 1) * 0.55, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				if not e then
					return
				end
				spot = S.ground(G.pos(e))
				S.warn(spot, 2.5 + n * 0.6, 0.6, c)
				S.say(bellPos(), "UA...", INK, 0.5)
				droop = droop + 0.15
				local note = S.part({ shape = "Ball", size = Vector3.new(1.2, 1, 1.2), color = INK, life = 1 })
				S.fly(note, bellPos(), spot + UP * 0.5, 0.6, 5)
			end, "sconfitta nota")
			G.after(0.7 + (n - 1) * 0.55, function()
				if not (spot and u.alive) then
					return
				end
				S.fx("thud", { pos = spot, r = 2.5 + n * 0.6 })
				S.hit(u, spot, 2.5 + n * 0.6, 3 * k, { knock = 5, slow = 1.5, fx = item.fx, bag = bag })
			end, "sconfitta peso")
		end
		-- la nota lunga e la bandiera bianca
		local final
		G.after(1.9, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				return
			end
			final = S.ground(G.pos(e))
			S.say(bellPos(), "UAAAAAH...", INK, 1)
			S.anim(0.7, function(a)
				droop = 0.45 + 0.9 * a
			end)
			S.warn(final, 4.5, 0.7, WHITE)
			local pole = S.part({ size = Vector3.new(0.4, 9, 0.4), color = Color3.fromRGB(150, 110, 70), mat = "Wood", life = 3 })
			local cloth = S.part({ size = Vector3.new(0.15, 3, 4.5), color = WHITE, mat = "Fabric", life = 3 })
			S.anim(0.7, function(a)
				if pole.Parent then
					local p = final + UP * (4.5 + 40 * (1 - a * a))
					pole.CFrame = CFrame.new(p)
					cloth.CFrame = CFrame.new(p + UP * 3 + Vector3.new(0, 0, 2.3)) * CFrame.Angles(math.sin(a * 20) * 0.1, 0, 0)
				end
			end, function()
				G.after(1, function()
					S.fade(pole, 0.4)
					S.fade(cloth, 0.4)
				end, "sconfitta via")
			end)
		end, "sconfitta bandiera")
		G.after(2.6, function()
			if not (final and u.alive) then
				return
			end
			S.show("label", final + UP * 10, { tx = "ARRENDITI!", c = WHITE, size = 1.3 })
			S.shake(final, 0.8)
			S.hit(u, final, 4.5, 7 * k, { knock = 20, stun = 1, fx = item.fx, bag = bag })
		end, "sconfitta stordisce")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sad(ps, item)
		end,
	}
end
