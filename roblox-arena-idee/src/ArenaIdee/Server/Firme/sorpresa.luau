-- SORPRESA (stella F, trappola): il pacco regalo non aspetta che lo apri: gli spuntano due zampette e
-- trotterella verso il nemico ("TOC TOC... UN PENSIERINO!"). Gli si ferma davanti, trema, "PSST..." (il cerchio
-- e' l'avviso), poi il coperchio salta e su una molla schizza fuori una faccia buffa: "BUUUH!". Il nemico fa un
-- salto cosi' alto dallo spavento che esce dalle SCARPE: le scarpe restano li' fumanti e poi scappano via anche loro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 70, 200)
	local GOLD = Color3.fromRGB(255, 210, 50)
	local SHOE = Color3.fromRGB(120, 70, 40)
	local RED = Color3.fromRGB(220, 40, 50)

	local function spook(rec, u, model, walker, P)
		local item = rec.item
		local k = S.mul(item)
		local cp = G.fxColor(item.fx, item.colors[1] or PURPLE)
		local cr = item.colors[2] or GOLD
		S.warn(P, 3, 0.8, cp)
		S.say(model, "PSST...", cr, 0.6)
		local base = S.cf(model)
		local B = base.Position
		local d = G.flatDir(B, P)
		if d.Magnitude < 0.1 then
			d = base.LookVector
		end
		S.anim(0.6, function(a)
			if model.Parent then
				S.place(model, base * CFrame.new(math.sin(a * 50) * 0.2, 0, 0))
			end
		end)
		-- la molla a anelli e la faccia buffa
		local L = 2.6
		local rings = {}
		for i = 1, 5 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = L })
		end
		local face = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cr, transp = 1, life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), transp = 1, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = Color3.new(1, 1, 1), transp = 1, life = L })
		local mouth = S.part({ size = Vector3.new(1.4, 0.35, 0.3), color = RED, transp = 1, life = L })
		local st = { h = 0, lean = 0 }
		local function placeSpring()
			local top = B + UP * (1.2 + st.h) + d * st.lean
			for i = 1, 5 do
				local f = i / 6
				local p = B + UP * (1.2 + st.h * f) + d * (st.lean * f) + Vector3.new(0, 0, 0)
				rings[i].CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local cf = CFrame.lookAt(top, top + d)
			face.CFrame = cf
			eyeL.CFrame = cf * CFrame.new(-0.55, 0.4, -1.05)
			eyeR.CFrame = cf * CFrame.new(0.55, 0.4, -1.05)
			mouth.CFrame = cf * CFrame.new(0, -0.55, -1.2)
		end
		G.after(0.6, function()
			walker:stop()
			S.remove(model)
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.fx("pop", { c = cp, pos = B + UP, r = 2 })
			for i = 1, 5 do
				rings[i].Transparency = 0
			end
			face.Transparency, eyeL.Transparency, eyeR.Transparency, mouth.Transparency = 0, 0, 0, 0
			S.anim(0.2, function(a)
				st.h = 5 * S.ease.back(a)
				st.lean = 1.6 * a
				placeSpring()
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BUUUH!", c = cp, size = 1.6 })
				S.shake(P, 0.4)
				local _, list = S.hit(u, P, 3, 8 * k, { knock = 6, up = 34, stun = 0.6, fx = item.fx, bag = rec })
				-- le scarpe restano a terra, fumanti
				if list and #list > 0 then
					S.show("label", list[1].u, { tx = "CHE SPAVENTO!", c = cr })
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				for s = 1, 2 do
					local sg = (s == 1) and 1 or -1
					local at = P + side * 0.6 * sg + UP * 0.3
					local shoe = S.part({ size = Vector3.new(0.9, 0.6, 1.7), color = SHOE, cf = S.face(at, -d), life = 2 })
					S.fx("poof", { c = Color3.fromRGB(200, 200, 200), pos = at + UP * 0.6, r = 1 })
					G.after(0.8, function()
						-- scappano via saltellando
						local away = S.ground(P + side * 7 * sg - d * 2) + UP * 0.3
						S.show("label", at + UP * 2, { tx = "AIUTO!", c = SHOE, size = 0.6 })
						S.anim(0.7, function(a)
							if shoe.Parent then
								local p = at:Lerp(away, a) + UP * math.abs(math.sin(a * math.pi * 4)) * 0.8
								shoe.CFrame = S.face(p, G.flatDir(at, away))
							end
						end, function()
							S.fade(shoe, 0.2)
						end)
					end, "sorpresa scarpe")
				end
			end)
		end, "sorpresa")
		-- la faccia ci riprova piu' piano, poi la molla rientra
		G.after(1.1, function()
			if face.Parent then
				S.warn(P, 3, 0.6, cp)
			end
		end, "sorpresa avviso")
		G.after(1.7, function()
			if not (face.Parent and S.alive(rec) and u.alive) then
				return
			end
			S.anim(0.15, function(a)
				st.lean = 1.6 + 1.2 * a
				placeSpring()
			end)
			S.show("label", P + UP * 6, { tx = "...BU?", c = cr, size = 0.9 })
			S.hit(u, P, 3, 3 * k, { knock = 14, fx = item.fx, bag = rec })
		end, "sorpresa bis")
		G.after(2.1, function()
			if not face.Parent then
				return
			end
			S.show("confetti", B + UP * 3, { c = cp, c2 = cr, n = 20 })
			S.anim(0.3, function(a)
				st.h = 5 * (1 - a)
				st.lean = 2.8 * (1 - a)
				placeSpring()
			end, function()
				for i = 1, 5 do
					S.remove(rings[i])
				end
				S.remove(face)
				S.remove(eyeL)
				S.remove(eyeR)
				S.remove(mouth)
				S.fx("poof", { c = cp, pos = B + UP, r = 2 })
			end)
		end, "sorpresa fine")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive) then
				return
			end
			dir = dir or S.dir(u)
			local start = S.ground(spot or (G.pos(u) + dir * 6))
			local model = S.model(item, { height = 2.4 })
			S.place(model, S.face(start, dir))
			S.remove(model, 8)
			S.fx("poof", { pos = start, r = 2, c = item.colors[1] or PURPLE })
			local walker = S.legs(model, { n = 2, len = 1.3, color = item.colors[2] or GOLD })
			S.say(model, "TOC TOC... UN PENSIERINO!", item.colors[2] or GOLD, 0.9)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and model.Parent) then
					return
				end
				local t = S.enemy(u, 45)
				if not t then
					walker:hop(1.5)
					return
				end
				local tp = S.ground(G.pos(t))
				local d = G.flatDir(start, tp)
				walker:go(tp - d * 2.5, 18, function()
					if not (S.alive(rec) and model.Parent) then
						return
					end
					local P = (t.alive and (G.pos(t) - tp).Magnitude < 8) and S.ground(G.pos(t)) or tp
					spook(rec, u, model, walker, P)
				end)
			end, "pacco")
		end,
	}
end
