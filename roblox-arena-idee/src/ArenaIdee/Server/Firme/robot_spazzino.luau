-- ROBOT SPAZZINO (stella L, summon): il robot compattatore raccoglie i nemici come spazzatura, come sempre.
-- Ogni tanto pero' prova a fare la differenziata: un raggio rosso SCANSIONA il nemico dalla testa ai piedi
-- e sopra di lui scorrono le scritte "CARTA?", "PLASTICA?", "VETRO?"... "???". Il robot va in tilt:
-- "ERRORE! TROPPO PIENO!", gli salta il coperchio in testa e trema tutto (il cerchio e' l'avviso). Poi
-- "BLEAH!": erutta come un vulcano lattine, cartacce e scatolette che piovono sul nemico. "AH... MEGLIO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 90, 50)
	local YELLOW = Color3.fromRGB(250, 205, 40)
	local LASER = Color3.fromRGB(255, 40, 40)
	local WORDS = { "CARTA?", "PLASTICA?", "VETRO?", "???" }
	local JUNK = {
		{ shape = "Cylinder", size = Vector3.new(1.2, 0.8, 0.8), color = Color3.fromRGB(200, 60, 60), mat = "Metal" },
		{ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = Color3.fromRGB(235, 235, 225) },
		{ size = Vector3.new(1.4, 1, 1.2), color = Color3.fromRGB(190, 150, 100) },
		{ shape = "Cylinder", size = Vector3.new(1.2, 0.8, 0.8), color = Color3.fromRGB(70, 160, 230), mat = "Metal" },
		{ size = Vector3.new(0.6, 1.6, 0.6), color = Color3.fromRGB(80, 200, 120), mat = "Glass" },
	}

	local function scan(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[2] or YELLOW
		local cR = item.colors[1] or RUST
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(target))
		S.hold(me, 3)
		S.say(me.model, "SCANSIONE...", LASER, 0.8)
		local beam = S.part({ size = Vector3.new(4, 0.15, 4), color = LASER, neon = true, transp = 0.4, life = 1.1 })
		S.anim(0.9, function(a)
			local tp = target.alive and G.pos(target) or P
			beam.CFrame = CFrame.new(S.ground(tp) + UP * (6 - 5.8 * a))
		end)
		for i = 1, #WORDS do
			G.after(0.15 + (i - 1) * 0.25, function()
				if S.alive(rec) then
					S.show("label", P + UP * 6.5, { tx = WORDS[i], c = (i == 4) and LASER or c, size = 0.8 })
				end
			end, "spazzino scritta")
		end
		local lid
		G.after(1.0, function()
			if not (S.alive(rec) and me.alive and me.model) then
				return
			end
			P = S.ground(target.alive and G.pos(target) or P)
			S.say(me.model, "ERRORE! TROPPO PIENO!", LASER, 0.9)
			S.show("glitch", me.model, { c = LASER, dur = 0.6 })
			lid = S.lid(me.model, { size = Vector3.new(3, 0.4, 3), color = cR, mat = "Metal" })
			S.remove(lid.part, 2.2)
			lid:open(0.25, 130)
			S.warn(P, 4.5, 0.9, c)
		end, "spazzino errore")
		-- l'eruzione
		G.after(1.3, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local top = me.pos + UP * (S.height(me.model) + 1)
			S.show("smoke", top, { c = Color3.fromRGB(150, 160, 110), n = 5 })
			for i = 1, 8 do
				local j = JUNK[(i - 1) % #JUNK + 1]
				local a = i * 2.4
				local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * ((i <= 3) and 1 or 3.5)) + UP * 0.5
				local p = S.part({ shape = j.shape, size = j.size, color = j.color, mat = j.mat, life = 2.4, cf = CFrame.new(top) })
				S.fly(p, top, to, 0.55 + (i % 3) * 0.04, 9, function()
					S.fade(p, 0.9)
				end, 2)
			end
		end, "spazzino eruzione")
		G.after(1.9, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 7, { tx = "BLEAH!", c = c, size = 1.5 })
			S.fx("thud", { pos = P, r = 4 })
			S.shake(P, 1)
			S.hit(u, P, 4.5, 10 * k, { knock = 14, up = 14, stun = 0.7, fx = item.fx, bag = rec })
		end, "spazzino pioggia")
		G.after(2.5, function()
			if me.alive and me.model then
				S.say(me.model, "AH... MEGLIO", cY, 0.8)
			end
			if lid then
				lid:close(0.25)
			end
		end, "spazzino meglio")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 38,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return scan(me, t, rec)
				end,
			}
		end,
	}
end
