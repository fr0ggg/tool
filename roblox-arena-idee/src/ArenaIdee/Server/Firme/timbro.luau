-- TIMBRO (stella L, strike): il timbro enorme scende dall'alto, ma e' un DATARIO: sopra il nemico tre
-- rotelle dei numeri girano come una slot, "TRR-TRR-TRR!", e si fermano una alla volta: "31!", "12!",
-- "OGGI!" (intanto il cerchio rosso avvisa). Poi "SCADUTO!": giu' di botto, e lascia per terra una pozza
-- d'inchiostro fresco dove lui resta appiccicato... giusto in tempo per il secondo colpo: "VISTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local INK = Color3.fromRGB(200, 30, 40)
	local METAL = Color3.fromRGB(170, 175, 185)
	local BANDS = { Color3.fromRGB(240, 240, 240), Color3.fromRGB(255, 220, 80), Color3.fromRGB(120, 200, 255) }
	local TXT = { "31!", "12!", "OGGI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cI = item.colors[1] or INK
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, cI)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local rot = CFrame.fromMatrix(Vector3.new(), side, UP)
				local R = 4.5 * sz
				local L = 3.4
				local knob = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cW, life = L })
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(3, 1, 1), color = cW, life = L })
				local frame = S.part({ size = Vector3.new(6.4 * sz, 0.6, 3 * sz), color = METAL, mat = "Metal", life = L })
				local pad = S.part({ size = Vector3.new(7 * sz, 0.5, 5 * sz), color = cI, life = L })
				local wheels, teeth = {}, {}
				for i = 1, 3 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.8 * sz, 2.2 * sz, 2.2 * sz), color = BANDS[i], life = L })
					teeth[i] = S.part({ size = Vector3.new(1.9 * sz, 0.5, 0.5), color = cI, life = L })
				end
				local st = { y = 16, spin = { 30, 30, 30 }, ang = { 0, 0, 0 }, wob = 1 }
				S.loop(function(dt, t)
					if not knob.Parent then
						return false
					end
					local base = CFrame.new(P + UP * st.y + side * math.sin(t * 9) * 0.3 * st.wob) * rot
					pad.CFrame = base * CFrame.new(0, 0.25, 0)
					for i = 1, 3 do
						st.ang[i] = st.ang[i] + dt * st.spin[i]
						local wc = base * CFrame.new((i - 2) * 2 * sz, 1.6 * sz, 0) * CFrame.Angles(st.ang[i], 0, 0)
						wheels[i].CFrame = wc
						teeth[i].CFrame = wc * CFrame.new(0, 1.05 * sz, 0)
					end
					frame.CFrame = base * CFrame.new(0, 3 * sz, 0)
					stem.CFrame = base * CFrame.new(0, 3 * sz + 1.7, 0) * CFrame.Angles(0, 0, math.pi / 2)
					knob.CFrame = base * CFrame.new(0, 3 * sz + 3.6, 0)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 22, "TRR-TRR-TRR!", c, 1)
				S.warn(P, R, 1.35, c)
				local steps = {}
				for i = 1, 3 do
					steps[#steps + 1] = { 0.35 + i * 0.25, function()
						st.spin[i] = 0
						st.ang[i] = 0
						S.show("label", P + UP * (st.y + 4) + side * (i - 2) * 3, { tx = TXT[i], c = BANDS[i], size = 0.8 })
					end }
				end
				steps[#steps + 1] = { 1.1, function()
					st.wob = 0
					S.anim(0.25, function(a)
						st.y = 16 - 16 * a * a
					end)
				end }
				steps[#steps + 1] = { 1.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "SCADUTO!", c = c, size = 1.4 })
					S.fx("thud", { pos = P, r = R })
					S.shake(P, 0.5)
					S.part({ size = Vector3.new(7 * sz, 0.08, 5 * sz), cf = CFrame.new(P + UP * 0.06) * rot, color = cI, transp = 0.2, life = 1.8 })
					local _, list = S.hit(u, P, R, 10 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.3)
					end
				end }
				steps[#steps + 1] = { 1.6, function()
					S.say(P + UP * 10, "E ANCHE...", c, 0.6)
					S.warn(P, R, 0.75, c)
					S.anim(0.4, function(a)
						st.y = 7 * S.ease.out(a)
					end)
				end }
				steps[#steps + 1] = { 2.15, function()
					S.anim(0.2, function(a)
						st.y = 7 - 7 * a * a
					end)
				end }
				steps[#steps + 1] = { 2.35, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "VISTO!", c = Color3.fromRGB(90, 220, 110), size = 1.4 })
					S.show("sparkle", P + UP * 2, { c = c, n = 10 })
					S.hit(u, P, R, 5 * k, { knock = 18, up = 16, fx = item.fx, bag = rec })
				end }
				steps[#steps + 1] = { 2.7, function()
					S.anim(0.4, function(a)
						st.y = 12 * a
					end)
					S.fade(knob, 0.5)
					S.fade(stem, 0.5)
					S.fade(frame, 0.5)
					S.fade(pad, 0.5)
					for i = 1, 3 do
						S.fade(wheels[i], 0.5)
						S.fade(teeth[i], 0.5)
					end
				end }
				S.seq(steps)
			end, "timbro")
		end,
	}
end
