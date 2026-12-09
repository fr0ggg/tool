-- CERA PER PAVIMENTI (stella N, trap): le pozze di cera dove si pattina restano. In piu' sul pavimento appena
-- incerato arriva la regola della casa: "METTI LE PATTINE!". Due grosse pattine di feltro scivolano sotto i
-- piedi del nemico (cerchio) e lo trascinano a lucidare: "ZIG!" a destra, "ZAG!" a sinistra, lasciando
-- strisce che brillano. Alla fine il pavimento e' cosi' lucido che riflette il sole: "BLING!", lo abbaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FELT = Color3.fromRGB(150, 90, 60)
	local SHINE = Color3.fromRGB(255, 245, 190)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(250, 235, 160)
			local c = G.fxColor(item.fx, SHINE)
			local e, P
			local pads = {}
			for i = 1, 2 do
				pads[i] = S.part({ size = Vector3.new(1.3, 0.35, 2.4), color = FELT, mat = "Fabric", transp = 1, life = 3.8 })
			end
			local st = { on = false, at = nil, side = Vector3.new(1, 0, 0) }
			S.loop(function()
				if not pads[1].Parent then
					return false
				end
				if st.on then
					if e and e.alive then
						st.at = S.ground(G.pos(e))
					end
					for i = 1, 2 do
						local s = (i == 1) and -0.7 or 0.7
						pads[i].Transparency = 0
						pads[i].CFrame = S.face(st.at + st.side * s + UP * 0.2, dir)
					end
				end
				return S.alive(rec)
			end, 3.8)
			-- le pattine arrivano: avviso
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				st.side = Vector3.new(-dir.Z, 0, dir.X)
				S.warn(P, 2.8, 0.6, FELT)
				S.say(P + UP * 6, "METTI LE PATTINE!", cW, 0.9)
				for i = 1, 2 do
					pads[i].Transparency = 0
					S.fly(pads[i], G.pos(u), P + UP * 0.2, 0.55, 3)
				end
			end, "cera pattine")
			G.after(0.8, function()
				if not (S.alive(rec) and u.alive and P) then
					return
				end
				st.at = P
				st.on = true
				local _, list = S.hit(u, P, 2.8, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.6)
				end
			end, "cera infila")
			-- ZIG e ZAG: ogni volta la corsia brilla prima della spinta
			for n = 1, 2 do
				local T
				local s = (n == 1) and 1 or -1
				G.after(0.7 + n * 0.5, function()
					if not (S.alive(rec) and u.alive and st.at) then
						return
					end
					T = st.at
					local to = T + st.side * s * 6
					local mid = (T + to) / 2
					S.part({ size = Vector3.new(6, 0.08, 2.2), color = c, neon = true, transp = 0.5, life = 0.6, cf = S.face(mid + UP * 0.08, dir) })
					S.warn(T, 2.4, 0.5, c)
				end, "cera corsia")
				G.after(1.2 + n * 0.5, function()
					if not (S.alive(rec) and u.alive and T) then
						return
					end
					S.show("label", T + UP * 5, { tx = (n == 1) and "ZIG!" or "ZAG!", c = cW, size = 1 })
					S.show("sparkle", T, { c = SHINE, n = 8 })
					S.hit(u, T - st.side * s * 2, 4, 3 * k, { knock = 35, fx = item.fx, bag = rec })
					S.part({ size = Vector3.new(6, 0.06, 1.6), color = SHINE, mat = "Glass", transp = 0.3, life = 2, cf = S.face(T + st.side * s * 3 + UP * 0.06, dir) })
				end, "cera spinta")
			end
			-- BLING: il riflesso abbaglia
			local Q
			G.after(2.35, function()
				if not (S.alive(rec) and u.alive and st.at) then
					return
				end
				Q = st.at
				S.warn(Q, 3.6, 0.6, SHINE)
				S.show("spot", Q, { c = SHINE, r = 3.6, dur = 0.8 })
				S.say(Q + UP * 6, "TROPPO LUCIDO...", SHINE, 0.6)
			end, "cera riflesso")
			G.after(2.95, function()
				if not (S.alive(rec) and u.alive and Q) then
					return
				end
				st.on = false
				S.show("label", Q + UP * 6, { tx = "BLING!", c = SHINE, size = 1.4 })
				S.flash(Q + UP * 2, SHINE, 6)
				S.show("flash", Q, { c = SHINE })
				S.hit(u, Q, 3.6, 7 * k, { knock = 10, stun = 1, fx = item.fx, bag = rec })
				for i = 1, 2 do
					S.fade(pads[i], 0.4)
				end
			end, "cera bling")
		end,
	}
end
