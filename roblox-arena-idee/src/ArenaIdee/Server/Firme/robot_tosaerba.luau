-- ROBOT TOSAERBA (stella N, summon): il robottino che gira da solo e rasa le caviglie resta. Ogni tanto
-- pero' va a sbattere contro il nemico come contro un vaso: "BIP! OSTACOLO." Fa retromarcia, gira un po'
-- e ci risbatte: "BIP! OSTACOLO.". Alla terza la lucina diventa rossa, "OSTACOLO... DA RASARE!": le lame
-- escono di sotto e lui sfreccia dritto sulla corsia accesa, lasciando una striscia rasata e fili d'erba.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LED = Color3.fromRGB(90, 255, 120)
	local RED = Color3.fromRGB(255, 60, 50)
	local GRASS = Color3.fromRGB(120, 200, 80)

	local function bumper(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GRASS
		S.hold(me, 3.2)
		local led = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LED, neon = true, life = 3.3 })
		local blade = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = Color3.fromRGB(200, 205, 215), mat = "Metal", transp = 1, life = 3.3 })
		local st = { spin = 0, blade = false }
		S.loop(function(dt)
			if not (model.Parent and led.Parent and me.alive) then
				S.remove(led)
				S.remove(blade)
				return false
			end
			local cf = S.cf(model)
			led.CFrame = cf * CFrame.new(0, S.height(model) + 0.3, 0)
			st.spin = st.spin + dt * 30
			blade.Transparency = st.blade and 0 or 1
			blade.CFrame = CFrame.new(me.pos + UP * 0.3) * CFrame.Angles(0, st.spin, math.pi / 2)
			return true
		end, 3.3)
		-- due spintarelle: avviso, avanti fino al nemico, toc, retromarcia
		local function bump(t0, n)
			local P, from
			G.after(t0, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				P = S.ground(G.pos(t))
				from = me.pos
				S.warn(P, 2.6, 0.5, LED)
				S.say(model, "BIP?", LED, 0.4)
			end, "tosaerba avviso")
			G.after(t0 + 0.5, function()
				if not (me.alive and S.alive(rec) and P) then
					return
				end
				local d = G.flatDir(from, P)
				if d.Magnitude > 0.01 then
					me.facing = d
				end
				local stop = P - d * 1.5
				S.anim(0.18, function(a)
					me.pos = from:Lerp(stop, a)
				end, function()
					S.show("label", P + UP * 4, { tx = "TOC!", c = LED, size = 0.8 })
					S.say(model, "BIP! OSTACOLO.", LED, 0.5)
					S.hit(me, P, 2.6, 2 * k, { knock = 14, fx = item.fx, bag = rec })
					local back = stop - d * 3 + Vector3.new(-d.Z, 0, d.X) * ((n == 1) and 2 or -2)
					S.anim(0.25, function(a)
						if me.alive then
							me.pos = stop:Lerp(back, a)
						end
					end)
				end)
			end, "tosaerba toc")
		end
		bump(0, 1)
		bump(1.0, 2)
		-- la terza volta: lame fuori e via dritto
		G.after(2.0, function()
			if not (me.alive and S.alive(rec) and t.alive and model.Parent) then
				return
			end
			led.Color = RED
			st.blade = true
			local A = me.pos
			local P = S.ground(G.pos(t))
			local d = G.flatDir(A, P)
			if d.Magnitude < 0.01 then
				d = me.facing or Vector3.new(0, 0, -1)
			end
			me.facing = d
			local B = P + d * 6
			local L = (B - A).Magnitude
			S.part({ size = Vector3.new(3, 0.1, L), color = RED, neon = true, transp = 0.55, life = 0.6, cf = CFrame.lookAt((A + B) / 2 + UP * 0.08, B + UP * 0.08) })
			S.say(model, "OSTACOLO... DA RASARE!", RED, 0.7)
			S.show("smoke", A, { c = GRASS, n = 4, r = 1.5 })
			G.after(0.6, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local seen, last = {}, A
				S.part({ size = Vector3.new(2.6, 0.06, L), color = Color3.fromRGB(190, 235, 140), mat = "Grass", life = 2.5, cf = CFrame.lookAt((A + B) / 2 + UP * 0.05, B + UP * 0.05) })
				S.anim(0.4, function(a)
					if not me.alive then
						return
					end
					local p = A:Lerp(B, a)
					me.pos = p
					local hits = S.sweep(me, last + UP, p + UP, 2.4, 7 * k, { knock = 12, up = 22, fx = item.fx, bag = rec }, seen)
					for h = 1, #hits do
						S.show("props", G.pos(hits[h]), { mode = "wedge", c = cG, c2 = GRASS, n = 10, size = 0.35 })
						S.show("label", G.pos(hits[h]) + UP * 4, { tx = "RASATO!", c = cG, size = 1.2 })
					end
					last = p
				end, function()
					st.blade = false
					led.Color = LED
					S.say(model, "PRATO IN ORDINE.", LED, 0.6)
				end)
			end, "tosaerba corsa")
		end, "tosaerba lame")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 3.2,
				fn = function(me, t)
					return bumper(me, t, rec)
				end,
			}
		end,
	}
end
