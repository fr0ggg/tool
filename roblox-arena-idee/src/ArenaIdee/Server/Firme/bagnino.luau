-- BAGNINO (stella F, lancio): fischio lungo "FIIIIP!" e lanci una bandiera rossa che si pianta accanto al
-- nemico: "BANDIERA ROSSA!", qui non si fa il bagno. Dietro di lui si alza un'onda azzurra che arriva
-- spumeggiando e lo travolge ("SPLASH!"), trascinandolo verso di te. Subito dopo lanci il salvagente:
-- fa un giro, prende chi incrocia e torna da te a rimetterti in sesto: "SALVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local WATER = Color3.fromRGB(70, 160, 240)
	local FOAM = Color3.fromRGB(235, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c1 = item.colors[1] or RED
			local cw = G.fxColor(item.fx, WATER)
			local R = 6 * sz
			S.say(u.model, "FIIIIP!", c1, 0.7)
			S.show("glyphs", u, { tx = "~", c = FOAM, n = 3, mode = "rise", dur = 0.6 })
			local at, f = nil, nil
			S.seq({
				-- 1) la bandiera rossa (mira bloccata a 0,2 s)
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 50)
					at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
					f = G.flatDir(G.pos(u), at)
					local side = Vector3.new(-f.Z, 0, f.X)
					local plant = at + side * 2.5
					local pole = S.part({ size = Vector3.new(0.2, 5, 0.2), color = Color3.new(1, 1, 1), mat = "Metal", life = 3.6 })
					local cloth = S.part({ size = Vector3.new(0.08, 1.4, 2), color = c1, mat = "Fabric", life = 3.6 })
					local p0 = G.pos(u) + UP * 3
					S.anim(0.4, function(a)
						local p = p0:Lerp(plant, a) + UP * (2.5 + 6 * a * (1 - a))
						pole.CFrame = CFrame.new(p)
						cloth.CFrame = CFrame.new(p + UP * 1.6) * CFrame.lookAt(Vector3.new(), side) * CFrame.new(0, 0, -1)
					end, function()
						S.loop(function(dt, tt)
							if not (cloth.Parent and pole.Parent) then
								return false
							end
							local top = pole.Position + UP * 1.7
							cloth.CFrame = CFrame.lookAt(top, top + side) * CFrame.Angles(0, math.sin(tt * 12) * 0.35, 0) * CFrame.new(0, 0, -1)
							return true
						end, 3.4)
						S.show("bubble", plant + UP * 4, { tx = "BANDIERA ROSSA!", c = c1 })
					end)
					S.warn(at, R, 1.2, cw)
				end },
				-- 2) l'onda arriva da dietro il nemico
				{ 0.6, function()
					if not (S.alive(rec) and at) then
						return
					end
					local side = Vector3.new(-f.Z, 0, f.X)
					local wave = S.part({ shape = "Wedge", size = Vector3.new(R * 2.4, 1, 3), color = cw, transp = 0.35, life = 1.6 })
					local crest = S.part({ size = Vector3.new(R * 2.4, 0.6, 1), color = FOAM, transp = 0.2, life = 1.6 })
					local w0 = at + f * 10
					local w1 = at - f * 3
					S.say(w0 + UP * 4, "SHHHHH...", FOAM, 0.8)
					S.anim(1.1, function(a)
						local h = 1 + 5 * math.sin(math.min(1, a * 1.3) * math.pi * 0.85)
						local p = w0:Lerp(w1, S.ease.inOut(a))
						if wave.Parent then
							wave.Size = Vector3.new(R * 2.4, h, 3 + h * 0.5)
							wave.CFrame = CFrame.lookAt(p + UP * h / 2, p + UP * h / 2 - f)
							crest.CFrame = CFrame.lookAt(p + UP * h, p + UP * h + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, 0.5)
						end
					end, function()
						S.fade(wave, 0.3)
						S.fade(crest, 0.3)
					end)
				end },
				-- 3) SPLASH: travolto e trascinato verso di te
				{ 1.4, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					S.show("label", at + UP * 5, { tx = "SPLASH!", c = cw, size = 1.3 })
					S.show("props", at + UP, { c = cw, n = 10, mode = "ball" })
					local _, list = S.hit(u, at, R, 10 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						G.knock(list[i].u, -f * 45 + UP * 20)
					end
				end },
				-- 4) il salvagente fa il giro e torna a curarti
				{ 1.8, function()
					if not (S.alive(rec) and u.alive and at) then
						return
					end
					local buoy = S.model(item, { height = 2.2 * sz })
					S.remove(buoy, 2)
					local seen = {}
					local start = G.pos(u) + UP * 2
					local far = start + f * 12
					local last = start
					S.say(u.model, "SALVAGENTE!", c1, 0.6)
					S.anim(1.1, function(a)
						if not (u.alive and buoy.Parent) then
							return
						end
						local home = G.pos(u) + UP * 2
						local p
						if a < 0.5 then
							p = start:Lerp(far, S.ease.out(a * 2))
						else
							p = far:Lerp(home, S.ease.inOut((a - 0.5) * 2))
						end
						S.place(buoy, CFrame.new(p) * CFrame.Angles(0, a * 14, 0))
						if a > 0.05 then
							S.sweep(u, last, p, 1.6 * sz, 4 * k, { knock = 20, bag = rec }, seen)
						end
						last = p
					end, function()
						S.remove(buoy)
						if u.alive then
							G.heal(u, 8 * k, u)
							S.fx("heal", { amt = 8 * k, pos = G.pos(u) })
							S.say(u.model, "SALVO!", c1, 0.8)
						end
					end)
				end },
			})
		end,
	}
end
