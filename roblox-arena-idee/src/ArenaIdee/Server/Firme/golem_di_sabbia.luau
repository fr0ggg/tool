-- GOLEM DI SABBIA (stella M, summon): il gigante di sabbia carica alzando polvere come sempre. Ogni tanto
-- pero' tira fuori un METAL DETECTOR, il manico si allunga "ALLUNGA!" e il piattello striscia per terra
-- verso il nemico: "BIP... BIP. BIP. BIPBIPBIP!". Sotto di lui compare una X rossa (l'avviso): "TESORO!".
-- Dal suolo schizza fuori un forziere che lo lancia in aria, si apre e... "SOLO SABBIA?!": gliela soffia negli occhi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local POLE = Color3.fromRGB(70, 70, 80)
	local WOOD = Color3.fromRGB(130, 85, 45)
	local RED = Color3.fromRGB(240, 50, 50)
	local SAND = Color3.fromRGB(220, 185, 120)

	local function detect(me, t, rec)
		if me.tesoro or not (me.alive and me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or SAND
		local c = G.fxColor(item.fx, RED)
		me.tesoro = true
		S.hold(me, 3)
		local O = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local hand = O + d * 1.5 + UP * 3.5
		local pole = S.part({ size = Vector3.new(0.3, 0.3, 1), color = POLE, mat = "Metal", life = 1.6 })
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.8, 1.8), color = GOLD, neon = true, life = 1.6 })
		local st = { pos = O + d * 3 + UP * 0.4 }
		S.loop(function(dt, tt)
			if not disc.Parent then
				return false
			end
			local p = st.pos + side * math.sin(tt * 9) * 1.2
			disc.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
			local len = (p - hand).Magnitude
			pole.Size = Vector3.new(0.3, 0.3, len)
			pole.CFrame = CFrame.lookAt((p + hand) / 2, p)
			return true
		end, 1.6)
		S.pose(me.model, "ArmR", CFrame.Angles(-0.9, 0, 0), 0.2)
		S.say(me.model, "ALLUNGA!", cS, 0.5)
		local from = st.pos
		S.anim(0.9, function(a)
			st.pos = from:Lerp(P + UP * 0.4, a)
		end)
		local beeps = { "BIP...", "BIP. BIP.", "BIPBIPBIP!" }
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.3, function()
				if disc.Parent then
					S.show("label", disc.Position + UP * (2 + i * 0.5), { tx = beeps[i], c = GOLD, size = 0.6 + i * 0.15 })
				end
			end, "golem di sabbia bip")
		end
		local xs = {}
		S.seq({
			{ 0.95, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, 2 do
					local a = (i == 1) and 0.785 or -0.785
					xs[i] = S.part({ size = Vector3.new(0.7, 0.08, 4.5), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, a, 0), color = c, neon = true, life = 1.1 })
				end
				S.say(me.model, "TESORO!", GOLD, 0.7)
				S.warn(P, 3.5, 0.9, c)
			end },
			{ 1.6, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				end
			end },
			{ 1.85, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local chest = S.part({ size = Vector3.new(3, 2, 2.2), color = WOOD, mat = "Wood", life = L - 1.85 })
				local band = S.part({ size = Vector3.new(3.1, 0.4, 2.3), color = GOLD, mat = "Metal", life = L - 1.85 })
				local lid = S.part({ size = Vector3.new(3, 0.7, 2.2), color = WOOD, mat = "Wood", life = L - 1.85 })
				local cs = { y = -2, open = 0 }
				local face = CFrame.lookAt(P, P - d)
				S.loop(function()
					if not chest.Parent then
						return false
					end
					local base = face + UP * cs.y
					chest.CFrame = base * CFrame.new(0, 1, 0)
					band.CFrame = base * CFrame.new(0, 1.3, 0)
					lid.CFrame = base * CFrame.new(0, 2, 1.1) * CFrame.Angles(cs.open, 0, 0) * CFrame.new(0, 0.35, -1.1)
					return true
				end, L - 1.85)
				S.anim(0.2, function(a)
					cs.y = -2 + 2.4 * S.ease.back(a)
				end)
				S.fx("uproot", { pos = P, r = 3 })
				S.show("label", P + UP * 6, { tx = "TESORO!", c = GOLD, size = 1.3 })
				S.hit(me, P, 3.5, 8 * k, { knock = 10, up = 24, fx = item.fx, bag = rec })
				S.warn(P, 4, 0.55, cS)
				G.after(0.3, function()
					S.anim(0.2, function(a)
						cs.open = 1.9 * a
					end)
				end, "golem di sabbia coperchio")
				G.after(0.55, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.say(P + UP * 5, "SOLO SABBIA?!", cS, 0.7)
					S.show("smoke", P + UP * 2, { c = cS, n = 8 })
					S.fx("poof", { c = cS, pos = P + UP * 2, r = 4 })
					local n, list = S.hit(me, P, 4, 3 * k, { knock = 8, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.2)
					end
					S.fade(chest, 0.5)
					S.fade(band, 0.5)
					S.fade(lid, 0.5)
				end, "golem di sabbia sabbia")
			end },
			{ 3, function()
				me.tesoro = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 3, next = G.now() + 0.5, fn = function(me, t)
				return detect(me, t, rec)
			end }
		end,
	}
end
