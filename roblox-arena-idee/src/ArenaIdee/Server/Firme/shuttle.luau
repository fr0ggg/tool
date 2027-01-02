-- SHUTTLE (stella F, movimento): la navetta si pianta in piedi accanto a te e ci sali sopra: "3! 2! 1!",
-- a terra si accende l'anello del getto. DECOLLO: chi sta sotto viene sbalzato via dal fumo. In cielo la
-- navetta si gira e fa subito il RIENTRO, con la pancia rovente; davanti a te si accende una pista di
-- luci (l'avviso). Atterra sgommando ("SKRIII!") e travolge chi c'e' sulla pista, poi si apre il
-- paracadute frenante ("FRENO!") e scendi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 140, 40)
	local LIGHT = Color3.fromRGB(120, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or FIRE)
			local d = S.dir(u, rec.ps and rec.ps.aim)
			local pad = S.ground(G.pos(u))
			local land = S.ground(pad + d * 10)
			local stop = S.ground(pad + d * 34)
			local ship = S.model(item, { height = 6 })
			S.remove(ship, 4.4)
			local function stand(p, pitch)
				-- pitch 90 = muso in alto, 0 = in orizzontale verso d
				S.place(ship, S.face(p, d) * CFrame.Angles(math.rad(pitch), 0, 0))
			end
			stand(pad + UP * 3, 90)
			S.ride(u, ship, 3.6)
			S.warn(pad, 8, 0.9, c)
			S.say(ship, "3!", Color3.new(1, 1, 1), 0.3)
			local glow, chute
			local seen = {}
			S.seq({
				{ 0.3, function()
					S.say(ship, "2!", Color3.new(1, 1, 1), 0.3)
				end },
				{ 0.6, function()
					S.say(ship, "1!", Color3.new(1, 1, 1), 0.3)
					S.show("smoke", pad, { c = Color3.fromRGB(230, 230, 230), n = 6 })
				end },
				-- decollo: il getto sbalza via chi e' sotto, la navetta sale e si gira
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and ship.Parent) then
						return
					end
					S.show("label", pad + UP * 5, { tx = "DECOLLO!", c = c })
					S.fx("blast", { pos = pad, r = 8, c = c })
					S.show("ring", pad, { c = Color3.new(1, 1, 1), r = 9, n = 2 })
					S.hit(u, pad, 8, 5 * k, { knock = 70, up = 25, fx = item.fx, bag = rec })
					local top = pad + UP * 24 - d * 2
					S.anim(0.75, function(a)
						if ship.Parent then
							stand((pad + UP * 3):Lerp(top, S.ease.out(a)), 90 - 110 * a * a)
						end
					end)
				end },
				-- la pista di luci (avviso) fino in fondo
				{ 1.2, function()
					if not S.alive(rec) then
						return
					end
					local side = Vector3.new(-d.Z, 0, d.X)
					for i = 0, 5 do
						local p = land:Lerp(stop, i / 5)
						for s = -1, 1, 2 do
							local l = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), pos = S.ground(p + side * 3.5 * s) + UP * 0.3, color = LIGHT, neon = true, transp = 1, life = 2.6 })
							G.after(i * 0.07, function()
								l.Transparency = 0
							end, "shuttle")
						end
					end
					S.warn(land, 4, 1, c)
				end },
				-- rientro con la pancia rovente
				{ 1.7, function()
					if not (S.alive(rec) and ship.Parent) then
						return
					end
					glow = S.part({ shape = "Ball", size = Vector3.new(4, 2, 7), color = c, neon = true, transp = 0.4, life = 1 })
					local from = S.cf(ship).Position
					S.say(ship, "RIENTRO!", c, 0.6)
					S.anim(0.5, function(a)
						if ship.Parent then
							local p = from:Lerp(land + UP * 2, a * a)
							stand(p, -20 + 20 * a)
							if glow.Parent then
								glow.CFrame = S.face(p - UP * 1.2, d)
							end
						end
					end)
				end },
				-- atterraggio e scivolata sulla pista
				{ 2.2, function()
					if glow then
						S.fade(glow, 0.3)
					end
					if not (S.alive(rec) and u.alive and ship.Parent) then
						return
					end
					S.show("label", land + UP * 5, { tx = "SKRIII!", c = Color3.new(1, 1, 1) })
					S.shake(land, 2)
					local last = land + UP * 2
					S.anim(1.0, function(a)
						if not ship.Parent then
							return
						end
						local p = land:Lerp(stop, S.ease.out(a)) + UP * 2
						stand(p, 0)
						if u.alive then
							local hits = S.sweep(u, last, p, 4, 12 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
							for i = 1, #hits do
								G.knock(hits[i], d * 70 + UP * 40)
								S.show("glyphs", hits[i], { tx = "*", c = c, n = 4, mode = "burst" })
							end
						end
						last = p
					end)
				end },
				{ 2.75, function()
					if not (S.alive(rec) and ship.Parent) then
						return
					end
					chute = S.part({ shape = "Ball", size = Vector3.new(6, 6, 2), color = item.colors[3] or FIRE, mat = "Fabric", life = 1.6 })
					S.say(chute, "FRENO!", Color3.new(1, 1, 1), 0.7)
					S.anim(0.5, function(a)
						if chute.Parent and ship.Parent then
							chute.CFrame = S.face(S.cf(ship).Position - d * (5 + 4 * a) + UP * 2, d)
						end
					end)
				end },
				{ 3.4, function()
					S.unride(u)
					if chute and chute.Parent then
						S.fade(chute, 0.4)
					end
					if ship.Parent then
						S.fade(ship, 0.6)
					end
				end },
			})
		end,
	}
end
