-- TUTTOFARE (stella Q, summon): arriva con la cassetta e rimette in sesto te e gli amici, come sempre. In
-- piu' davanti al nemico monta in un attimo una PORTA sul suo cardine, che cigola da far paura: "CRIIIC...
-- CRIIIC...", e l'anta sbatte avanti e indietro (il cerchio e' l'avviso). "CI VUOLE UN GOCCIO D'OLIO!":
-- l'oliatore gigante lascia tre gocce sul cardine... e ora la porta gira liscia, anzi troppo: fa un giro
-- completo, "SWOOSH!", e spazza via chi c'era attorno. "SILENZIOSA, VISTO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOOR = Color3.fromRGB(170, 115, 70)
	local OIL = Color3.fromRGB(240, 200, 60)
	local CAN = Color3.fromRGB(70, 140, 90)
	local W = 4.6

	local function fix(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(60, 90, 200)
		local c = G.fxColor(item.fx, OIL)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local H = P - d * 2.5
		local L = 3
		S.hold(me, 2.6)
		me.facing = d
		local post = S.part({ size = Vector3.new(0.6, 7.6, 0.6), color = cB, cf = CFrame.new(H + UP * 3.8), life = L })
		local panel = S.part({ size = Vector3.new(W, 7, 0.35), color = item.colors[2] or DOOR, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = OIL, mat = "Metal", life = L })
		local st = { th = 0, rise = 0 }
		local base = CFrame.lookAt(H, H + d)
		S.loop(function()
			if not panel.Parent then
				return false
			end
			local cf = base * CFrame.Angles(0, st.th, 0) * CFrame.new(W / 2 + 0.3, 3.5 * st.rise, 0)
			panel.CFrame = cf
			knob.CFrame = cf * CFrame.new(W / 2 - 0.6, 0, -0.35)
			return me.alive
		end, L)
		S.anim(0.25, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(me.model, "CI PENSO IO!", cB, 0.6)
		-- la porta cigola: avanti e indietro
		S.anim(1, function(a)
			st.th = math.sin(a * math.pi * 4) * 0.7
		end)
		for i = 0, 1 do
			G.after(0.1 + i * 0.5, function()
				S.show("label", H + UP * (8 + i), { tx = "CRIIIC...", c = DOOR, size = 0.7 + i * 0.2 })
			end, "tuttofare cric")
		end
		S.warn(H, W + 0.4, 1.7, c)
		S.seq({
			{ 0.9, function()
				if not me.alive then
					return
				end
				S.say(me.model, "CI VUOLE UN GOCCIO D'OLIO!", c, 0.8)
				local can = S.part({ size = Vector3.new(1.4, 1.2, 1.4), color = CAN, mat = "Metal", life = 1.2 })
				local spout = S.part({ size = Vector3.new(0.25, 0.25, 2), color = CAN, mat = "Metal", life = 1.2 })
				local top = H + UP * 9 - d * 1.5
				S.anim(0.9, function(a)
					local cf = CFrame.lookAt(top, top + d) * CFrame.Angles(-0.6 * math.min(1, a * 3), 0, 0)
					can.CFrame = cf
					spout.CFrame = cf * CFrame.new(0, 0.3, -1.4) * CFrame.Angles(0.5, 0, 0)
				end, function()
					S.fade(can, 0.2)
					S.fade(spout, 0.2)
				end)
				for i = 0, 2 do
					G.after(0.25 + i * 0.18, function()
						local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = c, neon = true, life = 0.6 })
						S.fly(drop, top + d * 1.6, H + UP * (6 - i * 2), 0.3, 0, function()
							S.remove(drop)
							S.show("sparkle", H + UP * (6 - i * 2), { c = c, n = 3 })
						end)
					end, "tuttofare goccia")
				end
			end },
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", H + UP * 8, { tx = "SWOOSH!", c = c, size = 1.3 })
				local seen = {}
				local th0 = st.th
				S.anim(0.5, function(a)
					st.th = th0 - a * math.pi * 2
					local tip = (base * CFrame.Angles(0, st.th, 0) * CFrame.new(W + 0.3, 2, 0)).Position
					if me.alive then
						S.sweep(me, H + UP * 2, tip, 1.4, 9 * k, { knock = 22, up = 6, fx = item.fx, bag = rec }, seen)
					end
				end)
			end },
			{ 2.3, function()
				S.say(me.model, "SILENZIOSA, VISTO?", cB, 0.8)
				local o = S.owner(rec)
				if o and o.alive then
					S.show("sparkle", o, { c = Color3.fromRGB(120, 255, 140), n = 8 })
				end
				S.fade(post, 0.4)
				S.fade(panel, 0.4)
				S.fade(knob, 0.4)
			end },
			{ 2.6, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 35,
				pause = 2.6,
				fn = function(me, t)
					return fix(me, t, rec)
				end,
			}
		end,
	}
end
