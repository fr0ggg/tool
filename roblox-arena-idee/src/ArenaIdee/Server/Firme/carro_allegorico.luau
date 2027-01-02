-- CARRO ALLEGORICO (stella S, mount): salite tutti sul carro di carnevale con la musica, come sempre.
-- Ogni tanto pero' il carro si ferma e sul tetto si alza il suo grande CASSONE a strisce, pieno di pompon,
-- come quello di un camion ribaltabile: "SCARICO DI CORIANDOLI!". Una cascata di coriandoli vola ad arco
-- sul nemico e gli cresce attorno una montagnola colorata che lo sommerge (il cerchio e' l'avviso). Poi
-- "EVVIVAAA!": la montagnola scoppia come una fontana e lo spara in aria tra le stelle filanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CONF = {
		Color3.fromRGB(255, 80, 120),
		Color3.fromRGB(255, 215, 50),
		Color3.fromRGB(80, 200, 255),
		Color3.fromRGB(120, 230, 110),
		Color3.fromRGB(190, 110, 255),
	}

	local function dump(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(255, 140, 40)
		local c2 = item.colors[2] or Color3.fromRGB(150, 70, 200)
		local c = G.fxColor(item.fx, c2)
		S.hold(me, 2.8)
		local h = S.height(model)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local L = 2.9
		-- il cassone: fondo, due fasce, il carico di coriandoli e quattro pompon sugli angoli
		local hinge = A + d * 3.5 + UP * (h + 0.4)
		local bed = S.part({ size = Vector3.new(6, 1.6, 6), color = c1, life = L })
		local band1 = S.part({ size = Vector3.new(6.1, 0.4, 6.1), color = c2, life = L })
		local band2 = S.part({ size = Vector3.new(6.1, 0.4, 6.1), color = CONF[2], life = L })
		local load = S.part({ shape = "Ball", size = Vector3.new(5, 2.4, 5), color = CONF[1], mat = "Fabric", life = L })
		local poms = {}
		for i = 1, 4 do
			poms[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = CONF[i + 1], mat = "Fabric", life = L })
		end
		local st = { th = 0, rise = -2 }
		local look = CFrame.lookAt(hinge, hinge + d)
		S.loop(function()
			if not bed.Parent then
				return false
			end
			local cf = look * CFrame.new(0, st.rise, 0) * CFrame.Angles(-st.th, 0, 0) * CFrame.new(0, 0.8, 3)
			bed.CFrame = cf
			band1.CFrame = cf * CFrame.new(0, -0.3, 0)
			band2.CFrame = cf * CFrame.new(0, 0.4, 0)
			load.CFrame = cf * CFrame.new(0, 1, 0.6 + st.th)
			local j = 0
			for x = -1, 1, 2 do
				for z = -1, 1, 2 do
					j = j + 1
					poms[j].CFrame = cf * CFrame.new(x * 2.8, 1.1, z * 2.8)
				end
			end
			return S.alive(rec) and me.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = -2 * (1 - S.ease.back(a))
		end)
		S.say(model, "SCARICO DI CORIANDOLI!", c1, 0.9)
		local mound = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(P), color = c2, mat = "Fabric", life = L })
		S.seq({
			{ 0.35, function()
				S.anim(0.4, function(a)
					st.th = 0.85 * S.ease.out(a)
				end)
				S.warn(P, 3.8, 0.85, c)
			end },
		})
		-- la cascata: coriandoli che volano dal cassone alla montagnola
		for i = 1, 11 do
			G.after(0.5 + i * 0.07, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local off = Vector3.new(math.random() * 4 - 2, 0, math.random() * 4 - 2)
				local bit = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = CONF[(i % 5) + 1], life = 0.6 })
				S.fly(bit, hinge + UP * 1.5, P + off + UP * 1.5, 0.45, 5, nil, 1)
			end, "carro coriandoli")
		end
		S.anim(1.1, function(a)
			local r = 1 + 6 * a
			mound.Size = Vector3.new(r, r * 0.8, r)
			mound.Color = CONF[math.floor(a * 4.99) + 1]
		end)
		local function pour(dmg)
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.show("confetti", P + UP * 3, { c = CONF[2], c2 = CONF[3], n = 6 })
			local _, list = S.hit(me, P, 3.8, dmg * k, { knock = 0, bag = rec })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "slow", 1.2)
			end
		end
		S.seq({
			{ 0.95, function()
				pour(3)
			end },
			{ 1.35, function()
				pour(3)
				S.warn(P, 4.6, 0.6, c)
				S.say(P + UP * 6, "...E ADESSO?", c2, 0.5)
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(P + UP * 7, "EVVIVAAA!", c1, 0.8)
				S.show("confetti", P + UP * 4, { c = CONF[1], c2 = CONF[5], n = 14 })
				S.show("firework", P, { c = CONF[2], n = 3 })
				S.shake(P, 0.4)
				local _, list = S.hit(me, P, 4.6, 9 * k, { knock = 8, up = 22, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2)
				end
				for i = 1, 5 do
					local ang = i * 2 * math.pi / 5
					local s = S.part({ size = Vector3.new(0.25, 0.25, 3), color = CONF[i], neon = true, life = 0.8 })
					S.fly(s, P + UP * 2, P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 8 + UP * 4, 0.6, 3, nil, 2)
				end
				S.anim(0.25, function(a)
					local r = 7 + 3 * a
					mound.Size = Vector3.new(r, r * 0.8 * (1 - a), r)
					mound.Transparency = a
				end)
				S.anim(0.4, function(a)
					st.th = 0.85 * (1 - a)
				end)
			end },
			{ 2.5, function()
				for _, p in ipairs({ bed, band1, band2, load, poms[1], poms[2], poms[3], poms[4] }) do
					S.fade(p, 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.4,
				fn = function(me, t)
					return dump(me, t, rec)
				end,
			}
		end,
	}
end
