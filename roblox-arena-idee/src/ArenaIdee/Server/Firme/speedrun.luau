-- SPEEDRUN (stella E, potere): oltre alla corsa velocissima normale, sopra la testa compare un cronometro
-- gigante con la lancetta che gira. Davanti a te si accendono tre frecce gialle a terra verso il nemico piu'
-- vicino (passarci sopra ti lancia in avanti: "BOOST!"). Poi sotto di lui spunta un traguardo a scacchi col
-- cerchio d'avviso; allo scadere "NUOVO RECORD!": coriandoli e il traguardo scoppia spingendo via chi c'e' sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 225, 40)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or YEL)
		local DUR = 2.8
		-- il cronometro sopra la testa: quadrante, bordo, lancetta e pulsante
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = WHITE, life = DUR + 0.4 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.5, 3.5), color = c, neon = true, life = DUR + 0.4 })
		local hand = S.part({ size = Vector3.new(0.12, 1.3, 0.15), color = BLACK, life = DUR + 0.4 })
		local knob = S.part({ size = Vector3.new(0.4, 0.5, 0.6), color = c, life = DUR + 0.4 })
		S.say(u.model, "VIA!", c, 0.7)
		S.show("count", u, { n = 3, tx = "RECORD!", c = c, h = 8 })
		local pads, dir = {}, S.dir(u, ps.aim)
		S.loop(function(dt, t)
			if not (u.alive and u.root and face.Parent) or t > DUR then
				S.remove(face)
				S.remove(rim)
				S.remove(hand)
				S.remove(knob)
				return false
			end
			local base = S.face(G.pos(u) + UP * 5.5, u.root.CFrame.LookVector) * CFrame.Angles(0, math.pi / 2, 0)
			face.CFrame = base
			rim.CFrame = base * CFrame.new(-0.05, 0, 0)
			hand.CFrame = base * CFrame.Angles(-t * 7, 0, 0) * CFrame.new(0.25, 0.6, 0)
			knob.CFrame = base * CFrame.new(0, 1.95, 0)
			-- frecce a terra: chi ci passa sopra (tu) viene lanciato in avanti
			for i = 1, #pads do
				local pd = pads[i]
				if not pd.used and pd.a.Parent then
					local d = Vector3.new(G.pos(u).X - pd.pos.X, 0, G.pos(u).Z - pd.pos.Z)
					if d.Magnitude < 2.4 then
						pd.used = true
						pd.a.Color = WHITE
						pd.b.Color = WHITE
						G.knock(u, dir * 70 + UP * 18)
						S.say(u.model, "BOOST!", c, 0.5)
					end
				end
			end
			return true
		end, DUR + 0.2)
		local foe, finish
		S.seq({
			{ 0.2, function()
				if not (u.alive and u.root) then
					return
				end
				foe = S.enemy(u, 45)
				if foe then
					dir = G.flatDir(G.pos(u), G.pos(foe))
				end
				for i = 1, 3 do
					local p = S.ground(G.pos(u) + dir * (3 + i * 3.5)) + UP * 0.1
					local cf = S.face(p, dir)
					local a = S.part({ size = Vector3.new(0.5, 0.15, 2), color = c, neon = true, life = DUR, cf = cf * CFrame.Angles(0, math.rad(35), 0) * CFrame.new(0, 0, 0.8) })
					local b = S.part({ size = Vector3.new(0.5, 0.15, 2), color = c, neon = true, life = DUR, cf = cf * CFrame.Angles(0, math.rad(-35), 0) * CFrame.new(0, 0, 0.8) })
					pads[i] = { a = a, b = b, pos = p }
				end
			end },
			{ 1.2, function()
				if not (u.alive and u.root) then
					return
				end
				foe = foe and foe.alive and foe or S.enemy(u, 45)
				finish = foe and S.ground(G.pos(foe)) or S.ground(G.pos(u) + dir * 14)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				for i = 1, 4 do
					S.part({ size = Vector3.new(1.6, 0.12, 1.2), color = (i % 2 == 0) and BLACK or WHITE, life = 1.8,
						cf = S.face(finish + side * (i - 2.5) * 1.6 + UP * 0.08, dir) })
				end
				S.warn(finish, 7, 1.4, c)
				S.say(finish + UP * 3, "TRAGUARDO", WHITE, 1)
			end },
			{ 2.6, function()
				if not (finish and u.alive) then
					return
				end
				S.show("confetti", finish + UP * 2, { c = c, c2 = WHITE, n = 30 })
				S.show("label", finish + UP * 4, { tx = "NUOVO RECORD!", c = c, size = 1.3 })
				S.title(u, "NUOVO RECORD!", c)
				S.boom(u, finish, 7, 10 * k, { knock = 60, up = 25, fx = item.fx, bag = bag, c = c })
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
