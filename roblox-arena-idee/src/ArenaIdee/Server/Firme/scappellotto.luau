-- SCAPPELLOTTO (stella F, arma): gli scappellotti normali restano. Al primo colpo e poi ogni 6 sopra la
-- testa del nemico spunta una nuvoletta con una mano rosa che si sgranchisce le dita (avviso, "EHM...").
-- Poi giu' tre scappellotti da tre lati diversi, che lo fanno girare come una trottola fra le stelline
-- ("SCIAFF!"), e l'ultimo, dall'alto, gli schiaccia la testa: per un attimo diventa piccolo piccolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(250, 250, 255)
	local PINK = Color3.fromRGB(255, 160, 170)
	local STAR = Color3.fromRGB(255, 230, 80)

	local function smack(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 22)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local hand = S.prop("glove", "hand", { item.colors[1] or PINK, item.colors[2] or PINK }, 1.6)
		S.remove(hand, 2.6)
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 1.6), color = CLOUD, life = 2.6 })
		end
		-- la mano: angolo attorno alla testa e quanto e' lontana
		local ang, out, lift = 0, 2.5, 2.5
		S.loop(function(dt, t)
			if t > 2.4 or not (hand.Parent and e.alive) then
				S.remove(hand)
				for i = 1, 3 do
					S.remove(puffs[i])
				end
				return false
			end
			local head = G.pos(e) + UP * 2.5
			for i = 1, 3 do
				puffs[i].CFrame = CFrame.new(head + UP * 3.5 + Vector3.new((i - 2) * 1.1, math.sin(t * 3 + i) * 0.15, 0))
			end
			local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * out
			local hp = head + off + UP * lift
			S.place(hand, CFrame.lookAt(hp, head) * CFrame.Angles(0, 0, math.sin(t * 14) * 0.2))
			return true
		end, 2.5)
		S.warn(S.ground(G.pos(e)), 3, 0.6, c)
		S.say(hand, "EHM...", c, 0.6)
		local sides = { 0, math.pi * 0.66, math.pi * 1.33 }
		for i = 1, 3 do
			G.after(0.6 + (i - 1) * 0.3, function()
				if not (u.alive and e.alive) then
					return
				end
				-- carica di lato e colpisce
				S.anim(0.12, function(a)
					ang = sides[i] + (1 - a) * 0.8
					out = 2.5 - a * 1.3
					lift = 1 - a
				end)
				G.after(0.12, function()
					if u.alive and e.alive then
						S.show("label", G.pos(e) + UP * 5, { tx = "SCIAFF!", c = c, size = 0.8 + i * 0.1 })
						S.show("glyphs", e, { tx = "*", c = STAR, n = 5 })
						S.hitOne(u, e, 3 * k, { knock = 8, fx = item.fx, bag = w })
					end
				end, "scappellotto sciaff")
			end, "scappellotto lato")
		end
		-- l'ultimo dall'alto: schiaccia
		G.after(1.6, function()
			if not (u.alive and e.alive) then
				return
			end
			S.anim(0.25, function(a)
				out = 0.5
				lift = 1 + 3 * a
			end, function()
				S.anim(0.1, function(a)
					lift = 4 - 4 * a
				end, function()
					if not (u.alive and e.alive) then
						return
					end
					S.show("label", G.pos(e) + UP * 5, { tx = "SCOPPOLA!", c = STAR, size = 1.3 })
					S.fx("thud", { pos = S.ground(G.pos(e)), r = 3 })
					S.hitOne(u, e, 6 * k, { knock = 0, fx = item.fx, bag = w })
					S.status(e, "confuse", 1.5, 1, u)
					S.status(e, "shrink", 2, 1, u)
				end)
			end)
		end, "scappellotto scoppola")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			smack(ps, item, w)
		end,
	}
end
