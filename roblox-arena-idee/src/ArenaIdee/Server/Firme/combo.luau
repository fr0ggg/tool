-- COMBO (stella E, arma da mischia): la raffica di pugni normale resta, ma sopra la tua testa c'e' un
-- contatore "x1, x2, x3..." che cresce a ogni raffica (con altrettante stelline che ti girano attorno) e
-- tra una raffica e l'altra non serve riprendere fiato. Se un altro giocatore ti colpisce, "AZZERATO!": si
-- riparte da zero. Arrivato a x5 senza essere colpito parte il colpo finale: un cerchio dorato sul nemico (l'avviso)
-- e poi un'esplosione di stelle che lo manda per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local HEAT = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 200, 80), Color3.fromRGB(255, 130, 50), Color3.fromRGB(255, 60, 60) }

	local function finale(u, item, w, aim)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local dir = S.dir(u, aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 7, 14)
		local spot = S.ground(foe and G.pos(foe) or (G.pos(u) + dir * 5))
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		S.say(u.model, "x5! COMBO!", c, 1)
		S.title(u, "COMBO x5!", c)
		S.warn(spot, 5, 0.6, c)
		S.show("glyphs", spot + UP * 3, { tx = "*", c = c, n = 5, mode = "orbit", dur = 0.6 })
		S.seq({ { 0.6, function()
			if not u.alive then
				return
			end
			S.show("firework", spot + UP * 3, { c = c, c2 = item.colors[1] })
			S.show("label", spot + UP * 5, { tx = "STELLE!", c = c, size = 1.3 })
			S.flash(spot + UP * 2, c, 6)
			-- sei stelle che schizzano fuori e svaniscono
			for i = 1, 6 do
				local ang = i / 6 * math.pi * 2
				local star = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 1 })
				local to = spot + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 6 + UP * 2
				S.fly(star, spot + UP * 2, to, 0.5, 3, function()
					S.fade(star, 0.3)
				end)
			end
			S.hit(u, spot, 5, 14 * k, { knock = 55, up = 25, fx = item.fx, bag = w })
		end } })
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.model) then
				return false
			end
			local st = w.cmb
			if not st then
				st = { n = 0, since = G.now() }
				w.cmb = st
			end
			-- colpito da un altro combattente da quando la serie e' iniziata: si riparte da zero
			-- (le creature evocate non contano: la serie si rompe solo nel duello)
			local by = u.lastAttacker
			if st.n > 0 and u.lastHit and u.lastHit > st.since and by and by.isFighter then
				st.n = 0
				S.say(u.model, "AZZERATO!", HEAT[5], 0.8)
				S.show("label", G.pos(u) + UP * 6, { tx = "x0", c = HEAT[5] })
			end
			if st.n == 0 then
				st.since = G.now()
			end
			st.n = st.n + 1
			if st.n >= 5 then
				st.n = 0
				finale(u, item, w, ps.aim)
				return true
			end
			-- senza respiro: la raffica dopo e' pronta prima
			item.ready = math.min(item.ready or 0, G.now() + 0.55)
			S.say(u.model, "x" .. st.n, HEAT[st.n], 0.9)
			S.show("glyphs", u, { tx = "*", c = HEAT[st.n], n = st.n, mode = "orbit", dur = 0.8 })
			return false
		end,
	}
end
