-- LETTORE DI CODICI A BARRE (stella P, beam): il raggio rosso normale resta. Al primo colpo e poi ogni
-- secondo un ventaglio di linee laser rosse passa avanti e indietro sul nemico (il cerchio e' l'avviso),
-- "BIP!", e sopra di lui compare cosa ha letto: "ARTICOLO: CALZINO SPAIATO" (o una pantofola gigante,
-- un'anatra di gomma...). Poi sotto di lui si stampa un codice a barre gigante, "ETICHETTATO!", e il lettore
-- riprova: "BIP... BIP... ERRORE!". Il "BIIIIIP!" finale e' un'onda che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 25)
	local ITEMS = { "CALZINO SPAIATO", "PANTOFOLA GIGANTE", "ANATRA DI GOMMA", "SPAGHETTO LUNGHISSIMO", "PIGIAMA A POIS", "CAVOLFIORE PARLANTE" }
	local BARS = { 0.5, 0.2, 0.35, 0.15, 0.5, 0.25, 0.4 }

	local function scan(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.bipT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or RED
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local rays = {}
		for i = 1, 3 do
			rays[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = cR, neon = true, life = L })
		end
		local st = { on = true, sweep = 0 }
		S.loop(function(dt, t)
			if not (rays[1].Parent and u.alive and u.root) then
				return false
			end
			local H = u.root.Position + d * 1.5 + UP * 0.5
			for i = 1, 3 do
				local r = rays[i]
				if st.on then
					local tip = P + side * math.sin(t * 9 + i * 0.4) * 2.2 + UP * (0.8 + i * 1.1)
					local len = (tip - H).Magnitude
					r.Transparency = 0
					r.Size = Vector3.new(0.08, 0.08, len)
					r.CFrame = CFrame.lookAt((H + tip) / 2, tip)
				else
					r.Transparency = 1
				end
			end
			return true
		end, L)
		S.say(u.model, "BIP?", cR, 0.5)
		S.warn(P, 3, 0.8, cR)
		local tag = {}
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				st.on = false
				S.show("label", P + UP * 5.5, { tx = "BIP!", c = cR, size = 1 })
				S.show("label", P + UP * 8, { tx = "ARTICOLO: " .. ITEMS[math.random(1, #ITEMS)], c = WHITE, size = 0.8 })
				S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.5, bag = bag })
				S.warn(P, 3, 0.6, WHITE)
				-- l'etichetta col codice a barre cala dall'alto
				tag[1] = S.part({ size = Vector3.new(4.4, 0.1, 3), color = WHITE, life = L })
				local x = -1.9
				for i = 1, #BARS do
					tag[i + 1] = S.part({ size = Vector3.new(BARS[i], 0.12, 2.4), color = BLACK, life = L })
					tag[i + 1]:SetAttribute("x", x + BARS[i] / 2)
					x = x + BARS[i] + 0.12
				end
				local F = S.face(P, d)
				S.anim(0.6, function(a)
					local y = 0.08 + 9 * (1 - a * a)
					local B = F * CFrame.new(0, y, 0) * CFrame.Angles(0, (1 - a) * 6, 0)
					tag[1].CFrame = B
					for i = 2, #tag do
						tag[i].CFrame = B * CFrame.new(tag[i]:GetAttribute("x") or 0, 0.02, 0)
					end
				end)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ETICHETTATO!", c = WHITE, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 4 * k, { knock = 3, slow = 1.5, bag = bag })
			end },
			{ 1.7, function()
				st.on = true
				S.say(P + UP * 6, "BIP... BIP... ERRORE!", cR, 0.8)
				S.warn(P, 4.5, 0.8, cR)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				st.on = false
				S.show("label", P + UP * 7, { tx = "BIIIIIP!", c = cR, size = 1.3 })
				S.show("ring", P + UP * 2, { c = cR, r = 5 })
				S.hit(u, P, 4.5, 8 * k, { knock = 24, up = 6, bag = bag })
				for i = 1, #tag do
					S.fade(tag[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.bipT or 0) then
				return
			end
			scan(ps, item, w)
		end,
	}
end
