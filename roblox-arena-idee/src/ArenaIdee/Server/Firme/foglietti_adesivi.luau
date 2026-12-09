-- FOGLIETTI ADESIVI (stella R, shoot): la raffica di promemoria appiccicati in faccia resta. Al primo tiro e poi
-- ogni quattro un foglietto giallo svolazza fino al nemico e gli si attacca sulla FRONTE, "STIK!", con scritto
-- un avviso gentile: "ATTENTO: BLOCCHETTO IN ARRIVO!". Lo leggono tutti tranne lui, che ce l'ha in fronte!
-- Infatti dal cielo scende un BLOCCHETTO di foglietti gigante (il cerchio e' l'avviso) e gli si spiaccica sopra,
-- "TONF!". Poi i foglietti si staccano a ventaglio uno dopo l'altro, "FRRRT!": "TE L'AVEVO SCRITTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 235, 90)
	local PADS = { Color3.fromRGB(255, 235, 90), Color3.fromRGB(255, 150, 190), Color3.fromRGB(140, 220, 255), Color3.fromRGB(170, 240, 140) }

	local function memo(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.memoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local c = G.fxColor(item.fx, cY)
		local L = 3
		local note = S.part({ size = Vector3.new(1.3, 1.3, 0.08), color = cY, life = L })
		local st = { stuck = false, from = G.pos(u) + UP * 2, a = 0 }
		S.loop(function(dt, t)
			if not note.Parent then
				return false
			end
			local head = G.pos(e) + UP * 1.6
			local look = G.flatDir(head, G.pos(u))
			if st.stuck then
				local p = head + look * 0.9
				note.CFrame = CFrame.lookAt(p, p + look) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.1)
			else
				local p = st.from:Lerp(head + look * 0.9, st.a) + UP * math.sin(st.a * math.pi) * 2
				note.CFrame = CFrame.lookAt(p, p + look) * CFrame.Angles(0, 0, math.sin(t * 15) * 0.6)
			end
			return u.alive and e.alive
		end, L)
		S.anim(0.4, function(a)
			st.a = a
		end, function()
			st.stuck = true
			S.show("label", G.pos(e) + UP * 4, { tx = "STIK!", c = cY, size = 0.8 })
		end)
		G.after(0.45, function()
			S.say(note, "ATTENTO: BLOCCHETTO IN ARRIVO!", cY, 1.3)
		end, "foglietti scritta")
		G.after(1.0, function()
			if not (u.alive and e.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 3.5, 0.8, c)
			local pads = {}
			for i = 1, 4 do
				pads[i] = S.part({ size = Vector3.new(4.2, 0.45, 4.2), color = PADS[i], life = 2.5 })
			end
			S.anim(0.8, function(a)
				local y = 16 * (1 - a * a)
				for i = 1, 4 do
					pads[i].CFrame = CFrame.new(P + UP * (y + 0.25 + (i - 1) * 0.47)) * CFrame.Angles(0, i * 0.05, 0)
				end
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONF!", c = PADS[2], size = 1.2 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(u, P, 3.5, 7 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
				S.warn(P, 3.5, 0.6, c)
			end)
			G.after(1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRRRT!", c = PADS[3], size = 1 })
				for i = 4, 1, -1 do
					local ang = i * 1.6
					local to = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7 + UP * (6 + i)
					G.after((4 - i) * 0.06, function()
						if pads[i].Parent then
							S.fly(pads[i], pads[i].Position, to, 0.4, 2, function()
								S.fade(pads[i], 0.3)
							end, 1)
						end
					end, "foglietti ventaglio")
				end
				S.hit(u, P, 3.5, 3 * k, { knock = 10, up = 14, fx = item.fx, bag = bag })
				S.say(P + UP * 7, "TE L'AVEVO SCRITTO!", cY, 0.8)
				S.fade(note, 0.3)
			end, "foglietti stacco")
		end, "foglietti blocchetto")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.memoT or 0) then
				return
			end
			G.after(0.1, function()
				memo(ps, item, w)
			end, "foglietti_adesivi")
		end,
	}
end
