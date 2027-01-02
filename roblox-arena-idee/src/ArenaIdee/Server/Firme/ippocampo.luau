-- IPPOCAMPO (stella I, cavalcatura): il cavallo con la coda di pesce galoppa e spruzza come sempre, ma ogni
-- tanto si impenna, "HIIII-BLUB!", e da una grossa bolla escono i suoi CAVALLUCCINI, cinque piccoli
-- ippocampi col codino arricciato. Nuotano nell'aria in fila indiana fino al nemico (cerchio = avviso) e uno
-- dopo l'altro gli danno un colpetto di muso, "PIC! PIC! PIC!". Poi arriva papa' con un gran balzo:
-- "SPLASH!". I piccoli tornano da lui tutti contenti: "BRAVI, PICCOLI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 170, 230)
	local FOAM = Color3.fromRGB(230, 250, 255)
	local NB = 5

	local function family(me, t, rec)
		local model = me.model
		if me.jumping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local cB = item.colors[1] or Color3.fromRGB(70, 210, 200)
		local cB2 = item.colors[2] or Color3.fromRGB(120, 230, 190)
		me.jumping = true
		S.hold(me, 3)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Ld = P - d * 1.5
		me.facing = d
		local L = 2.8
		local bubble = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = FOAM, mat = "Glass", transp = 0.5, life = 0.8,
			cf = CFrame.new(O + UP * 5) })
		S.fade(bubble, 0.7)
		-- i piccoli: testa, corpo e codino
		local babies = {}
		for i = 1, NB do
			local col = (i % 2 == 0) and cB2 or cB
			babies[i] = {
				h = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = col, life = L }),
				b = S.part({ size = Vector3.new(0.4, 0.9, 0.4), color = col, life = L }),
				t = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = col, life = L }),
				pos = O + UP * 5, look = d,
			}
		end
		S.loop(function(dt, tt)
			if not babies[1].h.Parent then
				return false
			end
			for i = 1, NB do
				local b = babies[i]
				local cf = S.face(b.pos, b.look) * CFrame.Angles(math.sin(tt * 12 + i) * 0.25, 0, 0)
				b.h.CFrame = cf * CFrame.new(0, 0.6, -0.25)
				b.b.CFrame = cf
				b.t.CFrame = cf * CFrame.new(0, -0.55, 0.25)
			end
			return true
		end, L)
		-- si impenna
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.pose(model, "Tail", CFrame.Angles(math.rad(40), 0, 0), 0.25)
		S.say(model, "HIIII-BLUB!", FOAM, 0.6)
		G.after(0.45, function()
			S.pose(model, "LegFL", CFrame.new(), 0.2)
			S.pose(model, "LegFR", CFrame.new(), 0.2)
			S.pose(model, "Tail", CFrame.new(), 0.2)
		end, "ippocampo impennata")
		S.warn(P, 3.2, 0.9, c)
		S.say(O + UP * 7, "CAVALLUCCINI, ANDATE!", FOAM, 0.6)
		-- fila indiana fino al nemico, ondeggiando
		for i = 1, NB do
			G.after(0.15 + 0.1 * (i - 1), function()
				local b = babies[i]
				local from = b.pos
				local to = P + UP * 2.2 - d * 0.6 + side * ((i - 3) * 0.5)
				S.anim(0.6, function(a)
					b.pos = from:Lerp(to, a) + side * math.sin(a * math.pi * 3) * 1.2 + UP * math.sin(a * math.pi) * 1.5
					b.look = d
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * (4 + i * 0.3), { tx = "PIC!", c = FOAM, size = 0.6 })
					S.hit(me, P, 3.2, 1.5 * k, { knock = 2, fx = item.fx, bag = rec })
					local p0 = b.pos
					S.anim(0.25, function(a)
						b.pos = p0 - d * 1.5 * a + UP * a
					end)
				end)
			end, "ippocampo piccoli")
		end
		G.after(1.15, function()
			if me.alive and S.alive(rec) then
				S.warn(Ld, 4, 0.75, c)
				S.say(model, "ORA TOCCA A PAPA'!", FOAM, 0.5)
			end
		end, "ippocampo avviso")
		G.after(1.4, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(0.5, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(O:Lerp(Ld, a))
				me.facing = d
				me.hover = 7 * 4 * a * (1 - a)
			end, function()
				me.hover = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { c = c, pos = Ld, r = 4 })
				S.shake(Ld, 0.8)
				S.show("label", Ld + UP * 5, { tx = "SPLASH!", c = FOAM, size = 1.3 })
				S.show("props", Ld + UP, { mode = "ball", c = c, c2 = FOAM, n = 10, size = 0.5 })
				S.hit(me, Ld, 4, 9 * k, { knock = 28, up = 12, fx = item.fx, bag = rec })
				-- i piccoli tornano dal papa'
				for i = 1, NB do
					local b = babies[i]
					local p0 = b.pos
					S.anim(0.5, function(a)
						b.pos = p0:Lerp(Ld + UP * 4, a)
					end)
				end
				S.say(Ld + UP * 6, "BRAVI, PICCOLI!", FOAM, 0.6)
			end)
		end, "ippocampo balzo")
		G.after(2.5, function()
			for i = 1, NB do
				S.fade(babies[i].h, 0.25)
				S.fade(babies[i].b, 0.25)
				S.fade(babies[i].t, 0.25)
			end
		end, "ippocampo via")
		G.after(3, function()
			me.jumping = nil
		end, "ippocampo fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				next = G.now() + 0.6,
				fn = function(me, t)
					return family(me, t, rec)
				end,
			}
		end,
	}
end
