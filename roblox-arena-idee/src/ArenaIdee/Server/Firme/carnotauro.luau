-- CARNOTAURO (stella I, mount): corre e incorna come sempre. Ogni tanto si ferma e raspa il terreno come
-- un toro, sbuffando vapore: "RASP! RASP!". Sul nemico si accende il cerchio, lui parte in curva a tutta
-- velocita' lasciando una scia di polvere e lo infilza sulle corna lanciandolo in alto: "CORNATA!". Poi
-- prova ad acchiapparlo al volo con le braccine... "...TROPPO CORTE!". E il nemico ricade: "TUD!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUST = Color3.fromRGB(210, 185, 140)
	local STEAM = Color3.fromRGB(240, 240, 240)

	local function bullRun(me, t, rec)
		local model = me.model
		if me.bull or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 70, 50))
		local hgt = S.height(model)
		me.bull = true
		S.hold(me, 3.2)
		me.facing = G.flatDir(G.pos(me), G.pos(t))
		S.say(model, "RASP! RASP!", c, 0.7)
		-- raspa con la zampa e sbuffa
		for i = 0, 1 do
			G.after(i * 0.3, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "LegR", CFrame.Angles(math.rad(-35), 0, 0), 0.12)
				S.show("smoke", S.ground(G.pos(me)), { c = DUST, n = 2 })
				S.show("smoke", G.pos(me) + UP * hgt * 0.7 + me.facing * hgt * 0.5, { c = STEAM, n = 1 })
				G.after(0.15, function()
					S.pose(model, "LegR", CFrame.new(), 0.12)
				end, "carnotauro")
			end, "carnotauro")
		end
		local P
		S.seq({
			-- avviso e corsa in curva
			{ 0.6, function()
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 3.8, 0.85, c)
				local O = S.ground(G.pos(me))
				local d = G.flatDir(O, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude
				local Q = P - d * 2.5
				local C = (O + Q) / 2 + side * math.clamp(dist * 0.4, 3, 8)
				S.anim(0.75, function(a)
					if not (me.alive and model.Parent) then
						return
					end
					local b = S.ease.inOut(a)
					local p = O * (1 - b) * (1 - b) + C * 2 * b * (1 - b) + Q * b * b
					local tan = (C - O) * (1 - b) + (Q - C) * b
					me.pos = S.ground(p)
					if Vector3.new(tan.X, 0, tan.Z).Magnitude > 0.01 then
						me.facing = Vector3.new(tan.X, 0, tan.Z).Unit
					end
					if math.floor(a * 8) ~= math.floor((a - 0.03) * 8) then
						S.show("smoke", me.pos, { c = DUST, n = 1 })
					end
				end)
			end },
			-- cornata verso l'alto
			{ 1.45, function()
				if not (P and me.alive and S.alive(rec) and model.Parent) then
					return
				end
				me.facing = G.flatDir(G.pos(me), P)
				S.pose(model, "Head", CFrame.Angles(math.rad(35), 0, 0), 0.1)
				S.show("label", P + UP * 7, { tx = "CORNATA!", c = c, size = 1.3 })
				S.fx("pop", { c = c, pos = P + UP * 2, r = 3 })
				S.hit(me, P, 3.8, 9 * k, { knock = 6, up = 36, stun = 0.7, fx = item.fx, bag = rec })
				S.warn(P, 3.2, 0.75, DUST)
			end },
			-- le braccine provano ad acchiapparlo
			{ 1.75, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.2)
				S.say(model, "BRACCINE...!", c, 0.6)
				for i = 0, 4 do
					G.after(i * 0.15, function()
						if not model.Parent then
							return
						end
						local w = (i % 2 == 0) and math.rad(35) or math.rad(-35)
						if i == 4 then
							S.pose(model, "ArmL", CFrame.new(), 0.2)
							S.pose(model, "ArmR", CFrame.new(), 0.2)
						else
							S.pose(model, "ArmL", CFrame.Angles(math.rad(-60) + w, 0, 0), 0.12)
							S.pose(model, "ArmR", CFrame.Angles(math.rad(-60) - w, 0, 0), 0.12)
						end
					end, "carnotauro braccine")
				end
			end },
			-- ricade
			{ 2.5, function()
				if not (P and me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "...TROPPO CORTE!", DUST, 0.8)
				S.show("glyphs", model, { tx = "?", c = DUST, n = 3, mode = "rise" })
				S.show("label", P + UP * 4, { tx = "TUD!", c = DUST, size = 0.9 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, 3.2, 4 * k, { knock = 20, fx = item.fx, bag = rec })
			end },
			{ 3.1, function()
				me.bull = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.9,
				next = G.now() + 0.4,
				fn = function(me, t)
					return bullRun(me, t, rec)
				end,
			}
		end,
	}
end
