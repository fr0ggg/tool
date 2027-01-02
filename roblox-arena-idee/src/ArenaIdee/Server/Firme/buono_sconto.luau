-- BUONO SCONTO (stella G, potenziamento): l'armatura "a meta' prezzo" resta. In piu' sopra la tua testa
-- compare un buono giallo e un paio di forbici lo ritagliano lungo la linea tratteggiata: "TAGLIA QUI!".
-- Per un secondo e mezzo ogni colpo che prendi fa uscire un "-50%" e il buono si segna il risparmio. Poi il buono
-- vola sul nemico piu' vicino (cerchio d'avviso) e gli presenta il conto: "RIMBORSO!", piu' hai risparmiato
-- piu' fa male, con una pioggia di monete.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local RED = Color3.fromRGB(220, 40, 40)
	local STEEL = Color3.fromRGB(190, 195, 205)

	local function coupon(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local cy = item.colors[1] or YELLOW
		local cr = item.colors[2] or RED
		local c = G.fxColor(item.fx, cr)
		local bag = { item = item }
		local card = S.part({ size = Vector3.new(3.4, 1.8, 0.15), color = cy, life = 3.6 })
		local stripe = S.part({ size = Vector3.new(0.9, 1.4, 0.18), color = cr, neon = true, life = 3.6 })
		local blades = {}
		for i = 1, 2 do
			blades[i] = S.part({ size = Vector3.new(1.6, 0.2, 0.1), color = STEEL, mat = "Metal", life = 1 })
		end
		local st = { saved = 0, flying = false }
		S.loop(function(dt, t)
			if st.flying or not (u.alive and u.root and card.Parent) then
				return false
			end
			local cf = CFrame.new(u.root.Position + UP * (4.5 + math.sin(t * 4) * 0.2)) * (u.root.CFrame - u.root.CFrame.Position)
			card.CFrame = cf
			stripe.CFrame = cf * CFrame.new(1, 0, 0)
			if blades[1].Parent then
				-- le forbici scorrono lungo il tratteggio e fanno "zac zac"
				local x = -1.7 + math.min(1, t / 0.8) * 3.4
				local open = math.abs(math.sin(t * 18)) * 0.5
				blades[1].CFrame = cf * CFrame.new(x, -0.9, -0.15) * CFrame.Angles(0, 0, open)
				blades[2].CFrame = cf * CFrame.new(x, -0.9, -0.15) * CFrame.Angles(0, 0, -open)
			end
			return true
		end, 3)
		S.say(u.model, "TAGLIA QUI!", cr, 0.9)
		local stop = S.onHurt(u, function(amount)
			if type(amount) == "number" and amount > 0 then
				st.saved = st.saved + amount
				S.show("label", u, { tx = "-50%", c = cr, size = 0.6 })
				S.show("glyphs", u, { tx = "$", c = cy, n = 3, dur = 0.6 })
			end
		end, 1.5)
		local P
		S.seq({
			{ 1.2, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 4, 0.8, c)
				S.show("label", P + UP * 6, { tx = "RIMBORSO!", c = cy })
			end },
			{ 1.4, function()
				stop()
				if not (P and card.Parent and u.alive) then
					return
				end
				st.flying = true
				S.fly(card, card.Position, P + UP * 1.5, 0.55, 5, nil, 2)
				S.fly(stripe, stripe.Position, P + UP * 1.5, 0.55, 5, nil, 2)
			end },
			{ 2.0, function()
				if not (P and u.alive) then
					return
				end
				local bonus = math.min(10, st.saved * 0.5)
				S.fx("coins", { pos = P + UP * 2 })
				S.fx("pop", { c = cy, pos = P + UP, r = 4 })
				S.show("label", P + UP * 5, { tx = "PAGATO!", c = cr, size = 1 + bonus / 10 })
				S.hit(u, P, 4, 7 * k + bonus, { knock = 30, fx = item.fx, bag = bag })
				S.fade(card, 0.3)
				S.fade(stripe, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			coupon(ps, item)
		end,
	}
end
