-- NEGOZIO DI ANIMALI (stella P, summon): si aprono le gabbiette e quattro animaletti ti difendono, come
-- sempre. Ogni tanto il primo suona il campanellino della pappa: "DIN DIN! PAPPA!". Sul nemico cade una
-- ciotolona gigante (il cerchio e' l'avviso), "DONG!", che fa schizzare crocchette dappertutto. Da tutte le
-- parti arrivano di corsa file di impronte di zampette, "ZAMPETTE IN ARRIVO!", e la festa degli animaletti
-- affamati travolge chi c'e' vicino alla ciotola: "CHE FAME!", tra scintille e coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOWL = Color3.fromRGB(240, 90, 120)
	local KIBBLE = Color3.fromRGB(160, 100, 50)
	local PAW = Color3.fromRGB(90, 60, 45)
	local GOLD = Color3.fromRGB(255, 215, 80)

	local function dinner(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(240, 150, 60)
		local cB = item.colors[2] or Color3.fromRGB(250, 250, 250)
		local c = G.fxColor(item.fx, BOWL)
		local P = S.ground(G.pos(t))
		local L = 2.8
		S.hold(me, 2.4)
		-- il campanellino che dondola sopra l'animaletto
		local bell = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GOLD, mat = "Metal", life = 1 })
		S.anim(0.9, function(a)
			if bell.Parent and model.Parent then
				bell.CFrame = CFrame.new(me.pos + UP * 4.5) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.6) * CFrame.new(0, -0.5, 0)
			end
		end, function()
			S.fade(bell, 0.2)
		end)
		S.say(model, "DIN DIN! PAPPA!", GOLD, 0.8)
		S.warn(P, 3.2, 0.7, c)
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 4.2, 4.2), color = BOWL, life = L })
		local food = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = KIBBLE, life = L })
		local st = { pos = P + UP * 13 }
		S.loop(function()
			if not bowl.Parent then
				return false
			end
			bowl.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, 0, math.pi / 2)
			food.CFrame = CFrame.new(st.pos + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.anim(0.6, function(a)
			st.pos = P + UP * (0.7 + 12.3 * (1 - a * a))
		end)
		S.seq({
			{ 0.7, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 5, { tx = "DONG!", c = BOWL, size = 0.9 })
				S.show("props", P + UP * 1.5, { mode = "cube", c = KIBBLE, n = 12, size = 0.35 })
				S.hit(me, P, 3.2, 4 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = rec })
			end },
			-- quattro file di zampette che corrono verso la ciotola
			{ 0.9, function()
				S.warn(P, 4, 0.85, cA)
				S.say(P + UP * 6, "ZAMPETTE IN ARRIVO!", cA, 0.7)
				for dIdx = 1, 4 do
					local a0 = dIdx * math.pi / 2 + 0.4
					local out = Vector3.new(math.cos(a0), 0, math.sin(a0))
					local side = Vector3.new(-out.Z, 0, out.X)
					for s = 1, 3 do
						G.after(s * 0.2, function()
							if not S.alive(rec) then
								return
							end
							local q = S.ground(P + out * (9 - s * 2) + side * ((s % 2 == 0) and 0.5 or -0.5)) + UP * 0.08
							S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9, 0.9), color = PAW, cf = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2), life = 1.2 })
						end, "zampette")
					end
				end
			end },
			{ 1.75, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CHE FAME!", c = cA, size = 1.2 })
				S.show("confetti", P + UP * 2, { c = cA, c2 = cB, n = 14 })
				S.show("sparkle", P + UP * 2, { c = GOLD, n = 10 })
				S.hit(me, P, 4, 7 * k, { knock = 16, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.3, function()
				S.say(P + UP * 4, "SLURP!", cB, 0.4)
				S.fade(bowl, 0.4)
				S.fade(food, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la pappa la chiama solo il primo animaletto (gli altri mordono come sempre)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, target)
					return dinner(me, target, rec)
				end,
			}
		end,
	}
end
