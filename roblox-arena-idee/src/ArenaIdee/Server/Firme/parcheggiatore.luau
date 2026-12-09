-- PARCHEGGIATORE (stella K, trap): le trappole che "parcheggiano" chi passa in fondo all'arena restano.
-- In piu' il posteggiatore fa MANOVRA col nemico come fosse un'auto: fischia "FII-FI!" e sotto di lui
-- compare una freccia gialla gigante, "INDIETRO... INDIETRO...", che lo spinge via; poi una seconda di
-- lato, "STERZA TUTTO!". Dove arriva si disegnano le strisce del posto auto con due coni ai lati (l'avviso):
-- fischio lungo, "STOP!... PERFETTO!", e lui resta li' parcheggiato e stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ORANGE = Color3.fromRGB(255, 120, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local c = G.fxColor(item.fx, cY)
			local st = {}
			-- freccia per terra: asta + due barrette a V, che pulsa in avanti
			local shaft = S.part({ size = Vector3.new(1.2, 0.1, 3.2), color = cY, neon = true, transp = 1, life = 3 })
			local hl = S.part({ size = Vector3.new(0.9, 0.1, 2.4), color = cY, neon = true, transp = 1, life = 3 })
			local hr = S.part({ size = Vector3.new(0.9, 0.1, 2.4), color = cY, neon = true, transp = 1, life = 3 })
			S.loop(function(dt, t)
				if not shaft.Parent then
					return false
				end
				if st.at then
					local cf = S.face(st.at + UP * 0.08, st.ad) * CFrame.new(0, 0, -((t * 3) % 1) * 1.2)
					shaft.CFrame = cf * CFrame.new(0, 0, 0.6)
					hl.CFrame = cf * CFrame.new(-0.7, 0, -1.3) * CFrame.Angles(0, -0.7, 0)
					hr.CFrame = cf * CFrame.new(0.7, 0, -1.3) * CFrame.Angles(0, 0.7, 0)
				end
				return S.alive(rec)
			end, 3)
			local function target()
				local e = st.e
				if e and e.alive then
					return S.ground(G.pos(e))
				end
				return st.last or S.ground(spot)
			end
			-- una spinta: freccia sotto il nemico, avviso, poi la folata nella direzione della freccia
			local function push(t0, which, text)
				G.after(t0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = target()
					st.last = P
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					local ad = (which == 1) and d or Vector3.new(-d.Z, 0, d.X)
					st.at, st.ad = P, ad
					shaft.Transparency, hl.Transparency, hr.Transparency = 0.15, 0.15, 0.15
					S.warn(P, 3, 0.7, c)
					S.say(u.model, text, cY, 0.7)
					S.show("label", G.pos(u) + UP * 7, { tx = "FII-FI!", c = WHITE, size = 0.7 })
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("cone", { c = cY, dir = ad, from = P - ad * 3 + UP, range = 6 })
						S.hit(u, P - ad * 2.5, 4.5, 3 * k, { knock = 24, fx = item.fx, bag = rec })
					end, "parcheggiatore")
				end, "parcheggiatore")
			end
			G.after(0.25, function()
				st.e = S.enemy(u, 55)
			end, "parcheggiatore")
			push(0.3, 1, "INDIETRO... INDIETRO...")
			push(1.15, 2, "STERZA TUTTO!")
			-- il posto auto: strisce, due coni, STOP
			G.after(2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.fade(shaft, 0.2)
				S.fade(hl, 0.2)
				S.fade(hr, 0.2)
				local P = target()
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local cf = S.face(P + UP * 0.06, d)
				for _, o in ipairs({ { -2.2, 0, 0.3, 6 }, { 2.2, 0, 0.3, 6 }, { 0, 2.9, 4.7, 0.3 } }) do
					S.part({ size = Vector3.new(o[3], 0.1, o[4]), color = WHITE, life = 1.8, cf = cf * CFrame.new(o[1], 0, o[2]) })
				end
				for s = -1, 1, 2 do
					local ok, cone = pcall(S.prop, "street", "cone", { ORANGE, WHITE }, 2.2)
					if ok and cone then
						S.remove(cone, 1.8)
						local base = cf * CFrame.new(s * 2.2, 0, -3)
						S.anim(0.25, function(a)
							if cone.Parent then
								S.place(cone, base * CFrame.new(0, -2.2 + 2.2 * S.ease.back(a) + 1.1, 0))
							end
						end)
					end
				end
				S.warn(P, 3.2, 0.8, c)
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "STOP!", c = Color3.fromRGB(230, 40, 40), size = 1.4 })
					S.say(u.model, "PERFETTO!", cY, 0.8)
					S.fx("pulse", { c = c, pos = P, r = 3.4 })
					S.hit(u, P, 3.2, 8 * k, { knock = 3, stun = 1.2, fx = item.fx, bag = rec })
				end, "parcheggiatore")
			end, "parcheggiatore")
		end,
	}
end
