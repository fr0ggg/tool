-- STUNTMAN (stella J, mount): la moto acrobatica carica come sempre. Ogni tanto il cascatore prepara la
-- scena: attorno al nemico piove dall'alto una PILA DI SCATOLONI di cartone (cerchio d'avviso), "SCENA
-- PRONTA!". La moto sgasa tre volte, "BRUM! BRUM! BRUUUM!", parte a tutto gas e sfonda la pila: "CRASH!",
-- gli scatoloni volano dappertutto e poi ricadono in testa a chi e' rimasto sotto ("TONF!").
-- Finale: il cascatore si rialza tutto impolverato e fa segno che va tutto bene: "TUTTO OK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 140, 85)
	local TAPE = Color3.fromRGB(235, 210, 150)
	local SMOKE = Color3.fromRGB(120, 120, 120)
	-- la pila: 3 sotto, 2 in mezzo, 1 in cima (posizioni laterali e altezze)
	local PILE = { { -2.2, 1.1 }, { 0, 1.1 }, { 2.2, 1.1 }, { -1.1, 3.3 }, { 1.1, 3.3 }, { 0, 5.5 } }

	local function stunt(me, t, rec)
		local model = me.model
		if me.ciak or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(230, 50, 40))
		me.ciak = true
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = d:Cross(UP)
		local boxes = {}
		for i = 1, #PILE do
			local b = S.part({ size = Vector3.new(2.1, 2.1, 2.1), color = CARD, mat = "Cardboard", life = 3 })
			local fin = P + side * PILE[i][1] + UP * PILE[i][2]
			boxes[i] = { p = b, pos = fin }
			S.fly(b, fin + UP * 16, fin, 0.3 + i * 0.07, 0)
		end
		local tape = S.part({ size = Vector3.new(0.5, 2.15, 2.15), color = TAPE, life = 1.4, cf = CFrame.new(P + UP * 5.5) })
		S.warn(P, 5, 1.3, c)
		S.say(P + UP * 8, "SCENA PRONTA!", CARD, 0.7)
		for i = 1, 3 do
			G.after(0.25 + (i - 1) * 0.3, function()
				if me.alive and model.Parent then
					S.show("label", G.pos(me) + UP * 4, { tx = (i == 3) and "BRUUUM!" or "BRUM!", c = c, size = 0.6 + i * 0.15 })
					S.show("smoke", G.pos(me) - d * 2.5, { c = SMOKE, n = 3, r = 1 })
				end
			end, "stuntman sgasata")
		end
		S.seq({
			-- a tutto gas dentro la pila
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local to = P + d * 2
				S.fx("dash", { c = c, model = model })
				S.anim(0.2, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a * a))
					end
				end)
			end },
			{ 1.3, function()
				S.remove(tape)
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 7, { tx = "CRASH!", c = CARD, size = 1.3 })
				S.shake(P, 0.5)
				S.hit(me, P, 5, 8 * k, { knock = 35, fx = item.fx, bag = rec })
				-- gli scatoloni volano in alto e ricadono attorno al centro
				for i = 1, #boxes do
					local b = boxes[i]
					local land = S.ground(P + side * (math.random() * 6 - 3) + d * (math.random() * 4 - 1)) + UP * 1
					S.fly(b.p, b.pos, land, 0.7, 7 + i, nil, 1.5)
				end
				S.warn(P, 5, 0.7, CARD)
			end },
			{ 2.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONF!", c = TAPE, size = 1 })
				S.fx("thud", { pos = P, r = 5 })
				S.hit(me, P, 5, 4 * k, { knock = 5, stun = 0.7, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				if me.alive and model.Parent then
					S.say(model, "TUTTO OK!", Color3.fromRGB(255, 255, 255), 0.6)
					S.show("smoke", G.pos(me), { c = CARD, n = 4, r = 2 })
				end
				for i = 1, #boxes do
					S.fade(boxes[i].p, 0.4)
				end
			end },
			{ 2.8, function()
				me.ciak = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return stunt(me, t, rec)
				end,
			}
		end,
	}
end
